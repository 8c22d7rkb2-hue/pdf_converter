import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_coordinator.dart';
import '../monetization/free_quota_hook.dart';
import '../settings/app_preferences_controller.dart';
import '../theme/app_colors.dart';

/// Controls whether [SmartSplashGate] runs its timed cold-start splash hold.
/// Defaults to `true` on real Android & iOS mobile devices and `false` on
/// desktop `flutter test` hosts (overridable in dedicated Smart Splash tests).
final smartSplashEnabledProvider = Provider<bool>((ref) {
  return !kIsWeb && (Platform.isAndroid || Platform.isIOS);
});

/// Session-2+ Smart Splash Cold-Start Gate (`sora-admob-monetization`):
/// - Renders the authentic high-resolution `assets/images/app_logo.png` in a
///   sculpted rounded squircle matching native Android & iOS LaunchScreens.
/// - Holds at least `950ms` (`minBrandHold`) and up to `3200ms` (`maxWait`) for
///   returning free-tier users (`onboardingCompleted == true && !isPro`).
/// - Exits early at `1350ms` (`noFillExitHold`) on `No Fill` / load failure.
/// - Presents `AppOpenAd` strictly while Splash is still opaque, and calls
///   `markColdStartSplashWindowClosed()` the instant Splash begins fading out
///   so late cold-start ad loads never pop over interactive content.
class SmartSplashGate extends ConsumerStatefulWidget {
  const SmartSplashGate({
    super.key,
    required this.child,
  });

  final Widget child;

  static const Duration minBrandHold = Duration(milliseconds: 950);
  static const Duration noFillExitHold = Duration(milliseconds: 1350);
  static const Duration maxWait = Duration(milliseconds: 3200);
  static const Duration fadeDuration = Duration(milliseconds: 220);

  @override
  ConsumerState<SmartSplashGate> createState() => _SmartSplashGateState();
}

class _SmartSplashGateState extends ConsumerState<SmartSplashGate> {
  bool _showSplashOverlay = false;
  bool _fadingOut = false;
  bool _settled = false;
  DateTime? _startedAt;
  Timer? _minHoldTimer;
  Timer? _noFillTimer;
  Timer? _maxWaitTimer;
  Timer? _fadeOutTimer;
  AdCoordinator? _attachedCoordinator;

  @override
  void initState() {
    super.initState();
    final enabled = ref.read(smartSplashEnabledProvider);
    final onboardingDone = ref.read(onboardingCompletedProvider);
    final isPro = ref.read(proEntitlementStateProvider);
    final coordinator = ref.read(adCoordinatorProvider);

    if (!enabled || !onboardingDone || isPro) {
      _settled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          coordinator.markColdStartSplashWindowClosed();
        }
      });
      return;
    }

    _showSplashOverlay = true;
    _startedAt = DateTime.now();
    _attachedCoordinator = coordinator;
    coordinator.addListener(_onAdStateChanged);

    _minHoldTimer = Timer(SmartSplashGate.minBrandHold, _evaluateSplashExit);
    _noFillTimer = Timer(SmartSplashGate.noFillExitHold, _evaluateSplashExit);
    _maxWaitTimer = Timer(SmartSplashGate.maxWait, _closeSplashAndLockout);
  }

  @override
  void dispose() {
    _attachedCoordinator?.removeListener(_onAdStateChanged);
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _minHoldTimer?.cancel();
    _noFillTimer?.cancel();
    _maxWaitTimer?.cancel();
    _fadeOutTimer?.cancel();
  }

  void _onAdStateChanged() {
    if (!mounted || _settled || _fadingOut) return;
    _evaluateSplashExit();
  }

  Future<void> _evaluateSplashExit() async {
    if (!mounted || _settled || _fadingOut) return;
    if (ref.read(proEntitlementStateProvider)) {
      _closeSplashAndLockout();
      return;
    }

    final started = _startedAt ?? DateTime.now();
    final elapsed = DateTime.now().difference(started);
    if (elapsed < SmartSplashGate.minBrandHold) {
      return;
    }

    final coordinator = ref.read(adCoordinatorProvider);
    if (coordinator.hasCachedAppOpenAd) {
      _cancelTimers();
      await coordinator.showColdStartAppOpenIfReady();
      if (mounted) {
        _closeSplashAndLockout();
      }
      return;
    }

    if (coordinator.didColdStartAppOpenFail &&
        elapsed >= SmartSplashGate.noFillExitHold) {
      _closeSplashAndLockout();
    }
  }

  void _closeSplashAndLockout() {
    if (_settled || _fadingOut) return;
    _cancelTimers();
    _fadingOut = true;
    ref.read(adCoordinatorProvider).markColdStartSplashWindowClosed();
    if (mounted) {
      setState(() {});
    }
    _fadeOutTimer = Timer(SmartSplashGate.fadeDuration, () {
      if (!mounted) return;
      setState(() {
        _showSplashOverlay = false;
        _settled = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_showSplashOverlay) {
      return widget.child;
    }

    final palette = context.studioPalette;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        IgnorePointer(
          ignoring: _fadingOut,
          child: AnimatedOpacity(
            key: const ValueKey<String>('smart_splash_overlay'),
            opacity: _fadingOut ? 0.0 : 1.0,
            duration: SmartSplashGate.fadeDuration,
            curve: Curves.easeOutCubic,
            child: ColoredBox(
              color: palette.canvas,
              child: Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: palette.heroShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
