import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf_converter/core/ads/ad_coordinator.dart';
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/legal/legal_document_screen.dart';
import 'package:pdf_converter/features/monetization/application/pro_entitlement_controller.dart';
import 'package:pdf_converter/features/monetization/data/billing_gateway.dart';
import 'package:pdf_converter/features/monetization/domain/pro_product_catalog.dart';
import 'package:pdf_converter/features/monetization/presentation/pro_paywall_screen.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProProductCatalog, FakeBillingGateway & ProPaywallScreen Flow', () {
    test('FakeBillingGateway exposes all 3 brand-neutral SPEC_LOCK product IDs', () async {
      final gateway = FakeBillingGateway();
      addTearDown(gateway.dispose);

      final offers = await gateway.queryOffers();
      final ids = offers.map((o) => o.productId).toSet();
      expect(
        ids,
        equals(<String>{
          'scanbinder_pro_monthly',
          'scanbinder_pro_yearly',
          'scanbinder_pro_lifetime',
        }),
      );
    });

    testWidgets(
      'Renders Apple 3.1.2 paywall, purchases Lifetime (買い切り), unlocks all Pro gates & disables ads',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final fakeBilling = FakeBillingGateway();
        final mockAds = MockAdMobGateway();
        final intentTracker = ExternalIntentTracker();

        final container = ProviderContainer(
          overrides: <Override>[
            billingGatewayProvider.overrideWithValue(fakeBilling),
            adMobGatewayProvider.overrideWithValue(mockAds),
            externalIntentTrackerProvider.overrideWithValue(intentTracker),
          ],
        );
        addTearDown(() {
          container.dispose();
          fakeBilling.dispose();
        });

        await container.read(adCoordinatorProvider).initialize();
        expect(container.read(adCoordinatorProvider).hasCachedAppOpenAd, isTrue);
        expect(container.read(studioQuotaPolicyProvider).isProUnlocked, isFalse);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: AppTheme.light(const Locale('en')),
              home: const ProPaywallScreen(
                triggerReason: QuotaBlockReason.proPortalTierRequired,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify all 3 plan cards, Restore Purchases, Apple 3.1.2 disclosure & Legal links
        expect(
          find.byKey(const ValueKey<String>('paywall_plan_scanbinder_pro_yearly')),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('paywall_plan_scanbinder_pro_lifetime'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            const ValueKey<String>('paywall_plan_scanbinder_pro_monthly'),
          ),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('paywall_privacy_policy_link')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('paywall_restore_purchases_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('paywall_apple_312_disclosure')),
          findsOneWidget,
        );

        // Open Privacy Policy link and pop back
        await tester.tap(
          find.byKey(const ValueKey<String>('paywall_privacy_policy_link')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LegalDocumentScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(LegalDocumentScreen))).pop();
        await tester.pumpAndSettle();

        // Scroll back to Lifetime plan card, select it, and tap Purchase CTA
        final lifetimeCard = find.byKey(
          const ValueKey<String>('paywall_plan_scanbinder_pro_lifetime'),
        );
        await tester.ensureVisible(lifetimeCard);
        await tester.pumpAndSettle();
        await tester.tap(lifetimeCard);
        await tester.pumpAndSettle();

        final buyButton = find.byKey(
          const ValueKey<String>('paywall_purchase_cta_button'),
        );
        await tester.ensureVisible(buyButton);
        await tester.pumpAndSettle();
        await tester.tap(buyButton);
        await tester.pumpAndSettle();

        // Verify ExternalIntentTracker recorded iapSheet and suppresses resume ads
        expect(intentTracker.lastSource, ExternalIntentSource.iapSheet);
        expect(intentTracker.shouldSuppressResumeAd(), isTrue);

        // Verify completePurchase was called and all Pro quotas + Ad shutoff took effect
        expect(
          fakeBilling.completedProductIds,
          contains(ProProductCatalog.lifetimeId),
        );
        final quota = container.read(studioQuotaPolicyProvider);
        expect(quota.isProUnlocked, isTrue);
        expect(quota.maxPagesPerScanDoc, 500);
        expect(quota.canUseUnder2MbPortalCompression, isTrue);
        expect(quota.canUseHankoSuite, isTrue);
        expect(quota.canUseAesPasswordLock, isTrue);
        expect(quota.canUsePrivateVault, isTrue);

        final ads = container.read(adCoordinatorProvider);
        expect(ads.hasCachedAppOpenAd, isFalse);
        expect(ads.hasCachedInterstitialAd, isFalse);
        expect(await ads.maybeShowPostExportInterstitial(), isFalse);
      },
    );

    testWidgets(
      'Restore Purchases on a fresh session restores Pro entitlement cleanly',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final fakeBilling = FakeBillingGateway(
          restorableProductIds: <String>[ProProductCatalog.yearlyId],
        );
        final intentTracker = ExternalIntentTracker();

        final container = ProviderContainer(
          overrides: <Override>[
            billingGatewayProvider.overrideWithValue(fakeBilling),
            externalIntentTrackerProvider.overrideWithValue(intentTracker),
          ],
        );
        addTearDown(() {
          container.dispose();
          fakeBilling.dispose();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('ja'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: AppTheme.light(const Locale('ja')),
              home: const ProPaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(container.read(studioQuotaPolicyProvider).isProUnlocked, isFalse);

        final restoreBtn = find.byKey(
          const ValueKey<String>('paywall_restore_purchases_button'),
        );
        await tester.scrollUntilVisible(
          restoreBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(restoreBtn);
        await tester.pumpAndSettle();

        expect(fakeBilling.restoreCallCount, 1);
        expect(intentTracker.lastSource, ExternalIntentSource.iapSheet);
        expect(container.read(studioQuotaPolicyProvider).isProUnlocked, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(ProEntitlementController.prefsKeyProUnlocked),
          isTrue,
        );
      },
    );
  });
}
