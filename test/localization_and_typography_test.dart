import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/localization/locale_paper_defaults.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';

void main() {
  const allSupportedCodes = <String>[
    'en',
    'ja',
    'de',
    'ar',
    'es',
    'fr',
    'pt',
    'ko',
    'it',
    'zh',
    'tr',
    'nl',
    'id',
    'pl',
  ];

  group('14-Locale Architecture & Smart Regional Paper Defaults', () {
    test(
      'AppLocalizations.supportedLocales contains all 14 core locales',
      () {
        final codes = AppLocalizations.supportedLocales
            .map((locale) => locale.languageCode)
            .toSet();
        expect(AppLocalizations.supportedLocales.length, 14);
        expect(codes, equals(allSupportedCodes.toSet()));
      },
    );

    test(
      'defaultPaperSizeForLocale maps en -> US Letter and all international locales -> A4',
      () {
        expect(
          defaultPaperSizeForLocale(const Locale('en')),
          PdfPaperSize.usLetter,
        );
        expect(
          defaultPaperSizeForLocale(const Locale('en', 'US')),
          PdfPaperSize.usLetter,
        );
        for (final intlCode in allSupportedCodes.where((c) => c != 'en')) {
          expect(
            defaultPaperSizeForLocale(Locale(intlCode)),
            PdfPaperSize.a4,
            reason: 'Locale "$intlCode" should default to ISO A4',
          );
        }

        expect(PdfPaperSize.a4.widthPt, closeTo(595.28, 0.001));
        expect(PdfPaperSize.a4.heightPt, closeTo(841.89, 0.001));
        expect(PdfPaperSize.usLetter.widthPt, 612.0);
        expect(PdfPaperSize.usLetter.heightPt, 792.0);
        expect(PdfPaperSize.fitImage.hasFixedDimensions, isFalse);
      },
    );

    test(
      'AppTypography configures Japanese, Korean & Traditional Chinese CJK fallbacks and tabular figures',
      () {
        const base = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
        final tabular = AppTypography.tabularStyle(base);
        expect(
          tabular.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );

        final koFallbacks = AppTypography.fallbacksFor(const Locale('ko'));
        expect(koFallbacks, contains('Apple SD Gothic Neo'));
        expect(koFallbacks, contains('Noto Sans KR'));

        final zhFallbacks = AppTypography.fallbacksFor(const Locale('zh'));
        expect(zhFallbacks, contains('PingFang TC'));
        expect(zhFallbacks, contains('Noto Sans TC'));

        for (final cjkCode in <String>['ja', 'ko', 'zh']) {
          final cjkTheme = AppTheme.light(Locale(cjkCode)).textTheme;
          expect(cjkTheme.bodyMedium?.fontStyle, FontStyle.normal);
          expect(cjkTheme.headlineMedium?.fontStyle, FontStyle.normal);
        }
      },
    );
  });

  group('14-Locale ARB Key Parity, ICU Pluralization & Native Terminology Audit', () {
    test(
      'All 14 ARB catalogs share 100% identical translation keys with zero empty strings',
      () {
        final l10nDir = p.join(Directory.current.path, 'lib', 'l10n');
        final keySets = <String, Set<String>>{};

        for (final code in allSupportedCodes) {
          final raw = File(p.join(l10nDir, 'app_$code.arb')).readAsStringSync();
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          final messageKeys =
              decoded.keys.where((k) => !k.startsWith('@')).toSet();
          keySets[code] = messageKeys;

          for (final key in messageKeys) {
            final value = (decoded[key] as String?)?.trim() ?? '';
            expect(
              value,
              isNotEmpty,
              reason: 'ARB key "$key" in app_$code.arb must not be empty',
            );
          }
        }

        final baseEn = keySets['en']!;
        for (final code in allSupportedCodes.where((c) => c != 'en')) {
          expect(
            keySets[code],
            equals(baseEn),
            reason: 'app_$code.arb keys must match app_en.arb 1-to-1',
          );
        }
      },
    );

    test(
      'ICU pluralization and audited domain terminology render naturally across all 14 locales',
      () async {
        final en = await AppLocalizations.delegate.load(const Locale('en'));
        final ja = await AppLocalizations.delegate.load(const Locale('ja'));
        final de = await AppLocalizations.delegate.load(const Locale('de'));
        final ar = await AppLocalizations.delegate.load(const Locale('ar'));
        final es = await AppLocalizations.delegate.load(const Locale('es'));
        final fr = await AppLocalizations.delegate.load(const Locale('fr'));
        final pt = await AppLocalizations.delegate.load(const Locale('pt'));
        final ko = await AppLocalizations.delegate.load(const Locale('ko'));
        final it = await AppLocalizations.delegate.load(const Locale('it'));
        final zh = await AppLocalizations.delegate.load(const Locale('zh'));
        final tr = await AppLocalizations.delegate.load(const Locale('tr'));
        final nl = await AppLocalizations.delegate.load(const Locale('nl'));
        final id = await AppLocalizations.delegate.load(const Locale('id'));
        final pl = await AppLocalizations.delegate.load(const Locale('pl'));

        // Batch 0 (en, ja, de, ar)
        expect(en.pageCountLabel(1), '1 page');
        expect(en.pageCountLabel(3), '3 pages');
        expect(ja.proTitle.contains('解除'), isFalse);
        expect(de.navSettings, 'Einstellungen');
        expect(ar.pageCountLabel(2), 'صفحتان');
        expect(ar.pageCountLabel(5), '5 صفحات');

        // Batch 1 (es, fr, pt, ko, it)
        expect(es.vaultLockedCountBadge(3), '3 PDF protegidos en la Bóveda');
        expect(fr.pageCountLabel(0), '0 page');
        expect(fr.compressionBalancedTitle, contains('Mo'));
        expect(pt.applyAndSavePdfCta(3), 'Aplicar e salvar PDF (3 itens)');
        expect(ko.navLibrary, '보관함');
        expect(it.vaultLockedCountBadge(1), '1 PDF protetto in Cassaforte');

        // Batch 2 (zh, tr, nl, id, pl)
        // 10. Traditional Chinese (Taiwan / HK)
        expect(zh.navVault, '保險箱');
        expect(zh.proTitle.contains('解除'), isFalse);
        expect(zh.hankoStyleMaruin, '圓章（私章）');

        // 11. Turkish (% prefix & non-pluralized noun after cardinal number)
        expect(tr.offlinePrivacyBadge, startsWith('%100'));
        expect(tr.compressionSavedPercent('75'), '%75 tasarruf');
        expect(tr.pageCountLabel(5), '5 sayfa');

        // 12. Dutch (apostrophe plurals & Z/W black-and-white)
        expect(nl.pageCountLabel(1), '1 pagina');
        expect(nl.pageCountLabel(4), '4 pagina’s');
        expect(nl.filterCrispBw, 'Scherp Z/W');

        // 13. Indonesian (concise Pustaka/Brankas/Setelan & non-reduplicated plurals)
        expect(id.navLibrary, 'Pustaka');
        expect(id.navVault, 'Brankas');
        expect(id.navSettings, 'Setelan');
        expect(id.pageCountLabel(6), '6 halaman');

        // 14. Polish (4-form Slavic ICU plurals: 1 strona, 2 strony, 5 stron, 22 strony)
        expect(pl.pageCountLabel(1), '1 strona');
        expect(pl.pageCountLabel(2), '2 strony');
        expect(pl.pageCountLabel(5), '5 stron');
        expect(pl.pageCountLabel(22), '22 strony');
        expect(pl.applyAndSavePdfCta(1), 'Zastosuj i zapisz PDF (1 element)');
        expect(pl.applyAndSavePdfCta(3), 'Zastosuj i zapisz PDF (3 elementy)');
        expect(pl.applyAndSavePdfCta(6), 'Zastosuj i zapisz PDF (6 elementów)');
      },
    );

    test(
      'Native iOS InfoPlist.strings and Xcode project.pbxproj cover all 14 core locales',
      () {
        final root = Directory.current.path;
        final pbxproj = File(
          p.join(root, 'ios', 'Runner.xcodeproj', 'project.pbxproj'),
        ).readAsStringSync();
        expect(pbxproj, contains('InfoPlist.strings in Resources'));

        for (final code in allSupportedCodes) {
          final iosStrings = File(
            p.join(root, 'ios', 'Runner', '$code.lproj', 'InfoPlist.strings'),
          );
          expect(
            iosStrings.existsSync(),
            isTrue,
            reason: 'Missing ios/Runner/$code.lproj/InfoPlist.strings',
          );
          final content = iosStrings.readAsStringSync();
          expect(content, contains('CFBundleDisplayName'));
          expect(content, contains('NSCameraUsageDescription'));
          expect(content, contains('NSFaceIDUsageDescription'));
          expect(content, contains('NSPhotoLibraryUsageDescription'));
          expect(content, contains('NSPhotoLibraryAddUsageDescription'));
          expect(pbxproj, contains('$code.lproj/InfoPlist.strings'));
        }
      },
    );
  });

  group('Arabic RTL & 14-Locale Compact Viewport Stress Verification', () {
    testWidgets(
      'Pumping PdfConverterApp in Arabic sets TextDirection.rtl and enforces letterSpacing == 0.0 & non-italic across all TextStyles',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: PdfConverterApp(localeOverride: Locale('ar')),
          ),
        );
        await tester.pumpAndSettle();

        final screenContext = tester.element(
          find.byType(FoundationStudioPreviewScreen),
        );

        expect(Directionality.of(screenContext), TextDirection.rtl);
        expect(find.text('تحويل وضغط PDF'), findsOneWidget);

        final textTheme = Theme.of(screenContext).textTheme;
        for (final style in <TextStyle?>[
          textTheme.headlineMedium,
          textTheme.titleMedium,
          textTheme.bodyMedium,
          textTheme.labelMedium,
        ]) {
          expect(style, isNotNull);
          expect(style!.letterSpacing, equals(0.0));
          expect(style.fontStyle, isNot(equals(FontStyle.italic)));
          expect(style.fontFamily, contains(AppTypography.arabicFontFamily));
        }

        final darkArabicTheme = AppTheme.dark(const Locale('ar')).textTheme;
        expect(darkArabicTheme.bodyMedium?.letterSpacing, 0.0);
        expect(darkArabicTheme.labelLarge?.letterSpacing, 0.0);
        expect(darkArabicTheme.titleMedium?.fontStyle, FontStyle.normal);
      },
    );

    testWidgets(
      'All 14 locales render all 4 workspace tabs cleanly on compact 360x800 phone viewport without layout overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final expectedTitles = <Locale, String>{
          const Locale('en'): 'PDF Converter & Signer',
          const Locale('ja'): 'PDF変換・圧縮・電子印鑑',
          const Locale('de'): 'Foto zu PDF & Komprimieren',
          const Locale('ar'): 'تحويل وضغط PDF',
          const Locale('es'): 'Convertidor PDF y Firma',
          const Locale('fr'): 'Convertisseur PDF & Signature',
          const Locale('pt'): 'Conversor PDF e Assinatura',
          const Locale('ko'): 'PDF 변환 · 압축 · 전자서명',
          const Locale('it'): 'Convertitore PDF e Firma',
          const Locale('zh'): 'PDF轉換・壓縮・電子印章',
          const Locale('tr'): 'PDF Dönüştürücü ve İmza',
          const Locale('nl'): 'PDF-converter & Handtekening',
          const Locale('id'): 'Konverter PDF & Tanda Tangan',
          const Locale('pl'): 'Konwerter PDF i Podpis',
        };

        for (final entry in expectedTitles.entries) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey<String>('scope_${entry.key.languageCode}'),
              child: PdfConverterApp(localeOverride: entry.key),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(entry.value), findsOneWidget);
          expect(tester.takeException(), isNull);

          for (final tabKey in <String>[
            'nav_tab_library',
            'nav_tab_vault',
            'nav_tab_settings',
            'nav_tab_studio',
          ]) {
            await tester.tap(find.byKey(ValueKey<String>(tabKey)));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason:
                  'Zero layout overflow expected on $tabKey for locale ${entry.key.languageCode}',
            );
          }
        }
      },
    );
  });
}
