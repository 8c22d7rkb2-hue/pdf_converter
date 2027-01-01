import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/widgets/four_corner_crop_editor.dart';
import 'package:pdf_converter/features/scan_to_pdf/services/scan_image_acquisition_service.dart';
import 'package:pdf_converter/features/shared/export_celebration/export_celebration_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/test_png_generator.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late List<String> mockPngPages;
  late MockNativePdfPlatform mockNative;
  int runCounter = 0;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('scanbinder_scan_widget_');
    mockPngPages = TestPngGenerator.writeTempPngPages(
      Directory(p.join(tempDir.path, 'gallery')),
      count: 3,
    );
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
        // Ignore transient Windows SQLite lock during teardown.
      }
    }
  });

  List<Override> buildStudioOverrides({List<String>? sharedCaptured}) {
    runCounter += 1;
    final tracker = ExternalIntentTracker();
    final acq = ScanImageAcquisitionService(
      nativePdf: mockNative,
      intentTracker: tracker,
      galleryDelegate: () async => mockPngPages,
    );

    return <Override>[
      nativePdfPlatformProvider.overrideWithValue(mockNative),
      externalIntentTrackerProvider.overrideWithValue(tracker),
      scanImageAcquisitionServiceProvider.overrideWithValue(acq),
      libraryDatabaseFactoryOverrideProvider.overrideWith(
        (ref) => createDatabaseFactoryFfi(noIsolate: true),
      ),
      libraryDatabasePathOverrideProvider
          .overrideWithValue(inMemoryDatabasePath),
      libraryManagedDirectoryOverrideProvider.overrideWithValue(
        Directory(p.join(tempDir.path, 'managed_$runCounter')),
      ),
      if (sharedCaptured != null)
        externalFileShareProvider.overrideWithValue(
          (paths, {subject}) async {
            sharedCaptured.addAll(paths);
          },
        ),
    ];
  }

  group('Phase 4 ScanToPdfStudioScreen & ExportCelebrationScreen End-to-End Widget Flow', () {
    testWidgets(
      'Opens Photo/HEIC to PDF across all 4 locales (en, ja, de, ar RTL) on 390x844 without layout overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        for (final locale in PdfConverterApp.coreLocales) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey<String>('scan_locale_${locale.languageCode}'),
              overrides: buildStudioOverrides(),
              child: PdfConverterApp(localeOverride: locale),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(const ValueKey<String>('bento_card_photoToPdf')),
          );
          await tester.pumpAndSettle();

          expect(find.byType(ScanToPdfStudioScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Full journey: import 3 PNG pages -> reorder page 3 to pos 1 -> rotate -> drag 4-corner crop & select Crisp B&W -> export -> Celebration screen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final sharedFiles = <String>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: buildStudioOverrides(sharedCaptured: sharedFiles),
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Open Photo / HEIC to PDF Studio from Bento Home Hub
        await tester.tap(
          find.byKey(const ValueKey<String>('bento_card_photoToPdf')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ScanToPdfStudioScreen), findsOneWidget);

        // 2. Import 3 mock PNG pages from Photo & HEIC Gallery
        await tester.tap(
          find.byKey(const ValueKey<String>('intake_photo_gallery')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Create PDF (3 Pages)'), findsOneWidget);

        // 3. Reorder page 3 (index 2) to position 1 (index 0)
        await tester.tap(
          find.byKey(const ValueKey<String>('page_move_earlier_2')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('page_move_earlier_1')),
        );
        await tester.pumpAndSettle();

        // 4. Rotate page 1 (index 0) by 90 degrees
        await tester.tap(
          find.byKey(const ValueKey<String>('page_rotate_0')),
        );
        await tester.pumpAndSettle();

        // 5. Open FourCornerCropEditorScreen on page 1, drag corner 0, choose Crisp B&W, and Apply
        await tester.tap(
          find.byKey(const ValueKey<String>('page_crop_0')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FourCornerCropEditorScreen), findsOneWidget);

        await tester.drag(
          find.byKey(const ValueKey<String>('crop_handle_0')),
          const Offset(24, 28),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('crop_filter_crispBw')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('crop_editor_apply_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ScanToPdfStudioScreen), findsOneWidget);
        // Cropped badge should now appear on page 1
        expect(find.text('Cropped'), findsOneWidget);

        // 6. Export PDF -> transitions to ExportCelebrationScreen
        await tester.tap(
          find.byKey(const ValueKey<String>('scan_export_pdf_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExportCelebrationScreen), findsOneWidget);
        expect(find.text('PDF Ready • Zero Watermarks'), findsOneWidget);
        expect(find.text('3 pages'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('celebration_share_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('celebration_open_viewer_button')),
          findsOneWidget,
        );

        // Verify native imagesToPdf received reordered page 3 first, crispBw filter, rotated, US Letter
        final nativeCall = mockNative.callLog
            .firstWhere((c) => c.operation == 'imagesToPdf');
        expect(nativeCall.arguments['paperSize'], 'usLetter');
        final sentPages = nativeCall.arguments['pages']! as List<Object?>;
        final firstPageMap = sentPages.first! as Map<String, Object>;
        expect(firstPageMap['sourcePath'], mockPngPages[2]);
        expect(firstPageMap['filter'], 'crispBw');
        expect(firstPageMap['rotationQuarterTurns'], 1);

        // Tap Share PDF CTA and verify share delegate invoked cleanly
        await tester.tap(
          find.byKey(const ValueKey<String>('celebration_share_button')),
        );
        await tester.pumpAndSettle();
        expect(sharedFiles.length, 1);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
