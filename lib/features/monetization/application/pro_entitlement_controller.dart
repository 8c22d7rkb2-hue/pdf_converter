import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/ads/ad_coordinator.dart';
import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../data/billing_gateway.dart';
import '../domain/pro_product_catalog.dart';

/// Feedback event surfaced to `ProPaywallScreen` / `SettingsScreen` snackbars.
enum BillingUiFeedback {
  none,
  restoredSuccess,
  restoreFoundNothing,
  purchaseError,
}

@immutable
class ProEntitlementState {
  const ProEntitlementState({
    this.isProUnlocked = false,
    this.activeProductId,
    this.offers = ProProductCatalog.fallbackOffers,
    this.selectedProductId = ProProductCatalog.yearlyId,
    this.isProcessing = false,
    this.storeAvailable = false,
    this.feedback = BillingUiFeedback.none,
  });

  final bool isProUnlocked;
  final String? activeProductId;
  final List<ProPlanOffer> offers;
  final String selectedProductId;
  final bool isProcessing;
  final bool storeAvailable;
  final BillingUiFeedback feedback;

  ProPlanOffer get selectedOffer {
    for (final offer in offers) {
      if (offer.productId == selectedProductId) return offer;
    }
    return offers.isNotEmpty
        ? offers.first
        : ProProductCatalog.fallbackOffers.first;
  }

  ProEntitlementState copyWith({
    bool? isProUnlocked,
    String? activeProductId,
    List<ProPlanOffer>? offers,
    String? selectedProductId,
    bool? isProcessing,
    bool? storeAvailable,
    BillingUiFeedback? feedback,
  }) {
    return ProEntitlementState(
      isProUnlocked: isProUnlocked ?? this.isProUnlocked,
      activeProductId: activeProductId ?? this.activeProductId,
      offers: offers ?? this.offers,
      selectedProductId: selectedProductId ?? this.selectedProductId,
      isProcessing: isProcessing ?? this.isProcessing,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      feedback: feedback ?? this.feedback,
    );
  }
}

/// Manages Pro IAP catalog loading, purchase & restore flows (wrapped inside
/// `ExternalIntentTracker` `iapSheet`), persistent offline entitlement in
/// `SharedPreferences`, and live sync with `StudioQuotaPolicy` & `AdCoordinator`.
class ProEntitlementController extends StateNotifier<ProEntitlementState> {
  ProEntitlementController({
    required this.billingGateway,
    required this.externalIntentTracker,
    required this.onEntitlementChanged,
    bool initialProUnlocked = false,
  }) : super(ProEntitlementState(isProUnlocked: initialProUnlocked)) {
    _purchaseSubscription =
        billingGateway.purchaseUpdates.listen(_handlePurchaseUpdates);
    unawaited(_initialize());
  }

  static const String prefsKeyProUnlocked = 'scanbinder_pro_unlocked';
  static const String prefsKeyProProductId = 'scanbinder_pro_product_id';

  final BillingGateway billingGateway;
  final ExternalIntentTracker externalIntentTracker;
  final void Function(bool unlocked) onEntitlementChanged;

  StreamSubscription<List<BillingPurchaseUpdate>>? _purchaseSubscription;
  bool _awaitingRestoreResult = false;

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUnlocked = prefs.getBool(prefsKeyProUnlocked) ?? false;
      final savedProduct = prefs.getString(prefsKeyProProductId);
      if (savedUnlocked && mounted) {
        state = state.copyWith(
          isProUnlocked: true,
          activeProductId: savedProduct,
        );
        onEntitlementChanged(true);
      }
    } catch (_) {
      // Headless tests without prefs keep current in-memory state.
    }

    await refreshCatalog();
  }

  Future<void> refreshCatalog() async {
    final available = await billingGateway.isStoreAvailable();
    final loadedOffers = await billingGateway.queryOffers();
    if (!mounted) return;
    state = state.copyWith(
      storeAvailable: available,
      offers: loadedOffers.isNotEmpty
          ? loadedOffers
          : ProProductCatalog.fallbackOffers,
    );
  }

  void selectPlan(String productId) {
    if (!ProProductCatalog.isRecognizedProProduct(productId)) return;
    state = state.copyWith(
      selectedProductId: productId,
      feedback: BillingUiFeedback.none,
    );
  }

  void clearFeedback() {
    if (state.feedback != BillingUiFeedback.none) {
      state = state.copyWith(feedback: BillingUiFeedback.none);
    }
  }

  /// Initiates purchase for the currently selected plan, strictly wrapped inside
  /// `ExternalIntentTracker(ExternalIntentSource.iapSheet)` so returning from
  /// StoreKit / Play Billing never triggers an `AppOpen` resume ad.
  Future<bool> purchaseSelectedPlan() => purchaseOffer(state.selectedOffer);

  Future<bool> purchaseOffer(ProPlanOffer offer) async {
    if (state.isProcessing) return false;
    state = state.copyWith(
      selectedProductId: offer.productId,
      isProcessing: true,
      feedback: BillingUiFeedback.none,
    );

    try {
      final started = await externalIntentTracker.runExternalFlow<bool>(
        ExternalIntentSource.iapSheet,
        () => billingGateway.buyOffer(offer),
      );
      if (!started && mounted) {
        state = state.copyWith(
          isProcessing: false,
          feedback: BillingUiFeedback.purchaseError,
        );
      }
      return started;
    } catch (_) {
      if (mounted) {
        state = state.copyWith(
          isProcessing: false,
          feedback: BillingUiFeedback.purchaseError,
        );
      }
      return false;
    }
  }

  /// Restores prior purchases wrapped inside `ExternalIntentTracker(iapSheet)`.
  Future<void> restorePurchases() async {
    if (state.isProcessing) return;
    _awaitingRestoreResult = true;
    state = state.copyWith(
      isProcessing: true,
      feedback: BillingUiFeedback.none,
    );

    try {
      await externalIntentTracker.runExternalFlow<void>(
        ExternalIntentSource.iapSheet,
        () => billingGateway.restorePurchases(),
      );
      // Allow async stream microtask delivery before clearing spinner if empty.
      await Future<void>.delayed(Duration.zero);
      if (mounted && _awaitingRestoreResult) {
        _awaitingRestoreResult = false;
        state = state.copyWith(
          isProcessing: false,
          feedback: state.isProUnlocked
              ? BillingUiFeedback.restoredSuccess
              : BillingUiFeedback.restoreFoundNothing,
        );
      }
    } catch (_) {
      _awaitingRestoreResult = false;
      if (mounted) {
        state = state.copyWith(
          isProcessing: false,
          feedback: BillingUiFeedback.purchaseError,
        );
      }
    }
  }

  Future<void> _handlePurchaseUpdates(
    List<BillingPurchaseUpdate> updates,
  ) async {
    if (updates.isEmpty) {
      if (_awaitingRestoreResult && mounted) {
        _awaitingRestoreResult = false;
        state = state.copyWith(
          isProcessing: false,
          feedback: BillingUiFeedback.restoreFoundNothing,
        );
      }
      return;
    }

    var unlockedAny = false;
    var restoredAny = false;

    for (final update in updates) {
      switch (update.status) {
        case BillingPurchaseStatus.pending:
          if (mounted) {
            state = state.copyWith(isProcessing: true);
          }
        case BillingPurchaseStatus.purchased:
        case BillingPurchaseStatus.restored:
          if (ProProductCatalog.isRecognizedProProduct(update.productId)) {
            await _persistProUnlock(update.productId);
            unlockedAny = true;
            if (update.status == BillingPurchaseStatus.restored) {
              restoredAny = true;
            }
          }
          if (update.pendingCompletePurchase) {
            await billingGateway.completePurchase(update);
          }
        case BillingPurchaseStatus.canceled:
          if (mounted) {
            state = state.copyWith(
              isProcessing: false,
              feedback: BillingUiFeedback.none,
            );
          }
        case BillingPurchaseStatus.error:
          if (mounted) {
            state = state.copyWith(
              isProcessing: false,
              feedback: BillingUiFeedback.purchaseError,
            );
          }
      }
    }

    if (unlockedAny && mounted) {
      _awaitingRestoreResult = false;
      state = state.copyWith(
        isProUnlocked: true,
        isProcessing: false,
        feedback: restoredAny
            ? BillingUiFeedback.restoredSuccess
            : BillingUiFeedback.none,
      );
      onEntitlementChanged(true);
    } else if (_awaitingRestoreResult && mounted) {
      _awaitingRestoreResult = false;
      state = state.copyWith(
        isProcessing: false,
        feedback: BillingUiFeedback.restoreFoundNothing,
      );
    }
  }

  Future<void> _persistProUnlock(String productId) async {
    if (mounted) {
      state = state.copyWith(
        isProUnlocked: true,
        activeProductId: productId,
      );
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKeyProUnlocked, true);
      await prefs.setString(prefsKeyProProductId, productId);
    } catch (_) {
      // Best-effort persistence in headless tests.
    }
  }

  void syncExternalEntitlement(bool unlocked) {
    if (mounted && state.isProUnlocked != unlocked) {
      state = state.copyWith(isProUnlocked: unlocked);
    }
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }
}

final billingGatewayProvider = Provider<BillingGateway>((ref) {
  final gateway = StoreBillingGateway();
  ref.onDispose(gateway.dispose);
  return gateway;
});

final proEntitlementControllerProvider =
    StateNotifierProvider<ProEntitlementController, ProEntitlementState>((ref) {
  final gateway = ref.watch(billingGatewayProvider);
  final intentTracker = ref.watch(externalIntentTrackerProvider);
  final initialPro = ref.read(proEntitlementStateProvider);

  final controller = ProEntitlementController(
    billingGateway: gateway,
    externalIntentTracker: intentTracker,
    initialProUnlocked: initialPro,
    onEntitlementChanged: (unlocked) {
      ref.read(proEntitlementStateProvider.notifier).state = unlocked;
      if (unlocked) {
        ref.read(adCoordinatorProvider).onProUnlocked();
      }
    },
  );

  ref.listen<bool>(proEntitlementStateProvider, (prev, next) {
    controller.syncExternalEntitlement(next);
  });

  return controller;
});
