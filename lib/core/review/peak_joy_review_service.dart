import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ads/ad_coordinator.dart';
import '../services/external_intent_tracker.dart';

/// Testable seam around `in_app_review`.
abstract class InAppReviewGateway {
  Future<bool> isAvailable();
  Future<void> requestReview();
}

/// Production gateway delegating to `InAppReview.instance` on Android & iOS.
class ProductionInAppReviewGateway implements InAppReviewGateway {
  bool get _isMobileOs =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Future<bool> isAvailable() async {
    if (!_isMobileOs) return false;
    try {
      return await InAppReview.instance.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> requestReview() async {
    if (!_isMobileOs) return;
    try {
      await InAppReview.instance.requestReview();
    } catch (_) {
      // OS review prompt is best-effort and quota-managed by StoreKit / Play Core.
    }
  }
}

/// Deterministic mock gateway for automated Phase 7 tests.
class MockInAppReviewGateway implements InAppReviewGateway {
  MockInAppReviewGateway({this.available = true});

  bool available;
  int isAvailableCalls = 0;
  int requestReviewCalls = 0;

  @override
  Future<bool> isAvailable() async {
    isAvailableCalls += 1;
    return available;
  }

  @override
  Future<void> requestReview() async {
    requestReviewCalls += 1;
  }
}

/// Triggers `in_app_review` strictly at Peak-Joy moments (`SPEC_LOCK.md` Section 7):
/// - User completes their **2nd successful PDF export**, OR
/// - User achieves **`>= 60%` compression file-size savings**
/// Enforces a strict **60-day cooldown** and wraps the OS review dialog inside
/// `ExternalIntentTracker(ExternalIntentSource.systemPermission)`.
class PeakJoyReviewService {
  PeakJoyReviewService({
    required this.gateway,
    required this.externalIntentTracker,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String prefsKeyTotalCompletedExports = 'total_completed_exports';
  static const String prefsKeyLastReviewPromptEpochMs =
      'last_review_prompt_epoch_ms';
  static const Duration reviewCooldown = Duration(days: 60);
  static const double highCompressionSavingsThreshold = 0.60;

  final InAppReviewGateway gateway;
  final ExternalIntentTracker externalIntentTracker;
  final DateTime Function() _clock;
  int _fallbackExports = 0;
  DateTime? _fallbackLastPromptAt;

  Future<bool> evaluateAndMaybeRequestReview({
    double? compressionSavedRatio,
  }) async {
    SharedPreferences? prefs;
    int currentExports;
    DateTime? lastPromptAt;
    final now = _clock();

    try {
      prefs = await SharedPreferences.getInstance();
      final previousExports = prefs.getInt(prefsKeyTotalCompletedExports) ?? 0;
      currentExports = previousExports + 1;
      await prefs.setInt(prefsKeyTotalCompletedExports, currentExports);
      final lastEpochMs = prefs.getInt(prefsKeyLastReviewPromptEpochMs);
      if (lastEpochMs != null) {
        lastPromptAt = DateTime.fromMillisecondsSinceEpoch(lastEpochMs);
      }
    } catch (_) {
      _fallbackExports += 1;
      currentExports = _fallbackExports;
      lastPromptAt = _fallbackLastPromptAt;
    }

    if (lastPromptAt != null &&
        now.difference(lastPromptAt) < reviewCooldown) {
      return false;
    }

    final hitSecondExport = currentExports == 2;
    final hitHighCompression =
        (compressionSavedRatio ?? 0.0) >= highCompressionSavingsThreshold;
    if (!hitSecondExport && !hitHighCompression) {
      return false;
    }

    final available = await gateway.isAvailable();
    if (!available) {
      return false;
    }

    await externalIntentTracker.runExternalFlow<void>(
      ExternalIntentSource.systemPermission,
      () => gateway.requestReview(),
    );
    final promptedAt = _clock();
    _fallbackLastPromptAt = promptedAt;
    try {
      await prefs?.setInt(
        prefsKeyLastReviewPromptEpochMs,
        promptedAt.millisecondsSinceEpoch,
      );
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
    return true;
  }
}

@immutable
class PostExportExperienceResult {
  const PostExportExperienceResult({
    required this.reviewPrompted,
    required this.interstitialShown,
  });

  final bool reviewPrompted;
  final bool interstitialShown;
}

/// Orchestrates Peak-Joy review evaluation and Post-Export Celebration
/// Interstitial ads with a strict **Non-Collision Rule**:
/// whenever `in_app_review` fires on a celebration, the Interstitial ad is
/// skipped for that celebration so an ad never interrupts a 5-star review moment.
class PostExportExperienceCoordinator {
  const PostExportExperienceCoordinator({
    required this.reviewService,
    required this.adCoordinator,
  });

  final PeakJoyReviewService reviewService;
  final AdCoordinator adCoordinator;

  Future<PostExportExperienceResult> onExportCelebrationShown({
    required int exportedSizeBytes,
    int? beforeSizeBytes,
  }) async {
    double? savedRatio;
    if (beforeSizeBytes != null &&
        beforeSizeBytes > 0 &&
        beforeSizeBytes > exportedSizeBytes) {
      savedRatio = (beforeSizeBytes - exportedSizeBytes) / beforeSizeBytes;
    }

    final reviewShown = await reviewService.evaluateAndMaybeRequestReview(
      compressionSavedRatio: savedRatio,
    );
    if (reviewShown) {
      adCoordinator.notifyReviewPromptTriggered();
      return const PostExportExperienceResult(
        reviewPrompted: true,
        interstitialShown: false,
      );
    }

    final adShown = await adCoordinator.maybeShowPostExportInterstitial();
    return PostExportExperienceResult(
      reviewPrompted: false,
      interstitialShown: adShown,
    );
  }
}

final inAppReviewGatewayProvider = Provider<InAppReviewGateway>((ref) {
  return ProductionInAppReviewGateway();
});

final reviewClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final peakJoyReviewServiceProvider = Provider<PeakJoyReviewService>((ref) {
  return PeakJoyReviewService(
    gateway: ref.watch(inAppReviewGatewayProvider),
    externalIntentTracker: ref.watch(externalIntentTrackerProvider),
    clock: ref.watch(reviewClockProvider),
  );
});

final postExportExperienceCoordinatorProvider =
    Provider<PostExportExperienceCoordinator>((ref) {
  return PostExportExperienceCoordinator(
    reviewService: ref.watch(peakJoyReviewServiceProvider),
    adCoordinator: ref.watch(adCoordinatorProvider),
  );
});
