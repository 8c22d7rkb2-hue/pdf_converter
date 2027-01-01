import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/monetization/presentation/pro_paywall_screen.dart';
import '../../l10n/app_localizations.dart';

/// Categorizes why an operation surfaced the non-watermarked Pro upgrade prompt.
enum QuotaBlockReason {
  dailyAdvancedLimitReached,
  proPortalTierRequired,
  hankoProRequired,
  passwordLockProRequired,
  privateVaultProRequired,
}

/// Zero-watermark quota policy defined in `SPEC_LOCK.md` Section 7:
/// - Free Plan:
///   - Unlimited Photo/Scan-to-PDF documents up to 5 pages/doc
///   - 2 free Advanced Tool exports per local calendar day (including Ink Signature)
///   - `< 2 MB` Job/Gov Portal Compression, 3-Style Japanese Hanko (`電子印鑑`),
///     AES Password Lock/Unlock, and Biometric Private Vault reserved for Pro
/// - ZERO Watermarks: Free and Pro exports alike are 100% watermark-free.
@immutable
class StudioQuotaPolicy {
  const StudioQuotaPolicy({
    this.isProUnlocked = false,
    this.usedAdvancedExportsToday = 0,
    this.onRecordAdvancedExport,
  });

  static const int freeMaxPagesPerScanDoc = 5;
  static const int proMaxPagesPerScanDoc = 500;
  static const int freeAdvancedExportsPerDay = 2;
  static const int freeDailyAdvancedExports = freeAdvancedExportsPerDay;

  final bool isProUnlocked;
  final int usedAdvancedExportsToday;
  final Future<void> Function()? onRecordAdvancedExport;

  /// Strict zero-watermark guarantee across every tier.
  bool get stampsWatermark => false;

  int get maxPagesPerScanDoc =>
      isProUnlocked ? proMaxPagesPerScanDoc : freeMaxPagesPerScanDoc;

  int remainingScanPagesAllowed(int currentPageCount) {
    final remaining = maxPagesPerScanDoc - currentPageCount;
    return remaining > 0 ? remaining : 0;
  }

  int get remainingFreeAdvancedExportsToday {
    if (isProUnlocked) return 999999;
    final left = freeAdvancedExportsPerDay - usedAdvancedExportsToday;
    return left > 0 ? left : 0;
  }

  bool get canRunAdvancedToolExport =>
      isProUnlocked || remainingFreeAdvancedExportsToday > 0;

  bool get canUseUnder2MbPortalCompression => isProUnlocked;
  bool get canUseHankoSuite => isProUnlocked;
  bool get canUseAesPasswordLock => isProUnlocked;
  bool get canUsePrivateVault => isProUnlocked;

  Future<void> recordAdvancedToolExport() async {
    if (isProUnlocked) return;
    await onRecordAdvancedExport?.call();
  }

  static String prefsKeyForDate(DateTime localDate) {
    final y = localDate.year.toString().padLeft(4, '0');
    final m = localDate.month.toString().padLeft(2, '0');
    final d = localDate.day.toString().padLeft(2, '0');
    return 'quota_adv_exports_$y-$m-$d';
  }
}

/// Injectable clock for deterministic daily quota tests.
final quotaClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Controls whether Pro entitlement is unlocked (wired to IAP in Phase 7;
/// easily overridden in unit and widget tests).
final proEntitlementStateProvider = StateProvider<bool>((ref) => false);

/// Tracks daily Advanced Tool export usage backed by `SharedPreferences`
/// (`quota_adv_exports_YYYY-MM-DD`).
class DailyAdvancedExportQuotaNotifier extends StateNotifier<int> {
  DailyAdvancedExportQuotaNotifier({
    required this.clock,
    int initialUsedToday = 0,
  }) : super(initialUsedToday) {
    _hydrateFromPrefs();
  }

  final DateTime Function() clock;
  String? _loadedDateKey;

  Future<void> _hydrateFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = StudioQuotaPolicy.prefsKeyForDate(clock());
      _loadedDateKey = key;
      final saved = prefs.getInt(key) ?? 0;
      if (mounted && saved > state) {
        state = saved;
      }
    } catch (_) {
      // Headless widget tests without mocked SharedPreferences retain in-memory count.
    }
  }

  Future<void> incrementUsage() async {
    final todayKey = StudioQuotaPolicy.prefsKeyForDate(clock());
    if (_loadedDateKey != null && _loadedDateKey != todayKey) {
      _loadedDateKey = todayKey;
      state = 1;
    } else {
      _loadedDateKey = todayKey;
      state = state + 1;
    }

    final currentCount = state;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(todayKey, currentCount);
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }
}

final dailyAdvancedExportsUsedProvider =
    StateNotifierProvider<DailyAdvancedExportQuotaNotifier, int>((ref) {
  final clock = ref.watch(quotaClockProvider);
  return DailyAdvancedExportQuotaNotifier(clock: clock);
});

/// Riverpod provider exposing the active [StudioQuotaPolicy].
final studioQuotaPolicyProvider = Provider<StudioQuotaPolicy>((ref) {
  final isPro = ref.watch(proEntitlementStateProvider);
  final usedToday = ref.watch(dailyAdvancedExportsUsedProvider);
  final notifier = ref.read(dailyAdvancedExportsUsedProvider.notifier);

  return StudioQuotaPolicy(
    isProUnlocked: isPro,
    usedAdvancedExportsToday: usedToday,
    onRecordAdvancedExport: notifier.incrementUsage,
  );
});

/// Returns the localized explanation string for [reason].
String localizedQuotaBlockMessage(
  AppLocalizations l10n,
  QuotaBlockReason reason,
) {
  return switch (reason) {
    QuotaBlockReason.dailyAdvancedLimitReached =>
      l10n.quotaDailyLimitReachedBanner,
    QuotaBlockReason.proPortalTierRequired => l10n.quotaProPortalTierBanner,
    QuotaBlockReason.hankoProRequired => l10n.quotaHankoProBanner,
    QuotaBlockReason.passwordLockProRequired => l10n.quotaPasswordProBanner,
    QuotaBlockReason.privateVaultProRequired => l10n.quotaVaultProBanner,
  };
}

/// Launches the full Apple 3.1.2 & Play Billing compliant [ProPaywallScreen]
/// whenever a user hits a non-watermarked Free quota limit or Pro tool gate.
Future<void> showProUpgradePromptSheet(
  BuildContext context, {
  required QuotaBlockReason reason,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => ProPaywallScreen(triggerReason: reason),
    ),
  );
}
