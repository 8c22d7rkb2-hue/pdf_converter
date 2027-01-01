import 'dart:convert';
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
import 'package:pdf_converter/core/settings/app_preferences_controller.dart';
import 'package:pdf_converter/core/widgets/bento_tool_icon.dart';
import 'package:pdf_converter/features/compressor/presentation/pdf_compressor_screen.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/merge_split/presentation/merge_split_studio_screen.dart';
import 'package:pdf_converter/features/password_lock/presentation/pdf_password_studio_screen.dart';
import 'package:pdf_converter/features/pdf_to_images/presentation/pdf_to_images_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/application/scan_to_pdf_controller.dart';
import 'package:pdf_converter/features/scan_to_pdf/domain/quad_geometry.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/widgets/four_corner_crop_editor.dart';
import 'package:pdf_converter/features/shared/export_celebration/export_celebration_screen.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/sign_hanko_studio_screen.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/widgets/hanko_generator_sheet.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/widgets/vector_signature_pad.dart';
import 'package:pdf_converter/features/studio/navigation/tool_route_dispatcher.dart';
import 'package:pdf_converter/features/viewer/presentation/pdf_viewer_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Valid 1x1 transparent PNG for deterministic scan page thumbnails.
final List<int> _tinyPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
);

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int runCounter = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('pdf_logic_a11y_audit_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
  });

  tearDown(() async {
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      try {
        await tempDir.delete(recursive: true);
      } on FileSystemException {
        // Windows SQLite handle release guard.
      }
    }
  });

  ProviderContainer createTestContainer({
    bool isPro = true,
    bool onboardingDone = true,
  }) {
    runCounter += 1;
    return ProviderContainer(
      overrides: <Override>[
        nativePdfPlatformProvider.overrideWithValue(mockNative),
        proEntitlementStateProvider.overrideWith((ref) => isPro),
        initialOnboardingCompletedProvider.overrideWithValue(onboardingDone),
        libraryDatabaseFactoryOverrideProvider.overrideWith(
          (ref) => createDatabaseFactoryFfi(noIsolate: true),
        ),
        libraryDatabasePathOverrideProvider
            .overrideWithValue(inMemoryDatabasePath),
        libraryManagedDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'managed_$runCounter')),
        ),
      ],
    );
  }

  group('Core Business Logic Edge-Case Verification', () {
    testWidgets(
      '1. Hydrates saved Default Paper Size override from SharedPreferences on cold restart',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          kPrefsPaperSizeOverrideKey: PdfPaperSize.a4.wireKey,
        });

        final container = createTestContainer();
        addTearDown(container.dispose);

        // Before pump: provider starts null, English locale normally defaults to US Letter.
        expect(container.read(userPaperSizeOverrideProvider), isNull);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();

        expect(
          container.read(userPaperSizeOverrideProvider),
          PdfPaperSize.a4,
        );
      },
    );

    testWidgets(
      '2. Free user cannot trap their own PDF inside Pro-gated Private Vault from Library or Batch bar',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createTestContainer(isPro: false);
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final seed = await mockNative.seedSamplePdf(fileName: 'tax_2026.pdf');
        final doc = await repo.importExternalPdfFile(
          sourcePath: seed.path,
          preferredTitle: 'Important Tax Return',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey<String>('nav_tab_library')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();

        // Long-press into Batch mode and tap Batch Move to Vault as a Free user
        await tester.longPress(
          find.byKey(ValueKey<String>('library_doc_${doc.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('library_batch_vault_button')),
        );
        await tester.pumpAndSettle();

        // Pro prompt sheet MUST appear and document MUST remain non-vaulted!
        expect(
          find.byKey(const ValueKey<String>('pro_upgrade_prompt_sheet')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('pro_upgrade_dismiss_button')),
        );
        await tester.pumpAndSettle();

        final refreshed = await repo.getDocumentById(doc.id);
        expect(refreshed?.isVaulted, isFalse);
      },
    );

    testWidgets(
      '3. ToolRouteDispatcher prompts inline password unlock before opening Compressor on encrypted seed PDF',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createTestContainer(isPro: true);
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final rawSeed = await mockNative.seedSamplePdf(
          fileName: 'plain_seed.pdf',
          pageCount: 3,
        );
        final lockedInfo = await mockNative.lockPdfWithPassword(
          PasswordProtectRequest(
            inputPath: rawSeed.path,
            userPassword: 'Secret#123',
            outputFileName: 'locked_seed.pdf',
          ),
        );
        final lockedDoc = await repo.registerGeneratedPdf(
          filePath: lockedInfo.path,
          title: 'Locked Contract',
          sourceTool: DocumentSourceTool.passwordLocked,
          pageCount: 3,
          fileSizeBytes: lockedInfo.fileSizeBytes,
          isEncrypted: true,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        final hostCtx =
            tester.element(find.byType(FoundationStudioPreviewScreen));
        // Launch Compressor seeded with an encrypted PDF
        ToolRouteDispatcher.openTool(
          hostCtx,
          BentoToolKind.compressPdf,
          seedDocument: lockedDoc,
        );
        await tester.pumpAndSettle();

        // Inline password dialog appears BEFORE PdfCompressorScreen
        expect(
          find.byKey(const ValueKey<String>('picker_unlock_password_input')),
          findsOneWidget,
        );
        expect(find.byType(PdfCompressorScreen), findsNothing);

        await tester.enterText(
          find.byKey(const ValueKey<String>('picker_unlock_password_input')),
          'Secret#123',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('picker_unlock_confirm_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        // Unlocked working copy now opens cleanly inside PdfCompressorScreen!
        expect(find.byType(PdfCompressorScreen), findsOneWidget);
      },
    );

    testWidgets(
      '4. PdfToImagesScreen exposes Page Range & page chips when Export All Pages is unchecked',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createTestContainer(isPro: true);
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final seeded = await mockNative.seedSamplePdf(
          fileName: 'four_pages.pdf',
          pageCount: 4,
        );
        final doc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Brochure 4P',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        final hostCtx =
            tester.element(find.byType(FoundationStudioPreviewScreen));
        Navigator.of(hostCtx).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => PdfToImagesScreen(initialDocument: doc),
          ),
        );
        await tester.pumpAndSettle();

        // Uncheck "Export All Pages"
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_all_pages_toggle')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('pdf_images_range_input')),
          findsOneWidget,
        );

        // Enter range "1, 3" and apply
        await tester.enterText(
          find.byKey(const ValueKey<String>('pdf_images_range_input')),
          '1, 3',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_apply_range_chip')),
        );
        await tester.pumpAndSettle();

        // Convert -> only 2 images exported (pages 1 and 3)
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf_images_convert_cta_button')),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('2 '), findsWidgets);
      },
    );
  });

  group('Small-Screen (320x640) + Large Accessibility Text (1.45x) Stress Audit', () {
    testWidgets(
      'All 14 locales render all 4 workspace tabs + batch selection bar on 320x640 @ 1.45x text scale with ZERO overflow',
      (WidgetTester tester) async {
        // Ultra-small 320x640 phone + 145% OS Accessibility Font Size!
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.45;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        final container = createTestContainer(isPro: true);
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final seeded = await mockNative.seedSamplePdf(
          fileName: 'long_compound.pdf',
          pageCount: 12,
        );
        final longDoc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle:
              'Bewerbungsunterlagen_Komprimierung_Unterschriften_2026_Final',
        );

        for (final locale in PdfConverterApp.coreLocales) {
          container.read(workspaceTabIndexProvider.notifier).state = 0;

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: PdfConverterApp(
                key: ValueKey<String>('a11y_shell_${locale.languageCode}'),
                localeOverride: locale,
              ),
            ),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Studio Tab top overflow in ${locale.languageCode} @ 320px 1.45x',
          );

          // Scroll Studio Hub down to recent docs & legal footer
          await tester.drag(find.byType(ListView), const Offset(0, -700));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Studio Tab bottom overflow in ${locale.languageCode} @ 320px 1.45x',
          );

          // Tab 1: Library + Batch Multi-Select Bar
          await tester.tap(
            find.byKey(const ValueKey<String>('nav_tab_library')),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Library Tab overflow in ${locale.languageCode} @ 320px 1.45x',
          );

          await tester.longPress(
            find.byKey(ValueKey<String>('library_doc_${longDoc.id}')),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Library Batch Bar overflow in ${locale.languageCode} @ 320px 1.45x',
          );
          // Exit batch selection mode
          await tester.tap(
            find.byKey(
              const ValueKey<String>('library_toggle_select_mode_button'),
            ),
          );
          await tester.pumpAndSettle();

          // Tab 2: Private Vault Gate
          await tester.tap(
            find.byKey(const ValueKey<String>('nav_tab_vault')),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Vault Tab overflow in ${locale.languageCode} @ 320px 1.45x',
          );

          // Tab 3: Settings
          await tester.tap(
            find.byKey(const ValueKey<String>('nav_tab_settings')),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Settings Tab overflow in ${locale.languageCode} @ 320px 1.45x',
          );
        }
      },
    );

    testWidgets(
      'All 6 Tool Studios, Crop Editor, Hanko/Signature Sheets, Onboarding, Viewer & Celebration pass on 320x640 @ 1.45x across long-word & RTL locales (de, pl, nl, fr, ar)',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.45;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        final imgFile = File(p.join(tempDir.path, 'sample_page.png'))
          ..writeAsBytesSync(_tinyPngBytes);

        final stressLocales = <Locale>[
          const Locale('de'), // German compound words
          const Locale('pl'), // Polish long inflections
          const Locale('nl'), // Dutch compound words
          const Locale('fr'), // French verbose phrases
          const Locale('ar'), // Arabic full RTL
        ];

        final failures = <String>[];
        void drainExceptions(String tag) {
          Object? err;
          while ((err = tester.takeException()) != null) {
            failures.add('[$tag] $err');
          }
        }

        for (final locale in stressLocales) {
          final code = locale.languageCode;
          final container = createTestContainer(
            isPro: false,
            onboardingDone: false,
          );

          final repo = container.read(documentLibraryRepositoryProvider);
          final seeded = await mockNative.seedSamplePdf(
            fileName: 'stress_$code.pdf',
            pageCount: 4,
          );
          final doc = await repo.importExternalPdfFile(
            sourcePath: seeded.path,
            preferredTitle: 'Vertragsdokument_Zusammenfassung_$code',
          );

          // 1. Onboarding Slides 1..3 on 320x640 @ 1.45x
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: PdfConverterApp(
                key: ValueKey<String>('studio_a11y_$code'),
                localeOverride: locale,
              ),
            ),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:Onboarding-Slide1');

          await tester.tap(
            find.byKey(const ValueKey<String>('onboarding_next_button')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:Onboarding-Slide2');

          await tester.tap(
            find.byKey(const ValueKey<String>('onboarding_next_button')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:Onboarding-Slide3');

          await tester.tap(
            find.byKey(const ValueKey<String>('onboarding_start_button')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:Onboarding-Finish');

          Future<void> pushAndVerify(Widget screen, String label) async {
            final nav = tester.state<NavigatorState>(find.byType(Navigator));
            nav.push<void>(
              MaterialPageRoute<void>(builder: (_) => screen),
            );
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 15)),
            );
            await tester.pumpAndSettle();
            drainExceptions('$code:$label');
          }

          Future<void> popScreen() async {
            final nav = tester.state<NavigatorState>(find.byType(Navigator));
            nav.pop();
            await tester.pumpAndSettle();
            drainExceptions('$code:pop');
          }

          // 2. PdfViewerScreen (with Open-With quick banner + filmstrip + dock)
          await pushAndVerify(
            PdfViewerScreen(
              documentId: doc.id,
              initialDocument: doc,
              openedFromExternalIntent: true,
            ),
            'PdfViewerScreen',
          );
          await popScreen();

          // 3. ScanToPdfStudioScreen (populated 2-col grid + quota banner)
          await pushAndVerify(
            ScanToPdfStudioScreen(
              initialImagePaths: <String>[
                imgFile.path,
                imgFile.path,
                imgFile.path,
                imgFile.path,
                imgFile.path,
                imgFile.path,
              ],
              onUpgradeRequested: () {},
            ),
            'ScanToPdfStudioScreen',
          );
          await popScreen();

          // 4. FourCornerCropEditorScreen
          await pushAndVerify(
            FourCornerCropEditorScreen(
              sourcePath: imgFile.path,
              initialQuad: const NormalizedQuad.full(),
              initialRotationQuarterTurns: 0,
              initialFilter: ScanFilterMode.magicContrast,
            ),
            'FourCornerCropEditorScreen',
          );
          await popScreen();

          // 5. PdfCompressorScreen + ExportCelebrationScreen (with Before->After bar)
          await pushAndVerify(
            PdfCompressorScreen(initialDocument: doc),
            'PdfCompressorScreen',
          );
          await popScreen();

          await pushAndVerify(
            ExportCelebrationScreen(
              exportedDocument: doc,
              operationBadgeLabel: 'PDF',
              paperSizeLabel: 'A4',
              beforeSizeBytes: doc.fileSizeBytes * 4 + 2048000,
            ),
            'ExportCelebrationScreen',
          );
          await popScreen();

          // 6. MergeSplitStudioScreen (both Merge & Split/Organize tabs)
          await pushAndVerify(
            MergeSplitStudioScreen(
              initialDocument: doc,
              initialTabMode: MergeSplitTabMode.mergePdfs,
            ),
            'MergeSplitStudioScreen(Merge)',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('tab_switch_organize')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:MergeSplitStudioScreen(Organize)');
          await popScreen();

          // 7. PdfToImagesScreen (with page subset controls active)
          await pushAndVerify(
            PdfToImagesScreen(initialDocument: doc),
            'PdfToImagesScreen',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('pdf_images_all_pages_toggle')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:PdfToImagesScreen(Range)');
          await popScreen();

          // 8. SignAndHankoStudioScreen + VectorSignaturePadSheet + HankoGeneratorSheet
          await pushAndVerify(
            SignAndHankoStudioScreen(initialDocument: doc),
            'SignAndHankoStudioScreen',
          );
          await tester.tap(
            find.byKey(
              const ValueKey<String>('sign_studio_add_signature_button'),
            ),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:VectorSignaturePadSheet');
          Navigator.of(
            tester.element(find.byType(VectorSignaturePadSheet)),
          ).pop();
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(const ValueKey<String>('sign_studio_add_hanko_button')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:HankoGeneratorSheet');
          Navigator.of(tester.element(find.byType(HankoGeneratorSheet))).pop();
          await tester.pumpAndSettle();
          await popScreen();

          // 9. PdfPasswordStudioScreen (Lock & Unlock modes)
          await pushAndVerify(
            PdfPasswordStudioScreen(initialDocument: doc),
            'PdfPasswordStudioScreen(Lock)',
          );
          await tester.tap(
            find.byKey(const ValueKey<String>('password_tab_unlock')),
          );
          await tester.pumpAndSettle();
          drainExceptions('$code:PdfPasswordStudioScreen(Unlock)');
          await popScreen();

          container.dispose();
        }

        expect(failures, isEmpty, reason: failures.join('\n---\n'));
      },
    );
  });
}
