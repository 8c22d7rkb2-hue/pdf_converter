import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/scan_to_pdf/application/scan_to_pdf_controller.dart';
import 'package:pdf_converter/features/scan_to_pdf/domain/quad_geometry.dart';
import 'package:pdf_converter/features/scan_to_pdf/services/scan_image_acquisition_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/test_png_generator.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late List<String> samplePngs;
  late MockNativePdfPlatform mockNative;
  late ExternalIntentTracker tracker;
  late LibraryDatabase libraryDb;
  late DocumentLibraryRepository repository;
  late bool isProUnlocked;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('scanbinder_scan_ctrl_');
    samplePngs = TestPngGenerator.writeTempPngPages(
      Directory(p.join(tempDir.path, 'imgs')),
      count: 9,
    );
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
    tracker = ExternalIntentTracker();
    libraryDb = LibraryDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(tempDir.path, 'scan_ctrl.db'),
    );
    repository = DocumentLibraryRepository(
      libraryDatabase: libraryDb,
      nativePdf: mockNative,
      managedDirectoryOverride: Directory(p.join(tempDir.path, 'managed')),
    );
    isProUnlocked = false;
  });

  tearDown(() async {
    await repository.dispose();
    await libraryDb.close();
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  ScanToPdfController createController({
    Locale locale = const Locale('en'),
    ScanLaunchMode mode = ScanLaunchMode.photoGallery,
    ScanImageAcquisitionService? customAcquisition,
  }) {
    final acq = customAcquisition ??
        ScanImageAcquisitionService(
          nativePdf: mockNative,
          intentTracker: tracker,
          galleryDelegate: () async => samplePngs.take(3).toList(),
          cameraFallbackDelegate: () async => samplePngs.first,
          fileBrowserDelegate: () async => <String>[samplePngs[1]],
        );

    return ScanToPdfController(
      nativePdf: mockNative,
      acquisitionService: acq,
      libraryRepository: repository,
      quotaPolicyReader: () =>
          StudioQuotaPolicy(isProUnlocked: isProUnlocked),
      initialLocale: locale,
      launchMode: mode,
    );
  }

  group('ScanToPdfController locale paper defaults, reorder, fallback & quota', () {
    test('Initializes US Letter for English and A4 for Japanese, German, and Arabic', () {
      final enCtrl = createController(locale: const Locale('en'));
      final jaCtrl = createController(locale: const Locale('ja'));
      final deCtrl = createController(locale: const Locale('de'));
      final arCtrl = createController(locale: const Locale('ar'));

      expect(enCtrl.state.paperSize, PdfPaperSize.usLetter);
      expect(jaCtrl.state.paperSize, PdfPaperSize.a4);
      expect(deCtrl.state.paperSize, PdfPaperSize.a4);
      expect(arCtrl.state.paperSize, PdfPaperSize.a4);

      enCtrl.dispose();
      jaCtrl.dispose();
      deCtrl.dispose();
      arCtrl.dispose();
    });

    test('Adds, reorders, rotates (0->1->2->3->0), updates 4-corner quad, and batch-filters pages', () async {
      final ctrl = createController(locale: const Locale('ja'));
      addTearDown(ctrl.dispose);

      await ctrl.addPagesFromGallery();
      expect(ctrl.state.pageCount, 3);
      final originalPaths =
          ctrl.state.pages.map((p) => p.sourcePath).toList();

      // Reorder page index 2 -> index 0
      ctrl.reorderPages(2, 0);
      expect(
        ctrl.state.pages.map((p) => p.sourcePath).toList(),
        equals(<String>[originalPaths[2], originalPaths[0], originalPaths[1]]),
      );

      // Rotate first page 4 times cycling 1 -> 2 -> 3 -> 0
      final firstId = ctrl.state.pages.first.id;
      ctrl.rotatePage(firstId);
      expect(ctrl.state.pages.first.normalizedQuarterTurns, 1);
      ctrl.rotatePage(firstId);
      expect(ctrl.state.pages.first.normalizedQuarterTurns, 2);
      ctrl.rotatePage(firstId);
      expect(ctrl.state.pages.first.normalizedQuarterTurns, 3);
      ctrl.rotatePage(firstId);
      expect(ctrl.state.pages.first.normalizedQuarterTurns, 0);

      // Update quad & filter on first page, then batch-apply grayscale
      final customQuad = const NormalizedQuad.full()
          .moveCorner(0, const Offset(0.06, 0.08));
      ctrl.updatePageCropAndFilter(
        firstId,
        quad: customQuad,
        filter: ScanFilterMode.crispBw,
      );
      expect(ctrl.state.pages.first.cropQuad.isFullFrame, isFalse);
      expect(ctrl.state.pages.first.filter, ScanFilterMode.crispBw);
      expect(ctrl.state.pages[1].filter, ScanFilterMode.original);

      ctrl.applyFilterToAllPages(ScanFilterMode.grayscale);
      expect(
        ctrl.state.pages.every((p) => p.filter == ScanFilterMode.grayscale),
        isTrue,
      );
    });

    test('Camera scanner fallback triggers single-camera capture + manual crop review on SCANNER_UNAVAILABLE, and ignores CANCELLED quietly', () async {
      // 1. SCANNER_UNAVAILABLE -> falls back to camera image picker + flags manual crop
      mockNative.simulateScannerUnavailable = true;
      var fallbackInvoked = false;
      final fallbackAcq = ScanImageAcquisitionService(
        nativePdf: mockNative,
        intentTracker: tracker,
        cameraFallbackDelegate: () async {
          fallbackInvoked = true;
          return samplePngs.first;
        },
      );

      final ctrl = createController(
        mode: ScanLaunchMode.cameraScan,
        customAcquisition: fallbackAcq,
      );
      addTearDown(ctrl.dispose);

      await ctrl.addPagesFromCameraScanner();
      expect(fallbackInvoked, isTrue);
      expect(ctrl.state.pageCount, 1);
      expect(
        ctrl.state.pendingManualCropPageId,
        equals(ctrl.state.pages.single.id),
      );
      expect(ctrl.state.errorMessage, isNull);
      expect(tracker.lastSource, ExternalIntentSource.cameraScanner);

      // 2. CANCELLED -> returns empty batch quietly with zero error
      mockNative
        ..simulateScannerUnavailable = false
        ..simulateScanCancelled = true;
      await ctrl.addPagesFromCameraScanner();
      expect(ctrl.state.pageCount, 1);
      expect(ctrl.state.errorMessage, isNull);
    });

    test('Enforces Free 5-page cap without watermarks and allows 8+ pages when Pro is unlocked', () {
      final freeCtrl = createController();
      addTearDown(freeCtrl.dispose);

      freeCtrl.addDirectImagePaths(samplePngs.take(8).toList());
      expect(freeCtrl.state.pageCount, 5);
      expect(freeCtrl.state.hitFreePageCap, isTrue);
      expect(const StudioQuotaPolicy().stampsWatermark, isFalse);

      // Unlock Pro -> 8 pages accepted cleanly with hitFreePageCap == false
      isProUnlocked = true;
      final proCtrl = createController();
      addTearDown(proCtrl.dispose);

      proCtrl.addDirectImagePaths(samplePngs.take(8).toList());
      expect(proCtrl.state.pageCount, 8);
      expect(proCtrl.state.hitFreePageCap, isFalse);
    });

    test('exportToPdf invokes NativePdfPlatform.imagesToPdf with exact specs and registers PDF in SQLite', () async {
      final ctrl = createController(locale: const Locale('de'));
      addTearDown(ctrl.dispose);

      ctrl.addDirectImagePaths(samplePngs.take(3).toList());
      ctrl.reorderPages(2, 0);
      ctrl.setPaperSize(PdfPaperSize.a4);
      ctrl.setMarginPreset(PageMarginPreset.standard);
      ctrl.setOutputFileName('German_Tax_Bundle');

      final exported = await ctrl.exportToPdf();
      expect(exported, isNotNull);
      expect(exported!.title, 'German_Tax_Bundle');
      expect(exported.pageCount, 3);
      expect(exported.sourceTool, DocumentSourceTool.photoToPdf);
      expect(File(exported.filePath).existsSync(), isTrue);

      final nativeCall = mockNative.callLog
          .firstWhere((c) => c.operation == 'imagesToPdf');
      expect(nativeCall.arguments['paperSize'], 'a4');
      expect(nativeCall.arguments['marginPreset'], 'standard');
      final sentPages = nativeCall.arguments['pages']! as List<Object?>;
      expect(sentPages.length, 3);
      final firstSent = sentPages.first! as Map<String, Object>;
      expect(firstSent['sourcePath'], samplePngs[2]);

      final inSqlite = await repository.listLibraryDocuments();
      expect(inSqlite.single.id, exported.id);
    });
  });
}
