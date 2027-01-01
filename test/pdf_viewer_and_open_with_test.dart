import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/viewer/presentation/pdf_viewer_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  const openWithChannel = MethodChannel(NativePdfChannels.openWith);
  const standardCodec = StandardMethodCodec();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int dbIndex = 0;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('scanbinder_viewer_test_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(openWithChannel, null);
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } on FileSystemException {
        // Ignore transient Windows SQLite lock during teardown.
      }
    }
  });

  List<Override> createOverrides({Directory? managedOverride}) {
    dbIndex += 1;
    return <Override>[
      nativePdfPlatformProvider.overrideWithValue(mockNative),
      libraryDatabaseFactoryOverrideProvider.overrideWith(
        (ref) => createDatabaseFactoryFfi(noIsolate: true),
      ),
      libraryDatabasePathOverrideProvider
          .overrideWithValue(inMemoryDatabasePath),
      libraryManagedDirectoryOverrideProvider.overrideWithValue(
        managedOverride ?? Directory(p.join(tempDir.path, 'managed_$dbIndex')),
      ),
    ];
  }

  group('ExternalIntentTracker 3-second ad suppression grace window', () {
    test('Suppresses while flow is active and for strictly 3 seconds after completion', () async {
      var now = DateTime(2026, 12, 31, 15, 0, 0);
      final tracker = ExternalIntentTracker(clock: () => now);

      expect(tracker.shouldSuppressResumeAd(), isFalse);

      final completer = Completer<String>();
      final flowFuture = tracker.runExternalFlow<String>(
        ExternalIntentSource.filePicker,
        () => completer.future,
      );

      expect(tracker.isExternalFlowActive, isTrue);
      expect(tracker.lastSource, ExternalIntentSource.filePicker);
      expect(tracker.shouldSuppressResumeAd(), isTrue);

      completer.complete('/tmp/selected.pdf');
      await flowFuture;

      expect(tracker.isExternalFlowActive, isFalse);
      // Within 3-second post-return grace window (2.5s elapsed) -> suppressed
      now = now.add(const Duration(milliseconds: 2500));
      expect(tracker.shouldSuppressResumeAd(), isTrue);

      // Past 3-second grace window (3.1s elapsed) -> no longer suppressed
      now = now.add(const Duration(milliseconds: 600));
      expect(tracker.shouldSuppressResumeAd(), isFalse);
    });
  });

  group('PdfViewerScreen multi-page navigation & encrypted unlock flow', () {
    testWidgets(
      'Renders multi-page PDF, shows tabular 1 / 4 counter, and jumps via filmstrip tap',
      (WidgetTester tester) async {
        final container = ProviderContainer(overrides: createOverrides());
        addTearDown(container.dispose);

        final seeded = await mockNative.seedSamplePdf(
          fileName: 'handbook.pdf',
          pageCount: 4,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Studio Handbook',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        // Open directly via tapping the recent document card on Home Hub
        await tester.drag(find.byType(ListView), const Offset(0, -450));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Studio Handbook'));
        await tester.pumpAndSettle();

        expect(find.byType(PdfViewerScreen), findsOneWidget);
        expect(find.text('1 / 4'), findsOneWidget);

        // Tap page 3 thumbnail in filmstrip (0-based index 2)
        await tester.tap(
          find.byKey(const ValueKey<String>('filmstrip_page_2')),
        );
        await tester.pumpAndSettle();
        expect(find.text('3 / 4'), findsOneWidget);
      },
    );

    testWidgets(
      'Encrypted PDF shows password card, rejects wrong password inline, and unlocks cleanly in memory',
      (WidgetTester tester) async {
        final managedDir = Directory(p.join(tempDir.path, 'managed_encrypted'))
          ..createSync(recursive: true);
        mockNative = MockNativePdfPlatform(workingDirectory: managedDir);

        final container = ProviderContainer(
          overrides: createOverrides(managedOverride: managedDir),
        );
        addTearDown(container.dispose);

        final plain = await mockNative.seedSamplePdf(
          fileName: 'plain_pay.pdf',
          pageCount: 3,
        );
        final locked = await mockNative.lockPdfWithPassword(
          PasswordProtectRequest(
            inputPath: plain.path,
            userPassword: 'correct-password',
            outputFileName: 'payslip_locked.pdf',
          ),
        );

        final repo = container.read(documentLibraryRepositoryProvider);
        final doc = await repo.importExternalPdfFile(
          sourcePath: locked.path,
          preferredTitle: 'Payslip Dec 2026',
        );
        expect(doc.isEncrypted, isTrue);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -450));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Payslip Dec 2026'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('encrypted_pdf_card')),
          findsOneWidget,
        );

        // 1. Submit wrong password -> inline error message
        await tester.enterText(
          find.byKey(const ValueKey<String>('viewer_password_input')),
          'wrong-pass',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('viewer_unlock_button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('viewer_password_error')),
          findsOneWidget,
        );

        // 2. Submit valid password -> unlocks and renders 1 / 3
        await tester.enterText(
          find.byKey(const ValueKey<String>('viewer_password_input')),
          'correct-password',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('viewer_unlock_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('encrypted_pdf_card')),
          findsNothing,
        );
        expect(find.text('1 / 3'), findsOneWidget);
      },
    );
  });

  group('OS "Open PDF With..." Cold-Start & Warm-Resume Channel Integration', () {
    testWidgets(
      'Imports cold-start consumeInitialSharedPdf AND live onIncomingPdf into SQLite and opens PdfViewerScreen',
      (WidgetTester tester) async {
        final coldPdf = await mockNative.seedSamplePdf(
          fileName: 'cold_shared.pdf',
          pageCount: 2,
        );
        final warmPdf = await mockNative.seedSamplePdf(
          fileName: 'warm_airdrop.pdf',
          pageCount: 5,
        );

        var coldConsumed = false;
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(openWithChannel, (call) async {
          if (call.method == 'consumeInitialSharedPdf' && !coldConsumed) {
            coldConsumed = true;
            return <String, String>{
              'path': coldPdf.path,
              'title': 'Cold Start Shared Contract',
            };
          }
          return null;
        });

        final container = ProviderContainer(overrides: createOverrides());
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        // Cold-start PDF automatically imported and opened in PdfViewerScreen
        expect(find.byType(PdfViewerScreen), findsOneWidget);
        expect(find.text('Cold Start Shared Contract'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('viewer_open_with_banner')),
          findsOneWidget,
        );
        expect(find.text('1 / 2'), findsOneWidget);

        // Now simulate a warm-resume `onIncomingPdf` push from native OS
        final encodedCall = standardCodec.encodeMethodCall(
          MethodCall('onIncomingPdf', <String, String>{
            'path': warmPdf.path,
            'title': 'Warm Resume AirDrop PDF',
          }),
        );
        final completer = Completer<void>();
        messenger.handlePlatformMessage(
          NativePdfChannels.openWith,
          encodedCall,
          (_) => completer.complete(),
        );
        await completer.future;
        await tester.pumpAndSettle();

        expect(find.text('Warm Resume AirDrop PDF'), findsOneWidget);
        expect(find.text('1 / 5'), findsOneWidget);

        final repo = container.read(documentLibraryRepositoryProvider);
        final allDocs = await repo.listLibraryDocuments();
        expect(allDocs.length, 2);
      },
    );

    test('AndroidManifest, OpenWithPdfHandler.kt, MainActivity.kt & AppDelegate.swift register open_with channel and application/pdf filters', () {
      final root = Directory.current.path;
      final manifest = File(
        p.join(root, 'android', 'app', 'src', 'main', 'AndroidManifest.xml'),
      ).readAsStringSync();
      final kotlinHandler = File(
        p.join(
          root,
          'android',
          'app',
          'src',
          'main',
          'kotlin',
          'com',
          'scanbinder',
          'pdfconverter',
          'OpenWithPdfHandler.kt',
        ),
      ).readAsStringSync();
      final mainActivity = File(
        p.join(
          root,
          'android',
          'app',
          'src',
          'main',
          'kotlin',
          'com',
          'scanbinder',
          'pdfconverter',
          'MainActivity.kt',
        ),
      ).readAsStringSync();
      final iosAppDelegate = File(
        p.join(root, 'ios', 'Runner', 'AppDelegate.swift'),
      ).readAsStringSync();

      expect(manifest, contains('android.intent.action.VIEW'));
      expect(manifest, contains('android.intent.action.SEND'));
      expect(manifest, contains('application/pdf'));
      expect(kotlinHandler, contains(NativePdfChannels.openWith));
      expect(kotlinHandler, contains('consumeInitialSharedPdf'));
      expect(kotlinHandler, contains('onIncomingPdf'));
      expect(mainActivity, contains('OpenWithPdfHandler'));
      expect(iosAppDelegate, contains(NativePdfChannels.openWith));
      expect(iosAppDelegate, contains('consumeInitialSharedPdf'));
      expect(iosAppDelegate, contains('onIncomingPdf'));
    });
  });
}
