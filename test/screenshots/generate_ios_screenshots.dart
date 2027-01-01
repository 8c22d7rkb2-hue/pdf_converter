import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'screenshot_studio_common.dart';
import 'screenshot_studio_locales.dart';

class _IosDeviceTargetSpec {
  const _IosDeviceTargetSpec({
    required this.folderName,
    required this.formFactor,
    required this.outputWidthPx,
    required this.outputHeightPx,
    required this.dpr,
    required this.posterWidthPt,
    required this.posterHeightPt,
    required this.innerWidthPt,
    required this.innerHeightPt,
    required this.safePadding,
    required this.chassisOuterWidthPt,
    required this.chassisOuterHeightPt,
    required this.chassisTopPt,
    required this.bezelPt,
    required this.outerRadiusPt,
    required this.innerRadiusPt,
    required this.headlineTopPt,
    required this.headlineSidePadPt,
    required this.headlineBoxHeightPt,
    required this.headlineFontPt,
  });

  final String folderName;
  final AppleFormFactor formFactor;
  final int outputWidthPx;
  final int outputHeightPx;
  final double dpr;
  final double posterWidthPt;
  final double posterHeightPt;
  final double innerWidthPt;
  final double innerHeightPt;
  final EdgeInsets safePadding;
  final double chassisOuterWidthPt;
  final double chassisOuterHeightPt;
  final double chassisTopPt;
  final double bezelPt;
  final double outerRadiusPt;
  final double innerRadiusPt;
  final double headlineTopPt;
  final double headlineSidePadPt;
  final double headlineBoxHeightPt;
  final double headlineFontPt;
}

const List<_IosDeviceTargetSpec> _kIosTargets = <_IosDeviceTargetSpec>[
  // 1. iPhone 6.3" Dynamic Island (1206 x 2622 @ 3.0x, 402 x 874 pt)
  _IosDeviceTargetSpec(
    folderName: 'iphone_6_3_dynamic_island',
    formFactor: AppleFormFactor.iphone63DynamicIsland,
    outputWidthPx: 1206,
    outputHeightPx: 2622,
    dpr: 3.0,
    posterWidthPt: 402,
    posterHeightPt: 874,
    innerWidthPt: 402,
    innerHeightPt: 874,
    safePadding: EdgeInsets.only(top: 60, bottom: 30),
    chassisOuterWidthPt: 338,
    chassisOuterHeightPt: 718, // 1 : 2.124 true iPhone 6.3" aspect ratio
    chassisTopPt: 140,
    bezelPt: 7.6,
    outerRadiusPt: 40.0,
    innerRadiusPt: 32.5,
    headlineTopPt: 32,
    headlineSidePadPt: 18,
    headlineBoxHeightPt: 92,
    headlineFontPt: 35.5,
  ),
  // 2. iPad 13" (2064 x 2752 @ 2.0x, 1032 x 1376 pt)
  _IosDeviceTargetSpec(
    folderName: 'ipad_13',
    formFactor: AppleFormFactor.ipad13,
    outputWidthPx: 2064,
    outputHeightPx: 2752,
    dpr: 2.0,
    posterWidthPt: 1032,
    posterHeightPt: 1376,
    innerWidthPt: 1032,
    innerHeightPt: 1260,
    safePadding: EdgeInsets.only(top: 28, bottom: 22),
    chassisOuterWidthPt: 856,
    chassisOuterHeightPt: 1050,
    chassisTopPt: 266,
    bezelPt: 15.0,
    outerRadiusPt: 36.0,
    innerRadiusPt: 22.0,
    headlineTopPt: 72,
    headlineSidePadPt: 56,
    headlineBoxHeightPt: 156,
    headlineFontPt: 58.0,
  ),
  // 3. Foldable iPhone — Inner Unfolded 7.6" (2007 x 2853 @ 3.0x, 669 x 951 pt)
  _IosDeviceTargetSpec(
    folderName: 'iphone_fold_inner',
    formFactor: AppleFormFactor.iphoneFoldInner76,
    outputWidthPx: 2007,
    outputHeightPx: 2853,
    dpr: 3.0,
    posterWidthPt: 669,
    posterHeightPt: 951,
    innerWidthPt: 669,
    innerHeightPt: 844,
    safePadding: EdgeInsets.only(top: 34, bottom: 24),
    chassisOuterWidthPt: 556,
    chassisOuterHeightPt: 704,
    chassisTopPt: 204,
    bezelPt: 11.5,
    outerRadiusPt: 34.0,
    innerRadiusPt: 23.5,
    headlineTopPt: 48,
    headlineSidePadPt: 34,
    headlineBoxHeightPt: 124,
    headlineFontPt: 42.5,
  ),
];

/// Apple App Store Two-Tone Screenshot & 3-Screen Header/Search Studio Generator
/// - All 3 required form factors (`iphone_6_3_dynamic_island`, `ipad_13`,
///   `iphone_fold_inner`) x 8 slides per locale, strictly `TargetPlatform.iOS`
///   and Apple Dynamic Island / iPad / Foldable hardware ONLY.
/// - Per-locale Apple App Store "Header and Search Results" 3-Screen Trio banners:
///   - `header_search/header_21x9.png` (`3840 x 1646`, RGB24)
///   - `header_search/search_results_3x2.png` (`1920 x 1280`, RGB24)
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late final ShowcaseDocumentAssets showcaseAssets;

  setUpAll(() async {
    await loadStudioTypographyAndIcons();
    showcaseAssets = await buildGlobalShowcaseAssets();
  });

  tearDownAll(() async {
    await showcaseAssets.dispose();
  });

  testWidgets(
    'Generate Apple App Store Two-Tone Screenshots (3 Form Factors) & 3-Screen Header/Search Banners',
    (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final locales = resolveRequestedLocales();
      final bannersOnly = isBannersOnlyRequested();
      final onlySlides = bannersOnly
          ? const <int>{0, 2, 7}
          : resolveRequestedSlides();

      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final localeSpec in locales) {
        final baseLocaleDir = 'screenshots/ios/${localeSpec.iosDir}';
        ui.Image? iphoneSlide01HeroCapture;
        ui.Image? iphoneSlide03CompressCapture;
        ui.Image? iphoneSlide08VaultCapture;

        // 1. Render all 3 Apple Form Factors x 8 Slides
        for (final target in _kIosTargets) {
          if (bannersOnly &&
              target.formFactor != AppleFormFactor.iphone63DynamicIsland) {
            continue;
          }
          tester.view.physicalSize = Size(
            target.posterWidthPt + 240,
            target.posterHeightPt + 240,
          );
          tester.view.devicePixelRatio = 1.0;

          final targetDir = '$baseLocaleDir/${target.folderName}';

          for (var slideIdx = 0; slideIdx < 8; slideIdx++) {
            if (onlySlides != null && !onlySlides.contains(slideIdx)) {
              continue;
            }
            final slideTheme = kSlideThemes[slideIdx];
            final posterKey = GlobalKey();
            final innerScreenKey = GlobalKey();

            late final PreparedSlideHarness harness;
            await tester.runAsync(() async {
              harness = await createPopulatedSlideContainer(
                localeSpec: localeSpec,
                slideIndex: slideIdx,
                showcaseAssets: showcaseAssets,
                platform: TargetPlatform.iOS,
              );
            });

            final innerSize = Size(target.innerWidthPt, target.innerHeightPt);
            final innerApp = buildMountedInnerAppScreen(
              harness: harness,
              showcaseAssets: showcaseAssets,
              localeSpec: localeSpec,
              slideIndex: slideIdx,
              platform: TargetPlatform.iOS,
              innerLogicalSize: innerSize,
              safePadding: target.safePadding,
            );

            final chromeWrappedInner = RepaintBoundary(
              key: innerScreenKey,
              child: SizedBox(
                width: innerSize.width,
                height: innerSize.height,
                child: IosSystemChromeFrame(
                  formFactor: target.formFactor,
                  isDarkUi: slideTheme.isDarkInnerApp,
                  backgroundColor: slideTheme.isDarkInnerApp
                      ? const Color(0xFF0F1115)
                      : const Color(0xFFF8F9FB),
                  child: innerApp,
                ),
              ),
            );

            final mockupBoxWidth = target.chassisOuterWidthPt + 10;

            final posterWidget = Directionality(
              textDirection:
                  localeSpec.isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: Center(
                child: RepaintBoundary(
                  key: posterKey,
                  child: SizedBox(
                    width: target.posterWidthPt,
                    height: target.posterHeightPt,
                    child: ClipRect(
                      child: Stack(
                        children: <Widget>[
                          Positioned.fill(
                            child: CustomPaint(
                              painter: PdfStudioPanoramicCanvasPainter(
                                slideIndex: slideIdx,
                                totalSlides: 8,
                                theme: slideTheme,
                                isRtl: localeSpec.isRtl,
                              ),
                            ),
                          ),
                          // Monumental Capsule-Free Two-Tone Display Headline
                          Positioned(
                            top: target.headlineTopPt,
                            left: target.headlineSidePadPt,
                            right: target.headlineSidePadPt,
                            height: target.headlineBoxHeightPt,
                            child: StudioTwoToneDisplayHeadline(
                              headline:
                                  localeSpec.slideHeadlinesIos[slideIdx],
                              localeSpec: localeSpec,
                              primaryColor: slideTheme.primaryInk,
                              accentColor: slideTheme.accentInk,
                              fontSizePt: target.headlineFontPt,
                              isDarkCanvas: slideTheme.isDarkCanvas,
                            ),
                          ),
                          // Sculpted Apple Titanium Hardware Frame
                          Positioned(
                            top: target.chassisTopPt,
                            left: (target.posterWidthPt - mockupBoxWidth) / 2,
                            width: mockupBoxWidth,
                            height: target.chassisOuterHeightPt,
                            child: AppleTitaniumDeviceMockup(
                              formFactor: target.formFactor,
                              outerWidth: target.chassisOuterWidthPt,
                              outerHeight: target.chassisOuterHeightPt,
                              bezel: target.bezelPt,
                              outerRadius: target.outerRadiusPt,
                              innerRadius: target.innerRadiusPt,
                              ambientGlowColor: slideTheme.accentInk,
                              screenChild: FittedBox(
                                fit: BoxFit.fill,
                                child: chromeWrappedInner,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );

            await tester.pumpWidget(posterWidget);
            await driveSlideToHeroStateAndPrecache(
              tester: tester,
              harness: harness,
              showcaseAssets: showcaseAssets,
              slideIndex: slideIdx,
              platform: TargetPlatform.iOS,
            );

            if (target.formFactor == AppleFormFactor.iphone63DynamicIsland &&
                (slideIdx == 0 || slideIdx == 2 || slideIdx == 7)) {
              final innerBoundary =
                  innerScreenKey.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              await tester.runAsync(() async {
                final captured = await innerBoundary.toImage(pixelRatio: 2.5);
                if (slideIdx == 0) {
                  iphoneSlide01HeroCapture = captured;
                } else if (slideIdx == 2) {
                  iphoneSlide03CompressCapture = captured;
                } else {
                  iphoneSlide08VaultCapture = captured;
                }
              });
            }

            if (!bannersOnly) {
              await captureBoundaryToOpaquePng(
                tester: tester,
                boundaryKey: posterKey,
                pixelRatio: target.dpr,
                expectedWidth: target.outputWidthPx,
                expectedHeight: target.outputHeightPx,
                outputPath: '$targetDir/${kIosSlideSlugs[slideIdx]}.png',
              );
            }

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(milliseconds: 80));
            await tester.runAsync(() async {
              await harness.dispose();
            });
          }
        }

        if (onlySlides != null && !onlySlides.containsAll(const <int>{0, 2, 7})) {
          iphoneSlide01HeroCapture?.dispose();
          iphoneSlide03CompressCapture?.dispose();
          iphoneSlide08VaultCapture?.dispose();
          continue;
        }

        // 2. Apple App Store "Header and Search Results" 3-Screen Trio Banners
        //    - header_21x9.png: 3840 x 1646 px (Logical 1920 x 823 @ 2.0x DPR)
        //    - search_results_3x2.png: 1920 x 1280 px (Logical 1920 x 1280 @ 1.0x DPR)
        await _renderAppleMarketingBanner(
          tester: tester,
          localeSpec: localeSpec,
          centerScreenCapture: iphoneSlide01HeroCapture,
          leftWingScreenCapture: iphoneSlide03CompressCapture,
          rightWingScreenCapture: iphoneSlide08VaultCapture,
          logicalWidth: 1920,
          logicalHeight: 823,
          dpr: 2.0,
          expectedWidthPx: 3840,
          expectedHeightPx: 1646,
          safePadX: 164,
          safePadY: 96,
          copyColumnWidth: 684,
          iconSize: 88,
          iconRadius: 21,
          brandFontSize: 33,
          headlineFontPt: 65.0,
          headlineBoxHeight: 186,
          sublineFontSize: 25.0,
          trioStageWidth: 924,
          trioEdgeInset: 106,
          centerPhoneWidth: 350,
          centerPhoneTop: 96, // 96 + 743 = 839 > 823 (clean bottom bleed!)
          wingPhoneWidth: 288,
          wingPhoneTop: 222, // 222 + 612 = 834 > 823 (clean bottom bleed!)
          outputPath: '$baseLocaleDir/header_search/header_21x9.png',
        );

        await _renderAppleMarketingBanner(
          tester: tester,
          localeSpec: localeSpec,
          centerScreenCapture: iphoneSlide01HeroCapture,
          leftWingScreenCapture: iphoneSlide03CompressCapture,
          rightWingScreenCapture: iphoneSlide08VaultCapture,
          logicalWidth: 1920,
          logicalHeight: 1280,
          dpr: 1.0,
          expectedWidthPx: 1920,
          expectedHeightPx: 1280,
          safePadX: 100,
          safePadY: 108,
          copyColumnWidth: 696,
          iconSize: 94,
          iconRadius: 22,
          brandFontSize: 35,
          headlineFontPt: 74.0,
          headlineBoxHeight: 214,
          sublineFontSize: 26.5,
          trioStageWidth: 1020,
          trioEdgeInset: 54,
          centerPhoneWidth: 452,
          centerPhoneTop: 334, // 334 + 960 = 1294 > 1280 (commanding height + clean bottom bleed!)
          wingPhoneWidth: 368,
          wingPhoneTop: 512, // 512 + 782 = 1294 > 1280 (clean bottom bleed!)
          outputPath: '$baseLocaleDir/header_search/search_results_3x2.png',
        );

        iphoneSlide01HeroCapture?.dispose();
        iphoneSlide03CompressCapture?.dispose();
        iphoneSlide08VaultCapture?.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 45)),
  );
}

Future<void> _renderAppleMarketingBanner({
  required WidgetTester tester,
  required StoreLocaleSpec localeSpec,
  required ui.Image? centerScreenCapture,
  required ui.Image? leftWingScreenCapture,
  required ui.Image? rightWingScreenCapture,
  required double logicalWidth,
  required double logicalHeight,
  required double dpr,
  required int expectedWidthPx,
  required int expectedHeightPx,
  required double safePadX,
  required double safePadY,
  required double copyColumnWidth,
  required double iconSize,
  required double iconRadius,
  required double brandFontSize,
  required double headlineFontPt,
  required double headlineBoxHeight,
  required double sublineFontSize,
  required double trioStageWidth,
  required double trioEdgeInset,
  required double centerPhoneWidth,
  required double centerPhoneTop,
  required double wingPhoneWidth,
  required double wingPhoneTop,
  required String outputPath,
}) async {
  tester.view.physicalSize = Size(logicalWidth + 160, logicalHeight + 160);
  tester.view.devicePixelRatio = 1.0;

  final bannerKey = GlobalKey();
  final isRtl = localeSpec.isRtl;

  final bannerWidget = Directionality(
    textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
    child: Center(
      child: RepaintBoundary(
        key: bannerKey,
        child: SizedBox(
          width: logicalWidth,
          height: logicalHeight,
          child: ClipRect(
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: CustomPaint(
                    painter: CulturalFeatureBackdropPainter(
                      skyline: localeSpec.skyline,
                      isRtl: isRtl,
                    ),
                  ),
                ),
                // 3-Screen Dynamic Island Trio Fan (wider spread, 3D rim lighting, clean bottom bleed)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: isRtl ? null : trioEdgeInset,
                  left: isRtl ? trioEdgeInset : null,
                  width: trioStageWidth,
                  child: StudioThreePhoneTrioStage(
                    isIos: true,
                    stageWidth: trioStageWidth,
                    stageHeight: logicalHeight,
                    centerPhoneWidth: centerPhoneWidth,
                    centerPhoneTop: centerPhoneTop,
                    wingPhoneWidth: wingPhoneWidth,
                    wingPhoneTop: wingPhoneTop,
                    wingTiltRadians: 0.112,
                    centerScreenImage: centerScreenCapture,
                    leftWingScreenImage: leftWingScreenCapture,
                    rightWingScreenImage: rightWingScreenCapture,
                  ),
                ),
                Positioned(
                  top: safePadY,
                  bottom: safePadY,
                  left: isRtl ? null : safePadX,
                  right: isRtl ? safePadX : null,
                  width: copyColumnWidth,
                  child: StudioBannerCopyColumn(
                    localeSpec: localeSpec,
                    columnWidth: copyColumnWidth,
                    iconSize: iconSize,
                    iconRadius: iconRadius,
                    brandFontSize: brandFontSize,
                    headlineFontPt: headlineFontPt,
                    headlineBoxHeight: headlineBoxHeight,
                    sublineFontSize: sublineFontSize,
                    gapAfterBrand: 28,
                    gapAfterHeadline: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  await tester.pumpWidget(bannerWidget);
  await tester.runAsync(() async {
    await prewarmImageProviderInRealAsync(
      const AssetImage('assets/images/app_logo.png'),
    );
  });
  await tester.pump();
  expect(tester.takeException(), isNull);

  await captureBoundaryToOpaquePng(
    tester: tester,
    boundaryKey: bannerKey,
    pixelRatio: dpr,
    expectedWidth: expectedWidthPx,
    expectedHeight: expectedHeightPx,
    outputPath: outputPath,
  );

  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
