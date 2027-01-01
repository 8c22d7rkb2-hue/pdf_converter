import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_legal_config.dart';
import '../monetization/free_quota_hook.dart';
import '../services/external_intent_tracker.dart';
import 'ad_unit_config.dart';

/// Handle to a preloaded full-screen ad (`AppOpen` or `Interstitial` — zero Banners).
abstract class LoadedFullScreenAdHandle {
  Future<bool> show();
  void dispose();
}

/// Abstract gateway isolating `google_mobile_ads`, `UMP`, and iOS `ATT` behind
/// a deterministic, testable seam.
abstract class AdMobGateway {
  bool get isPrivacyOptionsRequired => false;

  Future<void> initializeSdk({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  });

  Future<void> showPrivacyOptionsForm({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {}

  Future<LoadedFullScreenAdHandle?> loadAppOpenAd(String adUnitId);
  Future<LoadedFullScreenAdHandle?> loadInterstitialAd(String adUnitId);
}

class _AppOpenSdkHandle implements LoadedFullScreenAdHandle {
  _AppOpenSdkHandle(this._ad);

  final AppOpenAd _ad;
  bool _disposed = false;

  @override
  Future<bool> show() async {
    if (_disposed) return false;
    final completer = Completer<bool>();
    _ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdDismissedFullScreenContent: (ad) {
        dispose();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        if (kDebugMode) {
          debugPrint(
            '[AdMob] AppOpen failed to show (${error.code}/${error.domain}): ${error.message}',
          );
        }
        dispose();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await _ad.show();
    return completer.future;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ad.dispose();
  }
}

class _InterstitialSdkHandle implements LoadedFullScreenAdHandle {
  _InterstitialSdkHandle(this._ad);

  final InterstitialAd _ad;
  bool _disposed = false;

  @override
  Future<bool> show() async {
    if (_disposed) return false;
    final completer = Completer<bool>();
    _ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        dispose();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        if (kDebugMode) {
          debugPrint(
            '[AdMob] Interstitial failed to show (${error.code}/${error.domain}): ${error.message}',
          );
        }
        dispose();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await _ad.show();
    return completer.future;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ad.dispose();
  }
}

/// Production `google_mobile_ads` + `UMP` + iOS `ATT` implementation
/// (`AppOpenAd` + `InterstitialAd` ONLY — zero Banners).
///
/// Safely becomes a no-op on non-mobile host platforms (e.g., Windows `flutter test`).
class ProductionAdMobGateway implements AdMobGateway {
  bool _initialized = false;
  bool _privacyOptionsRequired = false;
  Future<void>? _inFlightInit;

  bool get _isMobileOs => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  bool get isPrivacyOptionsRequired => _privacyOptionsRequired;

  @override
  Future<void> initializeSdk({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {
    if (!_isMobileOs || _initialized) return;
    final existing = _inFlightInit;
    if (existing != null) {
      await existing;
      return;
    }

    final future = _runConsentAndInitialize(
      onBeginSystemDialog: onBeginSystemDialog,
      onEndSystemDialog: onEndSystemDialog,
    );
    _inFlightInit = future;
    try {
      await future;
    } finally {
      if (identical(_inFlightInit, future)) {
        _inFlightInit = null;
      }
    }
  }

  Future<void> _runConsentAndInitialize({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {
    // 1. Silent UMP Consent Info Update (NOT wrapped in 60s dialog suppression)
    final updateError = await _requestConsentInfoUpdate();
    if (updateError != null && kDebugMode) {
      debugPrint(
        '[AdMob/UMP] Info update warning (${updateError.errorCode}): ${updateError.message}',
      );
    }

    // 2. Present UMP ConsentForm ONLY when actually required
    if (updateError == null) {
      try {
        final status = await ConsentInformation.instance.getConsentStatus();
        if (status == ConsentStatus.required) {
          onBeginSystemDialog?.call(const Duration(seconds: 60));
          try {
            final formError = await _loadAndShowConsentFormIfRequired();
            if (formError != null && kDebugMode) {
              debugPrint(
                '[AdMob/UMP] Form error (${formError.errorCode}): ${formError.message}',
              );
            }
          } finally {
            onEndSystemDialog?.call();
          }
        }
      } catch (err) {
        if (kDebugMode) {
          debugPrint('[AdMob/UMP] Consent status check failed: $err');
        }
      }
    }

    await _refreshPrivacyOptionsStatus();

    // 3. Apple App Tracking Transparency (iOS 14.5+) — wrap ONLY when notDetermined
    if (!kIsWeb && Platform.isIOS) {
      try {
        final attStatus =
            await AppTrackingTransparency.trackingAuthorizationStatus;
        if (attStatus == TrackingStatus.notDetermined) {
          onBeginSystemDialog?.call(const Duration(seconds: 60));
          try {
            await AppTrackingTransparency.requestTrackingAuthorization();
          } finally {
            onEndSystemDialog?.call();
          }
        }
      } catch (err) {
        if (kDebugMode) {
          debugPrint('[AdMob/ATT] iOS ATT check skipped/failed: $err');
        }
      }
    }

    // 4. GDPR-safe initialization gate
    var canRequest = false;
    try {
      canRequest = await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      canRequest = false;
    }

    if (!canRequest) {
      if (!kReleaseMode) {
        canRequest = true;
      } else {
        try {
          final status = await ConsentInformation.instance.getConsentStatus();
          if (status != ConsentStatus.required) {
            canRequest = true;
          }
        } catch (_) {}
      }
    }

    if (!canRequest) return;

    try {
      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (err) {
      if (kDebugMode) {
        debugPrint('[AdMob] MobileAds.initialize failed: $err');
      }
    }
  }

  Future<FormError?> _requestConsentInfoUpdate() {
    final completer = Completer<FormError?>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          if (!completer.isCompleted) completer.complete(null);
        },
        (FormError error) {
          if (!completer.isCompleted) completer.complete(error);
        },
      );
    } catch (err) {
      if (!completer.isCompleted) {
        completer.complete(FormError(errorCode: -1, message: err.toString()));
      }
    }
    return completer.future;
  }

  Future<FormError?> _loadAndShowConsentFormIfRequired() {
    final completer = Completer<FormError?>();
    try {
      ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
        if (!completer.isCompleted) completer.complete(error);
      });
    } catch (err) {
      if (!completer.isCompleted) {
        completer.complete(FormError(errorCode: -1, message: err.toString()));
      }
    }
    return completer.future;
  }

  Future<void> _refreshPrivacyOptionsStatus() async {
    if (!_isMobileOs) {
      _privacyOptionsRequired = false;
      return;
    }
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus();
      _privacyOptionsRequired =
          status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      _privacyOptionsRequired = false;
    }
  }

  @override
  Future<void> showPrivacyOptionsForm({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {
    if (!_isMobileOs) return;
    onBeginSystemDialog?.call(const Duration(seconds: 60));
    try {
      final completer = Completer<FormError?>();
      ConsentForm.showPrivacyOptionsForm((FormError? error) {
        if (error != null && kDebugMode) {
          debugPrint(
            '[AdMob/UMP] Privacy options form error (${error.errorCode}): ${error.message}',
          );
        }
        if (!completer.isCompleted) completer.complete(error);
      });
      await completer.future;
    } finally {
      onEndSystemDialog?.call();
    }
    await _refreshPrivacyOptionsStatus();
    try {
      if (!_initialized && await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
    } catch (_) {}
  }

  @override
  Future<LoadedFullScreenAdHandle?> loadAppOpenAd(String adUnitId) async {
    if (!_isMobileOs || !_initialized) return null;
    final completer = Completer<LoadedFullScreenAdHandle?>();
    await AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          if (!completer.isCompleted) {
            completer.complete(_AppOpenSdkHandle(ad));
          }
        },
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            debugPrint(
              '[AdMob] AppOpen load error (${error.code}/${error.domain}): ${error.message}',
            );
          }
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future;
  }

  @override
  Future<LoadedFullScreenAdHandle?> loadInterstitialAd(String adUnitId) async {
    if (!_isMobileOs || !_initialized) return null;
    final completer = Completer<LoadedFullScreenAdHandle?>();
    await InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!completer.isCompleted) {
            completer.complete(_InterstitialSdkHandle(ad));
          }
        },
        onAdFailedToLoad: (error) {
          if (kDebugMode) {
            debugPrint(
              '[AdMob] Interstitial load error (${error.code}/${error.domain}): ${error.message}',
            );
          }
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );
    return completer.future;
  }
}

class _MockAdHandle implements LoadedFullScreenAdHandle {
  _MockAdHandle({
    required this.onShow,
    required this.onDispose,
  });

  final Future<bool> Function() onShow;
  final VoidCallback onDispose;
  bool isDisposed = false;

  @override
  Future<bool> show() async {
    if (isDisposed) return false;
    final shown = await onShow();
    dispose();
    return shown;
  }

  @override
  void dispose() {
    if (isDisposed) return;
    isDisposed = true;
    onDispose();
  }
}

/// Deterministic mock gateway for automated unit and widget tests.
class MockAdMobGateway implements AdMobGateway {
  bool shouldFailAppOpenLoads = false;
  bool shouldFailInterstitialLoads = false;
  bool mockPrivacyOptionsRequired = false;

  int initializeCalls = 0;
  int privacyOptionsShownCalls = 0;
  int appOpenLoadCalls = 0;
  int interstitialLoadCalls = 0;
  int appOpenShownCount = 0;
  int interstitialShownCount = 0;
  int disposedHandleCount = 0;

  final List<String> requestedAppOpenUnitIds = <String>[];
  final List<String> requestedInterstitialUnitIds = <String>[];

  @override
  bool get isPrivacyOptionsRequired => mockPrivacyOptionsRequired;

  @override
  Future<void> initializeSdk({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {
    initializeCalls += 1;
  }

  @override
  Future<void> showPrivacyOptionsForm({
    void Function(Duration window)? onBeginSystemDialog,
    void Function()? onEndSystemDialog,
  }) async {
    onBeginSystemDialog?.call(const Duration(seconds: 60));
    try {
      privacyOptionsShownCalls += 1;
    } finally {
      onEndSystemDialog?.call();
    }
  }

  @override
  Future<LoadedFullScreenAdHandle?> loadAppOpenAd(String adUnitId) async {
    appOpenLoadCalls += 1;
    requestedAppOpenUnitIds.add(adUnitId);
    if (shouldFailAppOpenLoads) return null;
    return _MockAdHandle(
      onShow: () async {
        appOpenShownCount += 1;
        return true;
      },
      onDispose: () {
        disposedHandleCount += 1;
      },
    );
  }

  @override
  Future<LoadedFullScreenAdHandle?> loadInterstitialAd(String adUnitId) async {
    interstitialLoadCalls += 1;
    requestedInterstitialUnitIds.add(adUnitId);
    if (shouldFailInterstitialLoads) return null;
    return _MockAdHandle(
      onShow: () async {
        interstitialShownCount += 1;
        return true;
      },
      onDispose: () {
        disposedHandleCount += 1;
      },
    );
  }
}

/// Central AdMob coordinator implementing the full `sora-admob-monetization`
/// account-safe, policy-compliant architecture:
/// 1. **AppOpen + Interstitial ONLY** (Zero Banners) & strict `!kReleaseMode` test-ID shield.
/// 2. **Immediate Pro Shutoff**: `0` ads, cancelled timers, and disposed handles when `isProUnlocked == true`.
/// 3. **Session-1 Post-Onboarding Transition Interstitial**: silently preloads once user engages
///    Onboarding Step 1+, and shows ONLY if ready on final user button tap into Home.
/// 4. **Session-2+ Smart Splash Cold-Start `AppOpenAd`**: shows strictly while Splash is opaque,
///    with permanent late-popup lockout (`markColdStartSplashWindowClosed()`) on fade-out.
/// 5. **Warm Resume (`Background >= 15s`)**: pure time-bounded non-sticky dialog suppression
///    (`trimAppOpenSuppressionAfterDialog()` -> `2s`) + `ExternalIntentTracker` (`3s` grace window).
/// 6. **Dashboard-First `60s` Anti-Stacking Shield + Persisted Natural Transition Counter (`threshold = 3`)**
///    in `SharedPreferences` + **`3-minute` InAppReview shield** + **Capped Exponential Backoff**
///    (`15s -> 30s -> 60s -> 120s`).
class AdCoordinator extends ChangeNotifier {
  AdCoordinator({
    required this.gateway,
    required this.externalIntentTracker,
    required this.isProUnlockedReader,
    DateTime Function()? clock,
    TargetPlatform Function()? platformReader,
    bool? enableRetryTimers,
  })  : _clock = clock ?? DateTime.now,
        _platformReader = platformReader ?? (() => defaultTargetPlatform),
        _enableRetryTimers = enableRetryTimers ??
            (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  static const Duration minFullScreenAntiStackGap = Duration(seconds: 60);
  static const Duration minBackgroundForAppOpen = Duration(seconds: 15);
  static const Duration externalIntentGraceWindow = Duration(seconds: 3);
  static const Duration postDialogTrimmedSuppression = Duration(seconds: 2);
  static const Duration reviewSuppressionWindow = Duration(minutes: 3);
  static const Duration maxAppOpenCacheAge = Duration(hours: 4);

  static const int naturalTransitionThreshold = 3;
  static const String prefsKeyNaturalActions = 'admob_natural_actions_count';

  static const List<Duration> retryBackoffSchedule = <Duration>[
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(seconds: 120),
  ];

  final AdMobGateway gateway;
  final ExternalIntentTracker externalIntentTracker;
  final bool Function() isProUnlockedReader;
  final DateTime Function() _clock;
  final TargetPlatform Function() _platformReader;
  final bool _enableRetryTimers;

  SharedPreferences? _prefs;
  bool _sdkInitialized = false;
  bool _isColdStartBoot = true;
  bool _isColdStartSplashOpen = true;
  bool _didColdStartAppOpenFail = false;
  bool _onboardingEngaged = false;
  bool _isShowingAd = false;
  bool _isStudioOperationInProgress = false;
  int _activeOverlayCount = 0;
  int _completedNaturalActions = 0;
  bool _hydratedPrefs = false;

  LoadedFullScreenAdHandle? _cachedAppOpenAd;
  DateTime? _appOpenLoadedAt;
  bool _loadingAppOpen = false;
  int _appOpenRetryIndex = 0;
  Timer? _appOpenRetryTimer;

  LoadedFullScreenAdHandle? _cachedInterstitialAd;
  bool _loadingInterstitial = false;
  int _interstitialRetryIndex = 0;
  Timer? _interstitialRetryTimer;

  DateTime? _lastBackgroundedAt;
  DateTime? _suppressAppOpenUntil;
  DateTime? _lastReviewPromptAt;
  DateTime? _lastAppOpenShownAt;
  DateTime? _lastInterstitialShownAt;
  DateTime? _lastAnyFullScreenShownAt;

  bool get isColdStartBoot => _isColdStartBoot;
  bool get isColdStartSplashOpen => _isColdStartSplashOpen;
  bool get didColdStartAppOpenFail => _didColdStartAppOpenFail;
  bool get isActiveStudioOperationInProgress => _isStudioOperationInProgress;
  bool get isPrivacyOptionsRequired => gateway.isPrivacyOptionsRequired;
  int get completedNaturalActions => _completedNaturalActions;
  int get appOpenRetryIndex => _appOpenRetryIndex;
  int get interstitialRetryIndex => _interstitialRetryIndex;

  bool get hasCachedAppOpenAd {
    final ad = _cachedAppOpenAd;
    final loadedAt = _appOpenLoadedAt;
    if (ad == null || loadedAt == null) return false;
    return _clock().difference(loadedAt) < maxAppOpenCacheAge;
  }

  bool get hasCachedInterstitialAd => _cachedInterstitialAd != null;
  DateTime? get lastAppOpenShownAt => _lastAppOpenShownAt;
  DateTime? get lastInterstitialShownAt => _lastInterstitialShownAt;

  void setStudioOperationInProgress(bool inProgress) {
    _isStudioOperationInProgress = inProgress;
  }

  void beginOverlay() {
    _activeOverlayCount += 1;
  }

  void endOverlay() {
    if (_activeOverlayCount > 0) {
      _activeOverlayCount -= 1;
    }
  }

  /// Pure time-bounded dialog suppression (NEVER a sticky boolean).
  void suppressNextAppOpenAd({
    Duration window = const Duration(seconds: 60),
  }) {
    final candidate = _clock().add(window);
    final current = _suppressAppOpenUntil;
    if (current == null || candidate.isAfter(current)) {
      _suppressAppOpenUntil = candidate;
    }
  }

  /// Trims dialog suppression down to `now + 2s` in `finally` right after any
  /// system dialog/sheet finishes so non-showing UMP/ATT checks never swallow resumes.
  void trimAppOpenSuppressionAfterDialog() {
    final trimmed = _clock().add(postDialogTrimmedSuppression);
    final current = _suppressAppOpenUntil;
    if (current == null || current.isAfter(trimmed)) {
      _suppressAppOpenUntil = trimmed;
    }
  }

  bool _isAppOpenDialogSuppressedAt(DateTime now) {
    final until = _suppressAppOpenUntil;
    return until != null && now.isBefore(until);
  }

  bool _isWithinReviewSuppressionAt(DateTime now) {
    final lastReview = _lastReviewPromptAt;
    return lastReview != null &&
        now.difference(lastReview) < reviewSuppressionWindow;
  }

  bool _isWithinGlobalAntiStackGapAt(DateTime now) {
    final lastShown = _lastAnyFullScreenShownAt;
    return lastShown != null &&
        now.difference(lastShown) < minFullScreenAntiStackGap;
  }

  /// Records that a native `InAppReview` prompt triggered, suppressing all
  /// full-screen ads for `3 minutes`.
  void notifyReviewPromptTriggered() {
    _lastReviewPromptAt = _clock();
  }

  Future<void> _hydratePersistedActionsIfNeeded() async {
    if (_hydratedPrefs) return;
    _hydratedPrefs = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      final saved = _prefs?.getInt(prefsKeyNaturalActions) ?? 0;
      _completedNaturalActions = saved.clamp(0, naturalTransitionThreshold);
    } catch (_) {
      // Headless tests without prefs keep in-memory counter.
    }
  }

  Future<void> _persistNaturalActions() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setInt(prefsKeyNaturalActions, _completedNaturalActions);
    } catch (_) {}
  }

  /// Initializes the AdMob SDK and preloads full-screen formats for Free users.
  /// Immediately disposes and exits if Pro is unlocked.
  Future<void> initialize() async {
    await _hydratePersistedActionsIfNeeded();
    if (isProUnlockedReader()) {
      disposeAds();
      return;
    }
    if (!_sdkInitialized) {
      await gateway.initializeSdk(
        onBeginSystemDialog: (window) => suppressNextAppOpenAd(window: window),
        onEndSystemDialog: trimAppOpenSuppressionAfterDialog,
      );
      _sdkInitialized = true;
      notifyListeners();
    }
    await Future.wait<void>(<Future<void>>[
      preloadAppOpenAd(),
      preloadInterstitialAd(),
    ]);
  }

  /// Session-2+ Returning User launch entry (`onboardingCompleted == true`).
  /// Starts cached UMP consent + `AppOpenAd` & `InterstitialAd` preloading on frame 1.
  Future<void> startReturningColdStartWarmUp() async {
    await initialize();
  }

  /// Session-1 First-Install hook triggered when the user begins Onboarding Step 1
  /// (never on raw app launch / Welcome Cover Slide 0).
  Future<void> notifyOnboardingEngagementStarted() async {
    if (_onboardingEngaged || isProUnlockedReader()) return;
    _onboardingEngaged = true;
    // First-install launch does not use Smart Splash cold-start AppOpen.
    _isColdStartSplashOpen = false;
    await initialize();
  }

  /// Permanently closes the Cold-Start Smart Splash window the instant Splash
  /// begins fading into Home so late loads never pop over interactive content.
  void markColdStartSplashWindowClosed() {
    if (!_isColdStartSplashOpen) return;
    _isColdStartSplashOpen = false;
    _isColdStartBoot = false;
    notifyListeners();
  }

  /// Shows a preloaded Cold-Start `AppOpenAd` strictly while `SmartSplashGate`
  /// is still opaque on screen.
  Future<bool> showColdStartAppOpenIfReady() async {
    if (isProUnlockedReader()) {
      disposeAds();
      return false;
    }
    if (!_isColdStartSplashOpen || _isShowingAd) {
      return false;
    }
    final now = _clock();
    if (_isWithinGlobalAntiStackGapAt(now) ||
        _isWithinReviewSuppressionAt(now)) {
      return false;
    }
    if (!hasCachedAppOpenAd) {
      return false;
    }

    final adToShow = _cachedAppOpenAd!;
    _cachedAppOpenAd = null;
    _appOpenLoadedAt = null;
    _isShowingAd = true;
    suppressNextAppOpenAd(window: const Duration(seconds: 30));
    try {
      final shown = await adToShow.show();
      if (shown) {
        final shownAt = _clock();
        _lastAppOpenShownAt = shownAt;
        _lastAnyFullScreenShownAt = shownAt;
      }
      return shown;
    } finally {
      _isShowingAd = false;
      trimAppOpenSuppressionAfterDialog();
      markColdStartSplashWindowClosed();
      if (!isProUnlockedReader()) {
        unawaited(preloadAppOpenAd());
      }
    }
  }

  /// Session-1 Post-Onboarding Transition `InterstitialAd`: presents ONLY if
  /// `hasCachedInterstitialAd == true` right now on the user-initiated final
  /// onboarding CTA tap (never waits on network or pops late after Home renders).
  Future<bool> showPostOnboardingTransitionInterstitialIfReady() async {
    markColdStartSplashWindowClosed();
    if (isProUnlockedReader()) {
      disposeAds();
      return false;
    }
    if (_isStudioOperationInProgress || _isShowingAd) {
      return false;
    }
    final now = _clock();
    if (_isWithinGlobalAntiStackGapAt(now) ||
        _isWithinReviewSuppressionAt(now)) {
      return false;
    }

    final adToShow = _cachedInterstitialAd;
    if (adToShow == null) {
      unawaited(preloadInterstitialAd());
      return false;
    }

    return _presentCachedInterstitial(adToShow);
  }

  /// Presents the GDPR UMP Privacy Options form from Settings.
  Future<void> openPrivacyOptionsForm() async {
    await gateway.showPrivacyOptionsForm(
      onBeginSystemDialog: (window) => suppressNextAppOpenAd(window: window),
      onEndSystemDialog: trimAppOpenSuppressionAfterDialog,
    );
    notifyListeners();
  }

  /// Immediately disposes all cached ads, cancels retry timers, and disables
  /// future displays when Pro unlocks.
  void onProUnlocked() {
    disposeAds();
    notifyListeners();
  }

  void _cancelRetryTimers() {
    _appOpenRetryTimer?.cancel();
    _appOpenRetryTimer = null;
    _interstitialRetryTimer?.cancel();
    _interstitialRetryTimer = null;
  }

  void disposeAds() {
    _cancelRetryTimers();
    _cachedAppOpenAd?.dispose();
    _cachedAppOpenAd = null;
    _appOpenLoadedAt = null;

    _cachedInterstitialAd?.dispose();
    _cachedInterstitialAd = null;
  }

  @override
  void dispose() {
    disposeAds();
    super.dispose();
  }

  void _scheduleAppOpenRetryIfEnabled() {
    if (!_enableRetryTimers || isProUnlockedReader()) return;
    if (_appOpenRetryIndex >= retryBackoffSchedule.length) return;
    _appOpenRetryTimer?.cancel();
    final delay = retryBackoffSchedule[_appOpenRetryIndex];
    _appOpenRetryIndex += 1;
    if (kDebugMode) {
      debugPrint(
        '[AdMob] Scheduling AppOpen retry #$_appOpenRetryIndex in ${delay.inSeconds}s',
      );
    }
    _appOpenRetryTimer = Timer(delay, () {
      _appOpenRetryTimer = null;
      if (!isProUnlockedReader()) {
        unawaited(preloadAppOpenAd());
      }
    });
  }

  void _scheduleInterstitialRetryIfEnabled() {
    if (!_enableRetryTimers || isProUnlockedReader()) return;
    if (_interstitialRetryIndex >= retryBackoffSchedule.length) return;
    _interstitialRetryTimer?.cancel();
    final delay = retryBackoffSchedule[_interstitialRetryIndex];
    _interstitialRetryIndex += 1;
    if (kDebugMode) {
      debugPrint(
        '[AdMob] Scheduling Interstitial retry #$_interstitialRetryIndex in ${delay.inSeconds}s',
      );
    }
    _interstitialRetryTimer = Timer(delay, () {
      _interstitialRetryTimer = null;
      if (!isProUnlockedReader()) {
        unawaited(preloadInterstitialAd());
      }
    });
  }

  Future<void> preloadAppOpenAd() async {
    if (isProUnlockedReader() || _loadingAppOpen || hasCachedAppOpenAd) {
      return;
    }
    if (!_sdkInitialized) {
      await gateway.initializeSdk(
        onBeginSystemDialog: (window) => suppressNextAppOpenAd(window: window),
        onEndSystemDialog: trimAppOpenSuppressionAfterDialog,
      );
      _sdkInitialized = true;
    }
    _loadingAppOpen = true;
    try {
      final adUnitId = AdUnitConfig.appOpenAdUnitId(
        platformOverride: _platformReader(),
      );
      final loaded = await gateway.loadAppOpenAd(adUnitId);
      if (isProUnlockedReader()) {
        loaded?.dispose();
        return;
      }
      if (loaded != null) {
        _cachedAppOpenAd = loaded;
        _appOpenLoadedAt = _clock();
        _appOpenRetryIndex = 0;
        _didColdStartAppOpenFail = false;
        notifyListeners();
      } else {
        if (_isColdStartSplashOpen) {
          _didColdStartAppOpenFail = true;
          notifyListeners();
        }
        _scheduleAppOpenRetryIfEnabled();
      }
    } finally {
      _loadingAppOpen = false;
    }
  }

  Future<void> preloadInterstitialAd() async {
    if (isProUnlockedReader() ||
        _loadingInterstitial ||
        _cachedInterstitialAd != null) {
      return;
    }
    if (!_sdkInitialized) {
      await gateway.initializeSdk(
        onBeginSystemDialog: (window) => suppressNextAppOpenAd(window: window),
        onEndSystemDialog: trimAppOpenSuppressionAfterDialog,
      );
      _sdkInitialized = true;
    }
    _loadingInterstitial = true;
    try {
      final adUnitId = AdUnitConfig.interstitialAdUnitId(
        platformOverride: _platformReader(),
      );
      final loaded = await gateway.loadInterstitialAd(adUnitId);
      if (isProUnlockedReader()) {
        loaded?.dispose();
        return;
      }
      if (loaded != null) {
        _cachedInterstitialAd = loaded;
        _interstitialRetryIndex = 0;
        notifyListeners();
      } else {
        _scheduleInterstitialRetryIfEnabled();
      }
    } finally {
      _loadingInterstitial = false;
    }
  }

  /// Tracks OS lifecycle transitions (`paused`/`hidden` -> `resumed`).
  void onLifecycleStateChanged(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _isColdStartBoot = false;
      _isColdStartSplashOpen = false;
      _lastBackgroundedAt ??= _clock();
    } else if (state == AppLifecycleState.resumed) {
      _appOpenRetryIndex = 0;
      _interstitialRetryIndex = 0;
      unawaited(onAppResumed());
    }
  }

  /// Evaluates whether a Warm-Resume `AppOpenAd` should display upon returning
  /// to foreground (`Background >= 15s`, zero active overlays, outside `60s`
  /// anti-stacking gap, `3m` review window, `2s` trimmed dialog window, and
  /// `3s` `ExternalIntentTracker` grace window).
  Future<bool> onAppResumed() async {
    if (isProUnlockedReader()) {
      disposeAds();
      return false;
    }

    if (_isColdStartBoot) {
      _isColdStartBoot = false;
      _lastBackgroundedAt = null;
      return false;
    }

    final now = _clock();
    final backgroundedAt = _lastBackgroundedAt;
    _lastBackgroundedAt = null;

    // 1. Time-bounded system dialog shield & ExternalIntentAdSuppression (< 3s grace)
    if (_isAppOpenDialogSuppressedAt(now) ||
        externalIntentTracker.shouldSuppressResumeAd(
          graceWindow: externalIntentGraceWindow,
          now: now,
        )) {
      return false;
    }

    // 2. Never interrupt active scanning/cropping/exporting, modal overlays, or another ad
    if (_isStudioOperationInProgress ||
        _activeOverlayCount > 0 ||
        _isShowingAd) {
      return false;
    }

    // 3. Require genuine background duration (>= 15s)
    if (backgroundedAt == null ||
        now.difference(backgroundedAt) < minBackgroundForAppOpen) {
      return false;
    }

    // 4. Respect 60s global anti-stacking gap & 3m review suppression window
    if (_isWithinGlobalAntiStackGapAt(now) ||
        _isWithinReviewSuppressionAt(now)) {
      return false;
    }

    // 5. Discard stale App Open ads cached >= 4 hours
    if (_cachedAppOpenAd != null &&
        _appOpenLoadedAt != null &&
        now.difference(_appOpenLoadedAt!) >= maxAppOpenCacheAge) {
      _cachedAppOpenAd?.dispose();
      _cachedAppOpenAd = null;
      _appOpenLoadedAt = null;
      unawaited(preloadAppOpenAd());
      return false;
    }

    final adToShow = _cachedAppOpenAd;
    if (adToShow == null) {
      unawaited(preloadAppOpenAd());
      return false;
    }

    _cachedAppOpenAd = null;
    _appOpenLoadedAt = null;
    _isShowingAd = true;
    suppressNextAppOpenAd(window: const Duration(seconds: 30));
    try {
      final shown = await adToShow.show();
      if (shown) {
        final shownAt = _clock();
        _lastAppOpenShownAt = shownAt;
        _lastAnyFullScreenShownAt = shownAt;
      }
      return shown;
    } finally {
      _isShowingAd = false;
      trimAppOpenSuppressionAfterDialog();
      if (!isProUnlockedReader()) {
        unawaited(preloadAppOpenAd());
      }
    }
  }

  /// Persisted natural transition counter (`threshold = 3`) stored in
  /// `SharedPreferences` across launches. Never call when entering Settings or Paywall.
  Future<bool> recordNaturalTransitionAndMaybeShowInterstitial() async {
    await _hydratePersistedActionsIfNeeded();
    if (isProUnlockedReader()) {
      disposeAds();
      return false;
    }

    if (_completedNaturalActions < naturalTransitionThreshold) {
      _completedNaturalActions += 1;
      await _persistNaturalActions();
    }

    if (_completedNaturalActions < naturalTransitionThreshold) {
      if (_cachedInterstitialAd == null) {
        unawaited(preloadInterstitialAd());
      }
      return false;
    }

    final now = _clock();
    if (_isStudioOperationInProgress ||
        _activeOverlayCount > 0 ||
        _isShowingAd ||
        _isWithinGlobalAntiStackGapAt(now) ||
        _isWithinReviewSuppressionAt(now)) {
      // Clamp at threshold so the next eligible transition displays cleanly.
      _completedNaturalActions = naturalTransitionThreshold;
      await _persistNaturalActions();
      return false;
    }

    final adToShow = _cachedInterstitialAd;
    if (adToShow == null) {
      unawaited(preloadInterstitialAd());
      return false;
    }

    final shown = await _presentCachedInterstitial(adToShow);
    if (shown) {
      _completedNaturalActions = 0;
      await _persistNaturalActions();
    }
    return shown;
  }

  /// Displays a preloaded `InterstitialAd` on Post-Export Celebration whenever
  /// outside the `60-second` global anti-stacking gap and `3-minute` review
  /// suppression window, never waiting on network fetches if not ready.
  Future<bool> maybeShowPostExportInterstitial() async {
    await _hydratePersistedActionsIfNeeded();
    if (isProUnlockedReader()) {
      disposeAds();
      return false;
    }
    if (_isStudioOperationInProgress || _isShowingAd) {
      return false;
    }

    final now = _clock();
    if (_isWithinGlobalAntiStackGapAt(now) ||
        _isWithinReviewSuppressionAt(now)) {
      return false;
    }

    final adToShow = _cachedInterstitialAd;
    if (adToShow == null) {
      unawaited(preloadInterstitialAd());
      return false;
    }

    final shown = await _presentCachedInterstitial(adToShow);
    if (shown) {
      _completedNaturalActions = 0;
      await _persistNaturalActions();
    }
    return shown;
  }

  Future<bool> _presentCachedInterstitial(
    LoadedFullScreenAdHandle adToShow,
  ) async {
    _cachedInterstitialAd = null;
    _isShowingAd = true;
    suppressNextAppOpenAd(window: const Duration(seconds: 30));
    try {
      final shown = await adToShow.show();
      if (shown) {
        final shownAt = _clock();
        _lastInterstitialShownAt = shownAt;
        _lastAnyFullScreenShownAt = shownAt;
      }
      return shown;
    } finally {
      _isShowingAd = false;
      trimAppOpenSuppressionAfterDialog();
      if (!isProUnlockedReader()) {
        unawaited(preloadInterstitialAd());
      }
    }
  }
}

final adMobGatewayProvider = Provider<AdMobGateway>((ref) {
  return ProductionAdMobGateway();
});

final adClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final adCoordinatorProvider = Provider<AdCoordinator>((ref) {
  final gateway = ref.watch(adMobGatewayProvider);
  final intentTracker = ref.watch(externalIntentTrackerProvider);
  final clock = ref.watch(adClockProvider);

  final coordinator = AdCoordinator(
    gateway: gateway,
    externalIntentTracker: intentTracker,
    isProUnlockedReader: () => ref.read(proEntitlementStateProvider),
    clock: clock,
    platformReader: () =>
        ref.read(targetPlatformOverrideProvider) ?? defaultTargetPlatform,
  );

  ref.listen<bool>(proEntitlementStateProvider, (previous, next) {
    if (next) {
      coordinator.onProUnlocked();
    }
  });

  ref.onDispose(coordinator.dispose);
  return coordinator;
});
