import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/compressor/application/pdf_compressor_controller.dart';
import 'package:pdf_converter/features/compressor/presentation/pdf_compressor_screen.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = Directory.systemTemp.createTempSync('scanbinder_compressor_test_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
  });

  tearDown(() async {
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } on FileSystemException {
        // Ignore transient Windows file lock during teardown.
      }
    }
  });

  group('StudioQuotaPolicy & PdfCompressorController Free vs Pro enforcement', () {
    test(
      'Free tier blocks < 2 MB Portal tier cleanly and enforces 2 daily Advanced Tool exports (zero watermarks)',
      () async {
        final fixedDay = DateTime(2026, 12, 31, 10, 0);
        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            quotaClockProvider.overrideWithValue(() => fixedDay),
            proEntitlementStateProvider.overrideWith((ref) => false),
        libraryDatabaseFactoryOverrideProvider.overrideWith(
          (ref) => createDatabaseFactoryFfi(noIsolate: true),
        ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_quota')),
            ),
          ],
        );
        addTearDown(container.dispose);

        final seeded = await mockNative.seedSamplePdf(
          fileName: 'portfolio.pdf',
          pageCount: 5,
          targetSizeBytes: 5000000,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final sourceDoc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Portfolio',
        );

        final ctrl = PdfCompressorController(
          nativePdf: mockNative,
          libraryRepository: repo,
          quotaPolicyReader: () => container.read(studioQuotaPolicyProvider),
          initialDocument: sourceDoc,
        );
        addTearDown(ctrl.dispose);

        expect(
          container.read(studioQuotaPolicyProvider).stampsWatermark,
          isFalse,
        );

        // Free user tapping < 2 MB Portal tier triggers Pro gate cleanly
        final allowedPortal =
            ctrl.selectTier(CompressionTier.balanced140DpiPortal);
        expect(allowedPortal, isFalse);
        expect(
          ctrl.currentState.quotaBlock,
          QuotaBlockReason.proPortalTierRequired,
        );

        // Free user runs 2 daily exports with Light / Max tiers -> both succeed
        expect(ctrl.selectTier(CompressionTier.light200Dpi), isTrue);
        final firstOut = await ctrl.compress();
        expect(firstOut, isNotNull);
        expect(firstOut!.sourceTool, DocumentSourceTool.compressed);
        expect(
          container
              .read(studioQuotaPolicyProvider)
              .remainingFreeAdvancedExportsToday,
          1,
        );

        expect(ctrl.selectTier(CompressionTier.max96Dpi), isTrue);
        final secondOut = await ctrl.compress();
        expect(secondOut, isNotNull);
        expect(
          container
              .read(studioQuotaPolicyProvider)
              .remainingFreeAdvancedExportsToday,
          0,
        );

        // 3rd daily export on Free tier is cleanly blocked by daily quota
        final thirdOut = await ctrl.compress();
        expect(thirdOut, isNull);
        expect(
          ctrl.currentState.quotaBlock,
          QuotaBlockReason.dailyAdvancedLimitReached,
        );
      },
    );
  });

  group('PdfCompressorScreen 4-locale Before -> After comparison bar widget test', () {
    testWidgets(
      'Renders 14.8 MB -> 1.4 MB (Saved 90.5%!) bar and < 2.0 MB Portal badge across en, ja, de, and ar (RTL) on 390x844 with zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // 15,518,925 bytes == 14.8 MB; 1,468,006 bytes == 1.4 MB (Saved 90.5%!)
        final largeSeed = await mockNative.seedSamplePdf(
          fileName: 'visa_packet.pdf',
          pageCount: 12,
          targetSizeBytes: 15518925,
        );

        var runIdx = 0;
        for (final locale in PdfConverterApp.coreLocales) {
          runIdx += 1;
          mockNative.nextCompressedSizeOverrideBytes = 1468006;

          final container = ProviderContainer(
            overrides: <Override>[
              nativePdfPlatformProvider.overrideWithValue(mockNative),
              proEntitlementStateProvider.overrideWith((ref) => true),
              libraryDatabaseFactoryOverrideProvider
                  .overrideWithValue(databaseFactoryFfiNoIsolate),
              libraryDatabasePathOverrideProvider
                  .overrideWithValue(inMemoryDatabasePath),
              libraryManagedDirectoryOverrideProvider.overrideWithValue(
                Directory(p.join(tempDir.path, 'managed_locale_$runIdx')),
              ),
            ],
          );
          addTearDown(container.dispose);

          final repo = container.read(documentLibraryRepositoryProvider);
          final importedDoc = await repo.importExternalPdfFile(
            sourcePath: largeSeed.path,
            preferredTitle: 'Visa Packet 2026',
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                key: ValueKey<String>('compressor_app_${locale.languageCode}'),
                locale: locale,
                supportedLocales: PdfConverterApp.coreLocales,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                theme: AppTheme.light(locale),
                home: PdfCompressorScreen(initialDocument: importedDoc),
              ),
            ),
          );
          await tester.pumpAndSettle();

          if (locale.languageCode == 'ar') {
            final ctx = tester.element(find.byType(PdfCompressorScreen));
            expect(Directionality.of(ctx), TextDirection.rtl);
          }

          await tester.tap(
            find.byKey(const ValueKey<String>('compressor_run_cta_button')),
          );
          // Finish the 650ms finite TweenAnimationBuilder cleanly
          await tester.pumpAndSettle();

          await tester.drag(find.byType(ListView), const Offset(0, -280));
          await tester.pumpAndSettle();

          expect(
            find.byKey(
              const ValueKey<String>('animated_compression_comparison_bar'),
            ),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('portal_under_2mb_badge')),
            findsOneWidget,
          );
          expect(find.textContaining('14.8 MB'), findsWidgets);
          expect(find.textContaining('1.4 MB'), findsWidgets);
          expect(find.textContaining('90.5'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
