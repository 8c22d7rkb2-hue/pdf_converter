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
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/merge_split/application/merge_pdfs_controller.dart';
import 'package:pdf_converter/features/merge_split/presentation/merge_split_studio_screen.dart';
import 'package:pdf_converter/features/pdf_to_images/presentation/pdf_to_images_screen.dart';
import 'package:pdf_converter/features/pdf_to_images/services/zip_export_service.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int runCounter = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = Directory.systemTemp.createTempSync('scanbinder_merge_img_test_');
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

  ProviderContainer createTestContainer({
    List<String>? capturedSharedFiles,
  }) {
    runCounter += 1;
    return ProviderContainer(
      overrides: <Override>[
        nativePdfPlatformProvider.overrideWithValue(mockNative),
        proEntitlementStateProvider.overrideWith((ref) => true),
        libraryDatabaseFactoryOverrideProvider.overrideWith(
          (ref) => createDatabaseFactoryFfi(noIsolate: true),
        ),
        libraryDatabasePathOverrideProvider
            .overrideWithValue(inMemoryDatabasePath),
        libraryManagedDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'managed_$runCounter')),
        ),
        zipExportDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'zip_$runCounter')),
        ),
        if (capturedSharedFiles != null)
          externalFileShareProvider.overrideWithValue(
            (List<String> files, {String? subject}) async {
              capturedSharedFiles.addAll(files);
            },
          ),
      ],
    );
  }

  Widget wrapStudioScreen(ProviderContainer container, Widget child) {
    const locale = Locale('en');
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        supportedLocales: PdfConverterApp.coreLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.light(locale),
        home: child,
      ),
    );
  }

  group('Merger, Splitter/Organizer & 300-DPI PDF-to-Images Verification', () {
    test(
      'Merger controller loads 2 PDFs, swaps order, calls mergePdfs with [pdf2, pdf1], and persists DocumentSourceTool.merged',
      () async {
        final container = createTestContainer();
        addTearDown(container.dispose);

        final seed1 = await mockNative.seedSamplePdf(
          fileName: 'part_one.pdf',
          pageCount: 2,
        );
        final seed2 = await mockNative.seedSamplePdf(
          fileName: 'part_two.pdf',
          pageCount: 3,
        );

        final repo = container.read(documentLibraryRepositoryProvider);
        final pdf1 = await repo.importExternalPdfFile(
          sourcePath: seed1.path,
          preferredTitle: 'Part One',
        );
        final pdf2 = await repo.importExternalPdfFile(
          sourcePath: seed2.path,
          preferredTitle: 'Part Two',
        );

        final mergeCtrl = MergePdfsController(
          nativePdf: mockNative,
          libraryRepository: repo,
          quotaPolicyReader: () => container.read(studioQuotaPolicyProvider),
          initialDocuments: <PdfDocumentRecord>[pdf1, pdf2],
        );
        addTearDown(mergeCtrl.dispose);

        // Swap order so pdf2 is first and pdf1 is second
        mergeCtrl.moveDown(0);
        expect(mergeCtrl.currentState.items[0].document.id, pdf2.id);
        expect(mergeCtrl.currentState.items[1].document.id, pdf1.id);

        final mergedRecord = await mergeCtrl.merge();
        expect(mergedRecord, isNotNull);
        expect(mergedRecord!.sourceTool, DocumentSourceTool.merged);
        expect(mergedRecord.pageCount, 5);

        final mergeCalls =
            mockNative.callLog.where((c) => c.operation == 'mergePdfs').toList();
        expect(mergeCalls.length, 1);
        expect(
          mergeCalls.single.arguments['inputPaths'],
          <String>[pdf2.filePath, pdf1.filePath],
        );
      },
    );

    testWidgets(
      'Splitter/Organizer rotates page 1 by 90°, deletes page 5, extracts range "1-3", and sends 3 PageManipulationSpecs',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createTestContainer();
        addTearDown(container.dispose);

        final seed5 = await mockNative.seedSamplePdf(
          fileName: 'five_pages.pdf',
          pageCount: 5,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final doc5 = await repo.importExternalPdfFile(
          sourcePath: seed5.path,
          preferredTitle: 'Five Pages Deck',
        );

        await tester.pumpWidget(
          wrapStudioScreen(
            container,
            MergeSplitStudioScreen(
              initialDocument: doc5,
              initialTabMode: MergeSplitTabMode.splitOrganize,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rotate page 1 (slot index 0) by 90°
        await tester.tap(
          find.byKey(const ValueKey<String>('organize_rotate_0')),
        );
        await tester.pumpAndSettle();

        // Scroll down and delete page 5 (slot index 4)
        final deleteSlot4 =
            find.byKey(const ValueKey<String>('organize_delete_4'));
        await tester.ensureVisible(deleteSlot4);
        await tester.pumpAndSettle();
        await tester.tap(deleteSlot4);
        await tester.pumpAndSettle();

        // Scroll back up, enter range "1-3", and tap "Keep Only Range"
        final rangeInput =
            find.byKey(const ValueKey<String>('organize_range_input'));
        await tester.ensureVisible(rangeInput);
        await tester.pumpAndSettle();
        await tester.enterText(rangeInput, '1-3');
        await tester.tap(
          find.byKey(const ValueKey<String>('range_extract_chip')),
        );
        await tester.pumpAndSettle();

        // Export organized PDF
        await tester.tap(
          find.byKey(const ValueKey<String>('organize_export_cta_button')),
        );
        await tester.pumpAndSettle();

        final orgCalls = mockNative.callLog
            .where((c) => c.operation == 'organizePdf')
            .toList();
        expect(orgCalls.length, 1);

        final parsedReq = OrganizePdfRequest.fromMap(orgCalls.single.arguments);
        expect(parsedReq.keptPages.length, 3);
        expect(parsedReq.keptPages[0].sourcePageIndex, 0);
        expect(parsedReq.keptPages[0].normalizedRotationDegrees, 90);
        expect(parsedReq.keptPages[1].sourcePageIndex, 1);
        expect(parsedReq.keptPages[1].normalizedRotationDegrees, 0);
        expect(parsedReq.keptPages[2].sourcePageIndex, 2);
      },
    );

    testWidgets(
      'PDF-to-Images exports 300 DPI PNGs, saves to Photos via saveImagesToGallery, creates .ZIP, and verifies Swift/Kotlin sources',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final sharedPaths = <String>[];
        final container = createTestContainer(capturedSharedFiles: sharedPaths);
        addTearDown(container.dispose);

        final seed3 = await mockNative.seedSamplePdf(
          fileName: 'brochure.pdf',
          pageCount: 3,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final doc3 = await repo.importExternalPdfFile(
          sourcePath: seed3.path,
          preferredTitle: 'Studio Brochure',
        );

        await tester.pumpWidget(
          wrapStudioScreen(
            container,
            PdfToImagesScreen(initialDocument: doc3),
          ),
        );
        await tester.pumpAndSettle();

        // Select PNG + 300 DPI
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_format_png')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_dpi_300')),
        );
        await tester.pumpAndSettle();

        // Run conversion
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_convert_cta_button')),
        );
        await tester.pumpAndSettle();

        // Tap Save to Photos
        final savePhotosBtn =
            find.byKey(const ValueKey<String>('pdf_images_save_photos_button'));
        await tester.ensureVisible(savePhotosBtn);
        await tester.pumpAndSettle();
        await tester.tap(savePhotosBtn);
        await tester.pumpAndSettle();

        expect(mockNative.savedGalleryImagePaths.length, 3);
        expect(
          find.byKey(const ValueKey<String>('pdf_images_saved_photos_banner')),
          findsOneWidget,
        );

        // Trigger .ZIP creation & share
        final zipBtn =
            find.byKey(const ValueKey<String>('pdf_images_export_zip_button'));
        await tester.ensureVisible(zipBtn);
        await tester.pumpAndSettle();
        await tester.tap(zipBtn);
        await tester.pumpAndSettle();

        expect(sharedPaths.length, 1);
        expect(sharedPaths.single.endsWith('.zip'), isTrue);
        expect(File(sharedPaths.single).existsSync(), isTrue);

        // Verify saveImagesToGallery exists in both Swift and Kotlin native plugins
        final swiftSrc = File(
          p.join(Directory.current.path, 'ios', 'Runner', 'NativePdfPlugin.swift'),
        ).readAsStringSync();
        final kotlinSrc = File(
          p.join(
            Directory.current.path,
            'android',
            'app',
            'src',
            'main',
            'kotlin',
            'com',
            'scanbinder',
            'pdfconverter',
            'NativePdfPlugin.kt',
          ),
        ).readAsStringSync();

        expect(swiftSrc, contains('saveImagesToGallery'));
        expect(kotlinSrc, contains('saveImagesToGallery'));
      },
    );
  });
}
