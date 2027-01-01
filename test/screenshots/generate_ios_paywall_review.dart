import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf_converter/core/config/app_legal_config.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/monetization/application/pro_entitlement_controller.dart';
import 'package:pdf_converter/features/monetization/data/billing_gateway.dart';
import 'package:pdf_converter/features/monetization/presentation/pro_paywall_screen.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screenshot_studio_common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await loadStudioTypographyAndIcons();
  });

  testWidgets(
    'Capture unframed 1206x2622 RGB24 iOS ProPaywallScreen review screenshot',
    (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const logicalWidth = 402.0;
      const logicalHeight = 874.0;
      const dpr = 3.0;

      tester.view.physicalSize = const Size(logicalWidth + 120, logicalHeight + 120);
      tester.view.devicePixelRatio = 1.0;

      final boundaryKey = GlobalKey();
      final container = ProviderContainer(
        overrides: <Override>[
          targetPlatformOverrideProvider.overrideWithValue(TargetPlatform.iOS),
          billingGatewayProvider.overrideWithValue(FakeBillingGateway()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Center(
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox(
                width: logicalWidth,
                height: logicalHeight,
                child: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(logicalWidth, logicalHeight),
                    devicePixelRatio: dpr,
                    padding: EdgeInsets.only(top: 54, bottom: 28),
                  ),
                  child: IosSystemChromeFrame(
                    formFactor: AppleFormFactor.iphone63DynamicIsland,
                    isDarkUi: false,
                    backgroundColor: const Color(0xFFF8F9FB),
                    child: MaterialApp(
                      debugShowCheckedModeBanner: false,
                      locale: const Locale('en'),
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                        AppLocalizations.delegate,
                        ...GlobalMaterialLocalizations.delegates,
                      ],
                      theme: AppTheme.light(const Locale('en')),
                      home: const ProPaywallScreen(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey<String>('pro_paywall_scroll_view')),
        const Offset(0, -110),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      const reviewOutPath = 'screenshots/ios/review/iap_pro_paywall_review.png';
      const storeAssetOutPath = 'store_assets/ios/review_paywall.png';

      await captureBoundaryToOpaquePng(
        tester: tester,
        boundaryKey: boundaryKey,
        pixelRatio: dpr,
        expectedWidth: 1206,
        expectedHeight: 2622,
        outputPath: reviewOutPath,
      );

      final destFile = File(storeAssetOutPath);
      destFile.parent.createSync(recursive: true);
      File(reviewOutPath).copySync(destFile.path);
    },
  );
}
