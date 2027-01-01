import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'screenshot_studio_common.dart';

/// Google Play Store Screenshot & 3-Screen Feature Graphic Studio Generator
/// - 8 Portrait Phone Slides (`1080 x 1920`, DPR 2.5, `432 x 768 pt` poster,
///   Capsule-Free Monumental Two-Tone Display Headline + locked `19.5:9`
///   `400 x 866 dp` Android app inside `1 : 2.12` enlarged `336 x 712.4 pt`
///   flagship punch-hole chassis bleeding cleanly off bottom).
/// - Localized Feature Graphic (`1024 x 500`, DPR 1.0, inner safe zone,
///   80% Crimson-Obsidian PDF Studio Brand DNA + 20% cultural skyline,
///   3-Screen Android Flagship Trio (`StudioThreePhoneTrioStage`) bleeding
///   cleanly off the bottom edge).
/// - Pure 24-bit opaque sRGB PNG (`RGB24`, `colorType = 2`, ZERO alpha).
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
    'Generate Google Play Store 1080x1920 Two-Tone Screenshots & 1024x500 3-Screen Feature Graphics',
    (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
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
        final outDir = 'screenshots/google_play/${localeSpec.googlePlayDir}';
        ui.Image? slide01HeroCapture;
        ui.Image? slide03CompressCapture;
        ui.Image? slide08VaultCapture;

        // 1. Capture all 8 Portrait Slides (1080 x 1920 @ 2.5x from 432 x 768 pt)
        tester.view.physicalSize = const Size(1200, 2200);
        tester.view.devicePixelRatio = 1.0;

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
              platform: TargetPlatform.android,
            );
          });

          const innerSize = Size(400, 866);
          // Bottom safe padding 114dp keeps bottom NavigationBar & CTAs 100%
          // visible above the ~72pt bottom-edge poster bleed!
          const innerSafePadding = EdgeInsets.only(top: 36, bottom: 114);

          final innerApp = buildMountedInnerAppScreen(
            harness: harness,
            showcaseAssets: showcaseAssets,
            localeSpec: localeSpec,
            slideIndex: slideIdx,
            platform: TargetPlatform.android,
            innerLogicalSize: innerSize,
            safePadding: innerSafePadding,
          );

          final chromeWrappedInner = RepaintBoundary(
            key: innerScreenKey,
            child: SizedBox(
              width: innerSize.width,
              height: innerSize.height,
              child: AndroidSystemChromeFrame(
                isDarkUi: slideTheme.isDarkInnerApp || slideIdx == 6,
                backgroundColor: slideTheme.isDarkInnerApp
                    ? const Color(0xFF0F1115)
                    : (slideIdx == 6
                          ? const Color(0xFF1A070B)
                          : const Color(0xFFF8F9FB)),
                child: innerApp,
              ),
            ),
          );

          // Poster Logical Size: 432 x 768 pt -> @ 2.5x DPR = 1080 x 1920 px
          final posterWidget = Directionality(
            textDirection:
                localeSpec.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: posterKey,
                child: SizedBox(
                  width: 432,
                  height: 768,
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
                        // Monumental Capsule-Free Two-Tone Display Headline ONLY
                        Positioned(
                          top: 26,
                          left: 20,
                          right: 20,
                          height: 88,
                          child: StudioTwoToneDisplayHeadline(
                            headline:
                                localeSpec.slideHeadlinesAndroid[slideIdx],
                            localeSpec: localeSpec,
                            primaryColor: slideTheme.primaryInk,
                            accentColor: slideTheme.accentInk,
                            fontSizePt: 34.8,
                            isDarkCanvas: slideTheme.isDarkCanvas,
                          ),
                        ),
                        // Enlarged Locked 1:2.12 Android Flagship Phone (336 x 712.4 pt)
                        // anchored at top: 128 pt, bleeding ~72 pt cleanly off bottom
                        Positioned(
                          top: 128,
                          left: (432 - 344) / 2,
                          width: 344,
                          height: 712.4,
                          child: AndroidFlagshipDeviceMockup(
                            outerWidth: 336.0,
                            outerHeight: 712.4,
                            bezel: 6.8,
                            outerRadius: 37.0,
                            innerRadius: 30.0,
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
            platform: TargetPlatform.android,
          );

          if (slideIdx == 0 || slideIdx == 2 || slideIdx == 7) {
            final innerBoundary =
                innerScreenKey.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            await tester.runAsync(() async {
              final captured = await innerBoundary.toImage(pixelRatio: 2.0);
              if (slideIdx == 0) {
                slide01HeroCapture = captured;
              } else if (slideIdx == 2) {
                slide03CompressCapture = captured;
              } else {
                slide08VaultCapture = captured;
              }
            });
          }

          if (!bannersOnly) {
            await captureBoundaryToOpaquePng(
              tester: tester,
              boundaryKey: posterKey,
              pixelRatio: 2.5,
              expectedWidth: 1080,
              expectedHeight: 1920,
              outputPath: '$outDir/${kAndroidSlideSlugs[slideIdx]}.png',
            );
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 80));
          await tester.runAsync(() async {
            await harness.dispose();
          });
        }

        if (onlySlides != null && !onlySlides.containsAll(const <int>{0, 2, 7})) {
          slide01HeroCapture?.dispose();
          slide03CompressCapture?.dispose();
          slide08VaultCapture?.dispose();
          continue;
        }

        // 2. Generate Localized Feature Graphic (1024 x 500 @ 1.0x DPR)
        //    with 3-Screen Android Flagship Trio (Compressor + Bento Hero + Dark Vault)
        final fgKey = GlobalKey();
        final isRtl = localeSpec.isRtl;

        final featureGraphicWidget = Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: fgKey,
              child: SizedBox(
                width: 1024,
                height: 500,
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
                      // 3-Screen Android Flagship Trio Stage (wider spread, 3D rim lighting, clean bottom bleed)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: isRtl ? null : 18,
                        left: isRtl ? 18 : null,
                        width: 528,
                        child: StudioThreePhoneTrioStage(
                          isIos: false,
                          stageWidth: 528,
                          stageHeight: 500,
                          centerPhoneWidth: 210,
                          centerPhoneTop:
                              62, // 62 + 445 = 507 > 500 (clean bottom bleed!)
                          wingPhoneWidth: 172,
                          wingPhoneTop:
                              142, // 142 + 365 = 507 > 500 (clean bottom bleed!)
                          wingTiltRadians: 0.112,
                          centerScreenImage: slide01HeroCapture,
                          leftWingScreenImage: slide03CompressCapture,
                          rightWingScreenImage: slide08VaultCapture,
                        ),
                      ),
                      // Safe-Zone Capsule-Free Copy Column with Gold-Coral Gradient Line 2
                      Positioned(
                        top: 42,
                        bottom: 42,
                        left: isRtl ? null : 60,
                        right: isRtl ? 60 : null,
                        width: 414,
                        child: StudioBannerCopyColumn(
                          localeSpec: localeSpec,
                          columnWidth: 410,
                          iconSize: 54,
                          iconRadius: 13,
                          brandFontSize: 19.5,
                          headlineFontPt: 42.0,
                          headlineBoxHeight: 122,
                          sublineFontSize: 14.8,
                          gapAfterBrand: 18,
                          gapAfterHeadline: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpWidget(featureGraphicWidget);
        await tester.runAsync(() async {
          await prewarmImageProviderInRealAsync(
            const AssetImage('assets/images/app_logo.png'),
          );
        });
        await tester.pump();
        expect(tester.takeException(), isNull);

        await captureBoundaryToOpaquePng(
          tester: tester,
          boundaryKey: fgKey,
          pixelRatio: 1.0,
          expectedWidth: 1024,
          expectedHeight: 500,
          outputPath: '$outDir/feature_graphic.png',
        );

        slide01HeroCapture?.dispose();
        slide03CompressCapture?.dispose();
        slide08VaultCapture?.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    },
    timeout: const Timeout(Duration(minutes: 30)),
  );
}
