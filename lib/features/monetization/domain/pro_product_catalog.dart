import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Supported Pro purchase cadences defined in `SPEC_LOCK.md` Section 7.
enum ProPlanKind {
  monthly,
  yearly,
  lifetime,
}

/// Brand-neutral Pro product catalog (`com.scanbinder.pdfconverter`).
abstract final class ProProductCatalog {
  static const String monthlyId = 'scanbinder_pro_monthly';
  static const String yearlyId = 'scanbinder_pro_yearly';
  static const String lifetimeId = 'scanbinder_pro_lifetime';

  static const Set<String> allProductIds = <String>{
    monthlyId,
    yearlyId,
    lifetimeId,
  };

  static const List<ProPlanOffer> fallbackOffers = <ProPlanOffer>[
    ProPlanOffer(
      productId: yearlyId,
      kind: ProPlanKind.yearly,
      displayPrice: r'$14.99',
      isSubscription: true,
      isBestValue: true,
    ),
    ProPlanOffer(
      productId: lifetimeId,
      kind: ProPlanKind.lifetime,
      displayPrice: r'$29.99',
      isSubscription: false,
      isBestValue: false,
    ),
    ProPlanOffer(
      productId: monthlyId,
      kind: ProPlanKind.monthly,
      displayPrice: r'$2.99',
      isSubscription: true,
      isBestValue: false,
    ),
  ];

  static bool isRecognizedProProduct(String productId) =>
      allProductIds.contains(productId.trim());

  static ProPlanOffer fallbackFor(String productId) {
    for (final offer in fallbackOffers) {
      if (offer.productId == productId) return offer;
    }
    return fallbackOffers.first;
  }
}

/// Immutable pricing & store metadata for a selectable Pro plan card.
@immutable
class ProPlanOffer {
  const ProPlanOffer({
    required this.productId,
    required this.kind,
    required this.displayPrice,
    required this.isSubscription,
    required this.isBestValue,
    this.storeProductDetails,
  });

  final String productId;
  final ProPlanKind kind;
  final String displayPrice;
  final bool isSubscription;
  final bool isBestValue;
  final ProductDetails? storeProductDetails;

  ProPlanOffer withStoreDetails(ProductDetails details) {
    return ProPlanOffer(
      productId: productId,
      kind: kind,
      displayPrice: details.price.trim().isNotEmpty
          ? details.price.trim()
          : displayPrice,
      isSubscription: isSubscription,
      isBestValue: isBestValue,
      storeProductDetails: details,
    );
  }
}
