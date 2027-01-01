import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../domain/pro_product_catalog.dart';

/// Normalized cross-store purchase event status.
enum BillingPurchaseStatus {
  pending,
  purchased,
  restored,
  canceled,
  error,
}

/// Normalized purchase event emitted by [BillingGateway.purchaseUpdates].
@immutable
class BillingPurchaseUpdate {
  const BillingPurchaseUpdate({
    required this.productId,
    required this.status,
    required this.pendingCompletePurchase,
    this.errorMessage,
    this.rawPurchaseDetails,
  });

  final String productId;
  final BillingPurchaseStatus status;
  final bool pendingCompletePurchase;
  final String? errorMessage;
  final PurchaseDetails? rawPurchaseDetails;
}

/// Injectable store billing gateway decoupling StoreKit / Google Play Billing
/// from UI and allowing deterministic offline verification in tests.
abstract class BillingGateway {
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates;

  Future<bool> isStoreAvailable();

  /// Queries live store product prices, merging over [ProProductCatalog.fallbackOffers]
  /// gracefully when offline or unavailable.
  Future<List<ProPlanOffer>> queryOffers();

  /// Initiates purchase flow for [offer].
  Future<bool> buyOffer(ProPlanOffer offer);

  /// Triggers store restore purchases flow.
  Future<void> restorePurchases();

  /// Completes/acknowledges a purchase transaction with the underlying store.
  Future<void> completePurchase(BillingPurchaseUpdate update);

  void dispose();
}

/// Production billing gateway wrapping `InAppPurchase.instance`.
class StoreBillingGateway implements BillingGateway {
  StoreBillingGateway({InAppPurchase? iapInstance}) : _iapOverride = iapInstance;

  final InAppPurchase? _iapOverride;
  StreamController<List<BillingPurchaseUpdate>>? _controller;
  StreamSubscription<List<PurchaseDetails>>? _storeSub;

  bool get _isMobileStorePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  InAppPurchase? _resolveIap() {
    if (_iapOverride != null) return _iapOverride;
    if (!_isMobileStorePlatform) return null;
    try {
      return InAppPurchase.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates {
    if (_controller != null) return _controller!.stream;
    final ctrl = StreamController<List<BillingPurchaseUpdate>>.broadcast();
    _controller = ctrl;

    final iap = _resolveIap();
    if (iap != null) {
      try {
        _storeSub = iap.purchaseStream.listen(
          (detailsList) {
            if (ctrl.isClosed) return;
            final mapped = detailsList.map(_mapPurchaseDetails).toList();
            ctrl.add(mapped);
          },
          onError: (Object err) {
            if (kDebugMode) {
              debugPrint('[Billing] purchaseStream error: $err');
            }
          },
        );
      } catch (_) {
        // Safe fallback when plugin channel is absent in headless tests.
      }
    }
    return ctrl.stream;
  }

  BillingPurchaseUpdate _mapPurchaseDetails(PurchaseDetails d) {
    final mappedStatus = switch (d.status) {
      PurchaseStatus.pending => BillingPurchaseStatus.pending,
      PurchaseStatus.purchased => BillingPurchaseStatus.purchased,
      PurchaseStatus.restored => BillingPurchaseStatus.restored,
      PurchaseStatus.canceled => BillingPurchaseStatus.canceled,
      PurchaseStatus.error => BillingPurchaseStatus.error,
    };
    return BillingPurchaseUpdate(
      productId: d.productID,
      status: mappedStatus,
      pendingCompletePurchase: d.pendingCompletePurchase,
      errorMessage: d.error?.message,
      rawPurchaseDetails: d,
    );
  }

  @override
  Future<bool> isStoreAvailable() async {
    final iap = _resolveIap();
    if (iap == null) return false;
    try {
      return await iap.isAvailable();
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<ProPlanOffer>> queryOffers() async {
    final available = await isStoreAvailable();
    if (!available) {
      return ProProductCatalog.fallbackOffers;
    }

    final iap = _resolveIap();
    if (iap == null) return ProProductCatalog.fallbackOffers;

    try {
      final response = await iap.queryProductDetails(
        ProProductCatalog.allProductIds,
      );
      if (response.productDetails.isEmpty) {
        return ProProductCatalog.fallbackOffers;
      }

      final byId = <String, ProductDetails>{
        for (final item in response.productDetails) item.id: item,
      };
      return ProProductCatalog.fallbackOffers.map((fallback) {
        final live = byId[fallback.productId];
        return live != null ? fallback.withStoreDetails(live) : fallback;
      }).toList(growable: false);
    } catch (_) {
      return ProProductCatalog.fallbackOffers;
    }
  }

  @override
  Future<bool> buyOffer(ProPlanOffer offer) async {
    final iap = _resolveIap();
    final storeDetails = offer.storeProductDetails;
    if (iap == null || storeDetails == null) {
      return false;
    }
    final param = PurchaseParam(productDetails: storeDetails);
    // In Flutter's official `in_app_purchase` API, both auto-renewable
    // subscriptions and non-consumable lifetime unlocks use `buyNonConsumable`.
    return iap.buyNonConsumable(purchaseParam: param);
  }

  @override
  Future<void> restorePurchases() async {
    final iap = _resolveIap();
    if (iap == null) return;
    await iap.restorePurchases();
  }

  @override
  Future<void> completePurchase(BillingPurchaseUpdate update) async {
    final iap = _resolveIap();
    final raw = update.rawPurchaseDetails;
    if (iap == null || raw == null || !update.pendingCompletePurchase) return;
    await iap.completePurchase(raw);
  }

  @override
  void dispose() {
    _storeSub?.cancel();
    _storeSub = null;
    _controller?.close();
    _controller = null;
  }
}

/// Deterministic in-memory billing gateway for offline preview and automated tests.
class FakeBillingGateway implements BillingGateway {
  FakeBillingGateway({
    this.storeAvailable = true,
    this.nextBuyStatus = BillingPurchaseStatus.purchased,
    List<String>? restorableProductIds,
    List<ProPlanOffer>? customOffers,
  })  : ownedRestorableProductIds =
            List<String>.from(restorableProductIds ?? const <String>[]),
        _offers = customOffers ?? ProProductCatalog.fallbackOffers;

  bool storeAvailable;
  BillingPurchaseStatus nextBuyStatus;
  final List<String> ownedRestorableProductIds;
  final List<ProPlanOffer> _offers;

  int queryOffersCount = 0;
  int buyCallCount = 0;
  int restoreCallCount = 0;
  final List<String> purchasedProductIds = <String>[];
  final List<String> completedProductIds = <String>[];

  final StreamController<List<BillingPurchaseUpdate>> _controller =
      StreamController<List<BillingPurchaseUpdate>>.broadcast();

  @override
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates => _controller.stream;

  void emitManualUpdates(List<BillingPurchaseUpdate> updates) {
    if (!_controller.isClosed) {
      _controller.add(updates);
    }
  }

  @override
  Future<bool> isStoreAvailable() async => storeAvailable;

  @override
  Future<List<ProPlanOffer>> queryOffers() async {
    queryOffersCount += 1;
    return _offers;
  }

  @override
  Future<bool> buyOffer(ProPlanOffer offer) async {
    buyCallCount += 1;
    if (!storeAvailable) return false;
    purchasedProductIds.add(offer.productId);
    if (nextBuyStatus == BillingPurchaseStatus.purchased &&
        !ownedRestorableProductIds.contains(offer.productId)) {
      ownedRestorableProductIds.add(offer.productId);
    }

    if (!_controller.isClosed) {
      _controller.add(<BillingPurchaseUpdate>[
        BillingPurchaseUpdate(
          productId: offer.productId,
          status: nextBuyStatus,
          pendingCompletePurchase:
              nextBuyStatus == BillingPurchaseStatus.purchased,
          errorMessage: nextBuyStatus == BillingPurchaseStatus.error
              ? 'Simulated billing error'
              : null,
        ),
      ]);
    }
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    restoreCallCount += 1;
    if (!storeAvailable || _controller.isClosed) return;
    final updates = ownedRestorableProductIds
        .map(
          (id) => BillingPurchaseUpdate(
            productId: id,
            status: BillingPurchaseStatus.restored,
            pendingCompletePurchase: true,
          ),
        )
        .toList(growable: false);
    _controller.add(updates);
  }

  @override
  Future<void> completePurchase(BillingPurchaseUpdate update) async {
    if (update.pendingCompletePurchase) {
      completedProductIds.add(update.productId);
    }
  }

  @override
  void dispose() {
    _controller.close();
  }
}
