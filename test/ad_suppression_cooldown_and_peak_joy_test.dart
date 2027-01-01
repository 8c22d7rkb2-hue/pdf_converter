import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf_converter/core/ads/ad_coordinator.dart';
import 'package:pdf_converter/core/ads/ad_unit_config.dart';
import 'package:pdf_converter/core/config/app_legal_config.dart';
import 'package:pdf_converter/core/review/peak_joy_review_service.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AdUnitConfig strict test-ID safety, production IDs & Privacy URL', () {
    test('Serves official Google Test Ad Unit IDs whenever not in release mode', () {
      expect(
        AdUnitConfig.appOpenAdUnitId(
          platformOverride: TargetPlatform.android,
          releaseModeOverride: false,
        ),
        AdUnitConfig.androidTestAppOpenId,
      );
      expect(
        AdUnitConfig.interstitialAdUnitId(
          platformOverride: TargetPlatform.android,
          releaseModeOverride: false,
        ),
        AdUnitConfig.androidTestInterstitialId,
      );
      expect(
        AdUnitConfig.appOpenAdUnitId(
          platformOverride: TargetPlatform.iOS,
          releaseModeOverride: false,
        ),
        AdUnitConfig.iosTestAppOpenId,
      );
      expect(
        AdUnitConfig.interstitialAdUnitId(
          platformOverride: TargetPlatform.iOS,
          releaseModeOverride: false,
        ),
        AdUnitConfig.iosTestInterstitialId,
      );
    });

    test('Serves configured Production Ad Unit IDs strictly in release mode & locks Privacy Policy URL', () {
      expect(
        AdUnitConfig.androidProdAppId,
        'ca-app-pub-7700041399481940~9124067464',
      );
      expect(
        AdUnitConfig.iosProdAppId,
        'ca-app-pub-7700041399481940~6721265408',
      );
      expect(
        AdUnitConfig.appOpenAdUnitId(
          platformOverride: TargetPlatform.android,
          releaseModeOverride: true,
        ),
        'ca-app-pub-7700041399481940/6577795176',
      );
      expect(
        AdUnitConfig.interstitialAdUnitId(
          platformOverride: TargetPlatform.android,
          releaseModeOverride: true,
        ),
        'ca-app-pub-7700041399481940/4412506697',
      );
      expect(
        AdUnitConfig.appOpenAdUnitId(
          platformOverride: TargetPlatform.iOS,
          releaseModeOverride: true,
        ),
        'ca-app-pub-7700041399481940/9377747120',
      );
      expect(
        AdUnitConfig.interstitialAdUnitId(
          platformOverride: TargetPlatform.iOS,
          releaseModeOverride: true,
        ),
        'ca-app-pub-7700041399481940/6807424107',
      );
      expect(
        AppLegalConfig.privacyPolicyUrl,
        'https://sorastudioad.blogspot.com/2026/12/pdf-converter-signer-privacy-policy.html',
      );
    });
  });

  group('AdCoordinator Smart Splash, 15s Warm Resume, 60s Gap, Persisted Actions & Pro Shutoff', () {
    late DateTime now;
    late MockAdMobGateway mockAds;
    late ExternalIntentTracker intentTracker;
    late bool isProUnlocked;
    late AdCoordinator adCoordinator;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      now = DateTime(2026, 7, 1, 10, 0, 0);
      mockAds = MockAdMobGateway();
      intentTracker = ExternalIntentTracker(clock: () => now);
      isProUnlocked = false;

      adCoordinator = AdCoordinator(
        gateway: mockAds,
        externalIntentTracker: intentTracker,
        isProUnlockedReader: () => isProUnlocked,
        clock: () => now,
        platformReader: () => TargetPlatform.android,
        enableRetryTimers: false,
      );
      await adCoordinator.initialize();
    });

    test(
      'Shows Cold-Start AppOpen strictly while Smart Splash is open and permanently locks out late popups after close',
      () async {
        expect(adCoordinator.isColdStartSplashOpen, isTrue);
        final shownWhileSplashOpaque =
            await adCoordinator.showColdStartAppOpenIfReady();
        expect(shownWhileSplashOpaque, isTrue);
        expect(mockAds.appOpenShownCount, 1);
        expect(adCoordinator.isColdStartSplashOpen, isFalse);

        // Even after advancing past 60s anti-stacking gap, Cold-Start AppOpen cannot pop again
        now = now.add(const Duration(minutes: 2));
        expect(await adCoordinator.showColdStartAppOpenIfReady(), isFalse);
        expect(mockAds.appOpenShownCount, 1);
      },
    );

    test(
      'Suppresses Warm-Resume AppOpen across all 6 ExternalIntentSources + 3s grace window & trimmed 2s dialog window, then shows after >= 15s background',
      () async {
        adCoordinator.markColdStartSplashWindowClosed();

        // 1. Verify suppression during and within 2.5s after every ExternalIntentSource
        for (final source in ExternalIntentSource.values) {
          final flowCompleter = Completer<void>();
          final flowFuture = intentTracker.runExternalFlow<void>(
            source,
            () => flowCompleter.future,
          );

          adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
          now = now.add(const Duration(seconds: 20));

          final shownDuringActive = await adCoordinator.onAppResumed();
          expect(
            shownDuringActive,
            isFalse,
            reason: 'Expected suppression while $source is active',
          );

          flowCompleter.complete();
          await flowFuture;

          // Background -> resume within 2.5s (< 3s grace window) -> still suppressed
          adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
          now = now.add(const Duration(milliseconds: 2500));
          final shownWithinGrace = await adCoordinator.onAppResumed();
          expect(
            shownWithinGrace,
            isFalse,
            reason: 'Expected suppression within 3s grace window after $source',
          );
          expect(mockAds.appOpenShownCount, 0);

          now = now.add(const Duration(seconds: 5));
        }

        // 2. Non-sticky dialog suppression trims cleanly down to 2s
        adCoordinator.suppressNextAppOpenAd(window: const Duration(seconds: 60));
        adCoordinator.trimAppOpenSuppressionAfterDialog();
        adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 1));
        expect(await adCoordinator.onAppResumed(), isFalse);

        // 3. Past 2s trimmed dialog window: < 15s background is ignored
        now = now.add(const Duration(seconds: 3));
        adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 10));
        expect(await adCoordinator.onAppResumed(), isFalse);
        expect(mockAds.appOpenShownCount, 0);

        // 4. Genuine background (>= 15s) -> resume for Free user shows 1 App Open ad
        adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 16));
        final genuineResumeShown = await adCoordinator.onAppResumed();
        expect(genuineResumeShown, isTrue);
        expect(mockAds.appOpenShownCount, 1);

        // 5. Stale 4h+ App Open cache is discarded safely without showing expired ad
        now = now.add(const Duration(hours: 4, minutes: 5));
        adCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 20));
        final staleShown = await adCoordinator.onAppResumed();
        expect(staleShown, isFalse);
        expect(mockAds.appOpenShownCount, 1);
      },
    );

    test(
      'Enforces 60-second global anti-stacking gap, persisted threshold=3 transitions, Session-1 Post-Onboarding Interstitial & immediate Pro shutoff',
      () async {
        // Session-1 Post-Onboarding Transition Interstitial shows immediately if ready
        final onboardingAdShown = await adCoordinator
            .showPostOnboardingTransitionInterstitialIfReady();
        expect(onboardingAdShown, isTrue);
        expect(mockAds.interstitialShownCount, 1);

        // t = +30s: suppressed by 60-second global anti-stacking gap
        now = now.add(const Duration(seconds: 30));
        expect(await adCoordinator.maybeShowPostExportInterstitial(), isFalse);
        expect(mockAds.interstitialShownCount, 1);

        // t = +59s: still inside 60s gap -> suppressed
        now = DateTime(2026, 7, 1, 10, 0, 59);
        expect(await adCoordinator.maybeShowPostExportInterstitial(), isFalse);
        expect(mockAds.interstitialShownCount, 1);

        // t = +61s: 60s gap elapsed -> Post-Export Interstitial #2 shows
        now = DateTime(2026, 7, 1, 10, 1, 1);
        expect(await adCoordinator.maybeShowPostExportInterstitial(), isTrue);
        expect(mockAds.interstitialShownCount, 2);

        // Persisted natural transitions across sessions (threshold = 3)
        now = now.add(const Duration(seconds: 65));
        expect(
          await adCoordinator.recordNaturalTransitionAndMaybeShowInterstitial(),
          isFalse,
        );
        expect(
          await adCoordinator.recordNaturalTransitionAndMaybeShowInterstitial(),
          isFalse,
        );
        expect(adCoordinator.completedNaturalActions, 2);

        // Simulate app restart reading persisted counter (2) from SharedPreferences
        final restartedCoordinator = AdCoordinator(
          gateway: mockAds,
          externalIntentTracker: intentTracker,
          isProUnlockedReader: () => isProUnlocked,
          clock: () => now,
          platformReader: () => TargetPlatform.android,
          enableRetryTimers: false,
        );
        await restartedCoordinator.initialize();
        expect(restartedCoordinator.completedNaturalActions, 2);

        // 3rd natural transition triggers Interstitial #3 and resets counter to 0
        expect(
          await restartedCoordinator
              .recordNaturalTransitionAndMaybeShowInterstitial(),
          isTrue,
        );
        expect(mockAds.interstitialShownCount, 3);
        expect(restartedCoordinator.completedNaturalActions, 0);

        // Unlock Pro -> immediate shutoff of all App Open & Interstitial ads
        isProUnlocked = true;
        restartedCoordinator.onProUnlocked();
        expect(restartedCoordinator.hasCachedAppOpenAd, isFalse);
        expect(restartedCoordinator.hasCachedInterstitialAd, isFalse);

        now = now.add(const Duration(minutes: 10));
        restartedCoordinator.onLifecycleStateChanged(AppLifecycleState.paused);
        now = now.add(const Duration(seconds: 20));
        expect(await restartedCoordinator.onAppResumed(), isFalse);
        expect(
          await restartedCoordinator.maybeShowPostExportInterstitial(),
          isFalse,
        );
        expect(mockAds.interstitialShownCount, 3);
      },
    );
  });

  group('PeakJoyReviewService, 3-Minute Review Shield & Non-Collision', () {
    test(
      'Triggers review on 2nd export, skips Interstitial, suppresses ads for 3 minutes, and enforces 60-day review cooldown',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        var now = DateTime(2026, 8, 1, 9, 0, 0);
        final mockAds = MockAdMobGateway();
        final mockReview = MockInAppReviewGateway(available: true);
        final tracker = ExternalIntentTracker(clock: () => now);
        final ads = AdCoordinator(
          gateway: mockAds,
          externalIntentTracker: tracker,
          isProUnlockedReader: () => false,
          clock: () => now,
          enableRetryTimers: false,
        );
        await ads.initialize();

        final reviewService = PeakJoyReviewService(
          gateway: mockReview,
          externalIntentTracker: tracker,
          clock: () => now,
        );
        final coordinator = PostExportExperienceCoordinator(
          reviewService: reviewService,
          adCoordinator: ads,
        );

        // 1st normal export -> NO review prompt, Interstitial #1 shows
        final first = await coordinator.onExportCelebrationShown(
          exportedSizeBytes: 900000,
        );
        expect(first.reviewPrompted, isFalse);
        expect(first.interstitialShown, isTrue);
        expect(mockReview.requestReviewCalls, 0);
        expect(mockAds.interstitialShownCount, 1);

        // Advance 2m (past 60s ad gap) -> 2nd export triggers Peak-Joy review
        // AND skips Interstitial + arms 3-minute review suppression shield
        now = now.add(const Duration(minutes: 2));
        final second = await coordinator.onExportCelebrationShown(
          exportedSizeBytes: 850000,
        );
        expect(second.reviewPrompted, isTrue);
        expect(second.interstitialShown, isFalse);
        expect(mockReview.requestReviewCalls, 1);
        expect(mockAds.interstitialShownCount, 1);
        expect(tracker.lastSource, ExternalIntentSource.systemPermission);

        // 2 minutes after review (< 3-minute review shield) -> ads remain suppressed
        now = now.add(const Duration(minutes: 2));
        final within3mReviewShield = await coordinator.onExportCelebrationShown(
          exportedSizeBytes: 820000,
        );
        expect(within3mReviewShield.reviewPrompted, isFalse);
        expect(within3mReviewShield.interstitialShown, isFalse);
        expect(mockAds.interstitialShownCount, 1);

        // 3m 10s after review -> ads resume normally, review stays on 60-day cooldown
        now = now.add(const Duration(minutes: 1, seconds: 15));
        final after3mShield = await coordinator.onExportCelebrationShown(
          beforeSizeBytes: 10000000,
          exportedSizeBytes: 2000000,
        );
        expect(after3mShield.reviewPrompted, isFalse);
        expect(after3mShield.interstitialShown, isTrue);
        expect(mockReview.requestReviewCalls, 1);
        expect(mockAds.interstitialShownCount, 2);
      },
    );

    test(
      'Triggers review immediately on 1st export when compression savings >= 60%',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final now = DateTime(2026, 9, 1, 14, 0, 0);
        final mockAds = MockAdMobGateway();
        final mockReview = MockInAppReviewGateway(available: true);
        final tracker = ExternalIntentTracker(clock: () => now);
        final ads = AdCoordinator(
          gateway: mockAds,
          externalIntentTracker: tracker,
          isProUnlockedReader: () => false,
          clock: () => now,
          enableRetryTimers: false,
        );
        await ads.initialize();

        final coordinator = PostExportExperienceCoordinator(
          reviewService: PeakJoyReviewService(
            gateway: mockReview,
            externalIntentTracker: tracker,
            clock: () => now,
          ),
          adCoordinator: ads,
        );

        // 10.0 MB -> 2.5 MB = 75% saved (>= 60%) on 1st export
        final outcome = await coordinator.onExportCelebrationShown(
          beforeSizeBytes: 10000000,
          exportedSizeBytes: 2500000,
        );
        expect(outcome.reviewPrompted, isTrue);
        expect(outcome.interstitialShown, isFalse);
        expect(mockReview.requestReviewCalls, 1);
        expect(mockAds.interstitialShownCount, 0);
      },
    );
  });
}
