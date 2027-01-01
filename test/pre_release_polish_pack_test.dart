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
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/core/settings/app_preferences_controller.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/onboarding/presentation/studio_onboarding_screen.dart';
import 'package:pdf_converter/features/password_lock/presentation/pdf_password_studio_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/application/scan_to_pdf_controller.dart';
import 'package:pdf_converter/features/shared/export_celebration/export_celebration_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int testCounter = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('pdf_polish_pack_test_');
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

  group('Native Platform Polish Invariants (Android & iOS)', () {
    test(
      'AndroidManifest uses localized @string/app_name, all 20 Day/Night widget preview PNGs exist, and iOS LaunchScreen supports Dark Mode',
      () {
        final root = Directory.current.path;

        // 1. AndroidManifest localized launcher label
        final manifest = File(
          p.join(root, 'android', 'app', 'src', 'main', 'AndroidManifest.xml'),
        ).readAsStringSync();
        expect(manifest, contains('android:label="@string/app_name"'));
        expect(
          manifest.contains('android:label="PDF Converter"'),
          isFalse,
        );

        // 2. Density-qualified Day & Night PNG widget gallery previews
        final resDir = p.join(root, 'android', 'app', 'src', 'main', 'res');
        expect(
          File(p.join(resDir, 'drawable', 'widget_preview_2x2.xml'))
              .existsSync(),
          isFalse,
        );
        expect(
          File(p.join(resDir, 'drawable', 'widget_preview_4x2.xml'))
              .existsSync(),
          isFalse,
        );

        const densities = <String>[
          'mdpi',
          'hdpi',
          'xhdpi',
          'xxhdpi',
          'xxxhdpi',
        ];
        for (final density in densities) {
          for (final qualifier in <String>[
            'drawable-$density',
            'drawable-night-$density',
          ]) {
            for (final previewName in <String>[
              'widget_preview_2x2.png',
              'widget_preview_4x2.png',
            ]) {
              final pngFile = File(p.join(resDir, qualifier, previewName));
              expect(
                pngFile.existsSync(),
                isTrue,
                reason: 'Missing $qualifier/$previewName',
              );
              final bytes = pngFile.readAsBytesSync();
              expect(bytes.length, greaterThan(500));
              // Verify PNG header magic bytes: 89 50 4E 47
              expect(bytes.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
            }
          }
        }

        // 3. iOS adaptive Day/Night LaunchScreen
        final storyboard = File(
          p.join(root, 'ios', 'Runner', 'Base.lproj', 'LaunchScreen.storyboard'),
        ).readAsStringSync();
        expect(
          storyboard,
          contains('<color key="backgroundColor" name="LaunchBackground"/>'),
        );

        final colorSetJson = jsonDecode(
          File(
            p.join(
              root,
              'ios',
              'Runner',
              'Assets.xcassets',
              'LaunchBackground.colorset',
              'Contents.json',
            ),
          ).readAsStringSync(),
        ) as Map<String, dynamic>;
        final colors = colorSetJson['colors'] as List<dynamic>;
        expect(colors.length, 2);
        final hasDarkAppearance = colors.any((entry) {
          final map = entry as Map<String, dynamic>;
          final appearances = map['appearances'] as List<dynamic>?;
          return appearances != null &&
              appearances.any(
                (a) => (a as Map<String, dynamic>)['value'] == 'dark',
              );
        });
        expect(hasDarkAppearance, isTrue);
      },
    );
  });

  group('3-Slide Interactive Onboarding, Paper Selection & Settings Replay', () {
    testWidgets(
      'Completes 3-slide Welcome Tour, applies default paper selection, fires transition hook, and replays from Settings',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        var transitionHookFired = 0;
        testCounter += 1;
        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            initialOnboardingCompletedProvider.overrideWithValue(false),
            onOnboardingTransitionCompletedProvider.overrideWithValue(() {
              transitionHookFired += 1;
            }),
            libraryDatabaseFactoryOverrideProvider.overrideWith(
              (ref) => createDatabaseFactoryFfi(noIsolate: true),
            ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_onb_$testCounter')),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(find.byType(StudioOnboardingScreen), findsOneWidget);
        expect(find.text('Scan & Convert 100% Offline'), findsOneWidget);

        // Advance Slide 1 -> Slide 2
        await tester.tap(
          find.byKey(const ValueKey<String>('onboarding_next_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Smart < 2 MB Portal Compression'), findsOneWidget);

        // Advance Slide 2 -> Slide 3
        await tester.tap(
          find.byKey(const ValueKey<String>('onboarding_next_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Sign, Japanese Hanko & Private Vault'),
          findsOneWidget,
        );

        // Select A4 paper on Slide 3 (English defaults to US Letter)
        expect(container.read(userPaperSizeOverrideProvider), isNull);
        await tester.tap(
          find.byKey(const ValueKey<String>('onboarding_paper_a4')),
        );
        await tester.pumpAndSettle();
        expect(
          container.read(userPaperSizeOverrideProvider),
          PdfPaperSize.a4,
        );

        // Tap "Start Studio" -> enters WorkspaceShellScreen
        await tester.tap(
          find.byKey(const ValueKey<String>('onboarding_start_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StudioOnboardingScreen), findsNothing);
        expect(
          find.byKey(const ValueKey<String>('workspace_navigation_bar')),
          findsOneWidget,
        );
        expect(transitionHookFired, 1);

        // Navigate to Settings tab and tap "Replay Welcome Tour"
        await tester.tap(
          find.byKey(const ValueKey<String>('nav_tab_settings')),
        );
        await tester.pumpAndSettle();

        final replayBtn = find.byKey(
          const ValueKey<String>('settings_replay_onboarding_button'),
        );
        await tester.scrollUntilVisible(
          replayBtn,
          180,
          scrollable: find.descendant(
            of: find.byKey(const ValueKey<String>('settings_list_view')),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(replayBtn);
        await tester.pumpAndSettle();

        expect(find.byType(StudioOnboardingScreen), findsOneWidget);
      },
    );
  });

  group('ExportCelebrationScreen Quick Rename, Save to Device & Password Chain', () {
    testWidgets(
      'End-to-end Celebration Quick Rename, Save to Device (with ad suppression) & AES Password Quick-Chain',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        String? capturedSuggestedName;
        final intentTracker = ExternalIntentTracker();
        testCounter += 1;

        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            externalIntentTrackerProvider.overrideWithValue(intentTracker),
            proEntitlementStateProvider.overrideWith((ref) => true),
            externalPdfSaveToDeviceProvider.overrideWithValue(({
              required String sourcePath,
              required String suggestedFileName,
              String? dialogTitle,
            }) {
              return intentTracker.runExternalFlow<String?>(
                ExternalIntentSource.filePicker,
                () async {
                  capturedSuggestedName = suggestedFileName;
                  return p.join(tempDir.path, suggestedFileName);
                },
              );
            }),
            libraryDatabaseFactoryOverrideProvider.overrideWith(
              (ref) => createDatabaseFactoryFfi(noIsolate: true),
            ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_cel_$testCounter')),
            ),
          ],
        );
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final seeded =
            await mockNative.seedSamplePdf(fileName: 'portal_form.pdf');
        final record = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Scan_Draft_01',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        final navContext =
            tester.element(find.byType(FoundationStudioPreviewScreen));
        Navigator.of(navContext).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ExportCelebrationScreen(
              exportedDocument: record,
              operationBadgeLabel: 'Photo to PDF',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Scan_Draft_01'), findsOneWidget);

        // 1. Quick Rename on Celebration Screen
        await tester.tap(
          find.byKey(const ValueKey<String>('celebration_rename_button')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('celebration_rename_input')),
          'Visa_Application_2026',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('celebration_rename_save_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Visa_Application_2026'), findsOneWidget);

        // 2. Save Copy to Device uses the newly renamed title & activates ExternalIntentTracker
        await tester.tap(
          find.byKey(const ValueKey<String>('celebration_save_device_button')),
        );
        await tester.pumpAndSettle();

        expect(capturedSuggestedName, 'Visa_Application_2026.pdf');
        expect(intentTracker.lastSource, ExternalIntentSource.filePicker);
        expect(intentTracker.shouldSuppressResumeAd(), isTrue);
        expect(find.text('PDF copy saved to your device.'), findsOneWidget);

        // 3. Quick-Chain chip routes directly into PdfPasswordStudioScreen
        final passwordChip = find.byKey(
          const ValueKey<String>('celebration_chain_password_chip'),
        );
        await tester.ensureVisible(passwordChip);
        await tester.pumpAndSettle();
        await tester.tap(passwordChip);
        await tester.pumpAndSettle();

        expect(find.byType(PdfPasswordStudioScreen), findsOneWidget);
      },
    );
  });

  group('DocumentLibraryScreen Batch Multi-Select Mode', () {
    testWidgets(
      'Long-press enters multi-select, selects multiple items, and batch-deletes PDFs in SQLite',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        testCounter += 1;
        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            libraryDatabaseFactoryOverrideProvider.overrideWith(
              (ref) => createDatabaseFactoryFfi(noIsolate: true),
            ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_batch_$testCounter')),
            ),
          ],
        );
        addTearDown(container.dispose);

        final repo = container.read(documentLibraryRepositoryProvider);
        final f1 = await mockNative.seedSamplePdf(fileName: 'b1.pdf');
        final f2 = await mockNative.seedSamplePdf(fileName: 'b2.pdf');
        final f3 = await mockNative.seedSamplePdf(fileName: 'b3.pdf');
        final d1 = await repo.importExternalPdfFile(
          sourcePath: f1.path,
          preferredTitle: 'Batch Alpha',
        );
        final d2 = await repo.importExternalPdfFile(
          sourcePath: f2.path,
          preferredTitle: 'Batch Beta',
        );
        await repo.importExternalPdfFile(
          sourcePath: f3.path,
          preferredTitle: 'Batch Gamma',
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

        // Switch to Library tab
        await tester.tap(
          find.byKey(const ValueKey<String>('nav_tab_library')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Batch Alpha'), findsOneWidget);
        expect(find.text('Batch Beta'), findsOneWidget);
        expect(find.text('Batch Gamma'), findsOneWidget);

        // Long-press Batch Alpha -> enters multi-select mode (1 Selected)
        await tester.longPress(
          find.byKey(ValueKey<String>('library_doc_${d1.id}')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('library_batch_action_bar')),
          findsOneWidget,
        );
        expect(find.text('1 Selected'), findsOneWidget);

        // Tap Batch Beta -> 2 Selected
        await tester.tap(
          find.byKey(ValueKey<String>('library_doc_${d2.id}')),
        );
        await tester.pumpAndSettle();
        expect(find.text('2 Selected'), findsOneWidget);

        // Batch delete those 2 selected documents
        await tester.tap(
          find.byKey(const ValueKey<String>('library_batch_delete_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Delete 2 PDFs?'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey<String>('library_batch_delete_confirm_button'),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('library_batch_action_bar')),
          findsNothing,
        );
        expect(find.text('Batch Alpha'), findsNothing);
        expect(find.text('Batch Beta'), findsNothing);
        expect(find.text('Batch Gamma'), findsOneWidget);
      },
    );
  });
}
