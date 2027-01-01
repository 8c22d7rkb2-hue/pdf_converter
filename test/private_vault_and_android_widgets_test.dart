import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/services/external_intent_tracker.dart';
import 'package:pdf_converter/core/widgets_bridge/home_widget_sync_service.dart';
import 'package:pdf_converter/features/compressor/presentation/pdf_compressor_screen.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'package:pdf_converter/features/viewer/presentation/pdf_viewer_screen.dart';
import 'package:pdf_converter/features/vault/services/vault_auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeVaultAuthService extends VaultAuthService {
  VaultAuthOutcome outcome = VaultAuthOutcome.authenticated;
  int authCallCount = 0;

  @override
  Future<VaultAuthOutcome> authenticate({required String localizedReason}) async {
    authCallCount += 1;
    return outcome;
  }
}

void main() {
  sqfliteFfiInit();

  const homeWidgetChannel = MethodChannel(NativePdfChannels.homeWidget);
  const standardCodec = StandardMethodCodec();
  final forbiddenCompact = <String>['sora', 'labs'].join();
  final forbiddenSpaced = <String>['Sora', ' ', 'Labs'].join();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int testRun = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = Directory.systemTemp.createTempSync('scanbinder_vault_widget_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(homeWidgetChannel, null);
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } on FileSystemException {
        // Ignore transient Windows file lock during teardown.
      }
    }
  });

  group('Biometric Private Vault Isolation, Auth & Lifecycle Auto-Lock', () {
    testWidgets(
      'Hides vaulted titles when locked, records systemPermission on unlock, moves public PDF to Vault, and auto-locks immediately on AppLifecycleState.paused',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        testRun += 1;
        final fakeAuth = _FakeVaultAuthService();
        final intentTracker = ExternalIntentTracker();

        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            proEntitlementStateProvider.overrideWith((ref) => true),
            vaultAuthServiceProvider.overrideWithValue(fakeAuth),
            externalIntentTrackerProvider.overrideWithValue(intentTracker),
            libraryDatabaseFactoryOverrideProvider.overrideWith(
              (ref) => createDatabaseFactoryFfi(noIsolate: true),
            ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_vault_$testRun')),
            ),
          ],
        );
        addTearDown(container.dispose);

        final seedSecret = await mockNative.seedSamplePdf(
          fileName: 'secret_ma.pdf',
          pageCount: 4,
        );
        final seedPublic = await mockNative.seedSamplePdf(
          fileName: 'travel_receipt.pdf',
          pageCount: 1,
        );

        final repo = container.read(documentLibraryRepositoryProvider);
        final vaultedDoc = await repo.importExternalPdfFile(
          sourcePath: seedSecret.path,
          preferredTitle: 'Confidential Board Term Sheet',
        );
        await repo.setDocumentVaulted(vaultedDoc.id, isVaulted: true);

        final publicDoc = await repo.importExternalPdfFile(
          sourcePath: seedPublic.path,
          preferredTitle: 'Public Travel Receipt',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to Tab 2 (Vault)
        await tester.tap(find.byKey(const ValueKey<String>('nav_tab_vault')));
        await tester.pumpAndSettle();

        // While locked: count is visible, vaulted document title is strictly absent!
        expect(find.text('1 Vaulted PDF Protected'), findsOneWidget);
        expect(find.text('Confidential Board Term Sheet'), findsNothing);

        // Authenticate via biometric gate
        await tester.tap(
          find.byKey(const ValueKey<String>('vault_unlock_cta_button')),
        );
        await tester.pumpAndSettle();

        expect(fakeAuth.authCallCount, 1);
        expect(intentTracker.lastSource, ExternalIntentSource.systemPermission);
        expect(intentTracker.shouldSuppressResumeAd(), isTrue);

        // Unlocked Vault reveals vaulted document
        expect(find.text('Confidential Board Term Sheet'), findsOneWidget);

        // Move public document into Vault via "+ Add PDF to Vault"
        await tester.tap(
          find.byKey(const ValueKey<String>('vault_add_pdf_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(ValueKey<String>('picker_doc_item_${publicDoc.id}')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Confidential Board Term Sheet'), findsOneWidget);
        expect(find.text('Public Travel Receipt'), findsOneWidget);

        // Simulate app moving to background (inactive -> hidden -> paused) and returning
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        tester.binding
            .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();

        // Vault MUST immediately auto-lock and purge all titles from widget tree!
        expect(
          find.byKey(const ValueKey<String>('vault_locked_gate_card')),
          findsOneWidget,
        );
        expect(find.text('2 Vaulted PDFs Protected'), findsOneWidget);
        expect(find.text('Confidential Board Term Sheet'), findsNothing);
        expect(find.text('Public Travel Receipt'), findsNothing);
      },
    );
  });

  group('Android Home Screen Widgets (2x2 & 4x2) Sync, Action Router & Native Integrity', () {
    testWidgets(
      'Syncs updateLastPublicPdf excluding vaulted PDFs and routes onWidgetAction ("scan", "photo_to_pdf", "compress", "last_pdf")',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final recordedUpdates = <Map<String, Object?>>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(homeWidgetChannel, (call) async {
          if (call.method == 'updateLastPublicPdf') {
            final map = Map<String, Object?>.from(
              call.arguments as Map<Object?, Object?>,
            );
            recordedUpdates.add(map);
          } else if (call.method == 'consumeInitialWidgetAction') {
            return null;
          }
          return null;
        });

        testRun += 1;
        final container = ProviderContainer(
          overrides: <Override>[
            nativePdfPlatformProvider.overrideWithValue(mockNative),
            proEntitlementStateProvider.overrideWith((ref) => true),
            homeWidgetForceChannelProvider.overrideWithValue(true),
            libraryDatabaseFactoryOverrideProvider.overrideWith(
              (ref) => createDatabaseFactoryFfi(noIsolate: true),
            ),
            libraryDatabasePathOverrideProvider
                .overrideWithValue(inMemoryDatabasePath),
            libraryManagedDirectoryOverrideProvider.overrideWithValue(
              Directory(p.join(tempDir.path, 'managed_hw_$testRun')),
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

        final repo = container.read(documentLibraryRepositoryProvider);
        final seedA = await mockNative.seedSamplePdf(fileName: 'doc_a.pdf');
        final seedB = await mockNative.seedSamplePdf(fileName: 'doc_b.pdf');

        final docA = await repo.importExternalPdfFile(
          sourcePath: seedA.path,
          preferredTitle: 'Public Guide A',
        );
        await tester.pump(const Duration(milliseconds: 20));
        final docB = await repo.importExternalPdfFile(
          sourcePath: seedB.path,
          preferredTitle: 'Latest Public Report B',
        );
        await repo.markDocumentOpened(docB.id);
        await container.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
        await tester.pumpAndSettle();

        expect(recordedUpdates.last['title'], 'Latest Public Report B');

        // Move Latest Public Report B into Private Vault -> widget MUST fall back to Public Guide A!
        await repo.setDocumentVaulted(docB.id, isVaulted: true);
        await container.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
        await tester.pumpAndSettle();

        expect(recordedUpdates.last['id'], docA.id);
        expect(recordedUpdates.last['title'], 'Public Guide A');

        Future<void> pushWidgetAction(String action) async {
          final encoded = standardCodec.encodeMethodCall(
            MethodCall('onWidgetAction', action),
          );
          final completer = Completer<void>();
          messenger.handlePlatformMessage(
            NativePdfChannels.homeWidget,
            encoded,
            (_) => completer.complete(),
          );
          await completer.future;
          await tester.pumpAndSettle();
        }

        // 1. "scan" -> ScanToPdfStudioScreen
        await pushWidgetAction(HomeWidgetActions.scan);
        expect(find.byType(ScanToPdfStudioScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(ScanToPdfStudioScreen))).pop();
        await tester.pumpAndSettle();

        // 2. "photo_to_pdf" -> ScanToPdfStudioScreen
        await pushWidgetAction(HomeWidgetActions.photoToPdf);
        expect(find.byType(ScanToPdfStudioScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(ScanToPdfStudioScreen))).pop();
        await tester.pumpAndSettle();

        // 3. "compress" -> PdfCompressorScreen
        await pushWidgetAction(HomeWidgetActions.compress);
        expect(find.byType(PdfCompressorScreen), findsOneWidget);
        Navigator.of(tester.element(find.byType(PdfCompressorScreen))).pop();
        await tester.pumpAndSettle();

        // 4. "last_pdf" -> PdfViewerScreen showing Public Guide A (NOT vaulted docB!)
        await pushWidgetAction(HomeWidgetActions.lastPdf);
        expect(find.byType(PdfViewerScreen), findsOneWidget);
        expect(find.text('Public Guide A'), findsOneWidget);
        expect(find.text('Latest Public Report B'), findsNothing);
      },
    );

    test(
      'Native AndroidManifest, Kotlin AppWidgetProviders, RemoteViews XMLs & 4-locale strings obey all invariants',
      () {
        final root = Directory.current.path;
        final mainDir = p.join(root, 'android', 'app', 'src', 'main');
        final kotlinPkgDir = p.join(
          mainDir,
          'kotlin',
          'com',
          'scanbinder',
          'pdfconverter',
        );
        final resDir = p.join(mainDir, 'res');

        final manifest = File(p.join(mainDir, 'AndroidManifest.xml'))
            .readAsStringSync();
        expect(manifest, contains('.CompactPdfAppWidgetProvider'));
        expect(manifest, contains('.StudioPdfAppWidgetProvider'));
        expect(manifest, contains('android.appwidget.action.APPWIDGET_UPDATE'));
        expect(manifest, contains('@xml/widget_pdf_compact_2x2_info'));
        expect(manifest, contains('@xml/widget_pdf_studio_4x2_info'));

        final compactKt = File(
          p.join(kotlinPkgDir, 'CompactPdfAppWidgetProvider.kt'),
        ).readAsStringSync();
        final studioKt = File(
          p.join(kotlinPkgDir, 'StudioPdfAppWidgetProvider.kt'),
        ).readAsStringSync();
        final bridgeKt = File(
          p.join(kotlinPkgDir, 'HomeWidgetBridge.kt'),
        ).readAsStringSync();

        expect(compactKt, contains('FLAG_IMMUTABLE'));
        expect(studioKt, contains('StudioPdfAppWidgetProvider'));
        expect(bridgeKt, contains('com.scanbinder.pdfconverter/home_widget'));
        expect(bridgeKt, contains('scanbinder_widget_prefs'));

        // Verify RemoteViews-safe XML layouts (ZERO ConstraintLayout) and preview wiring
        for (final layoutName in <String>[
          'widget_pdf_compact_2x2.xml',
          'widget_pdf_studio_4x2.xml',
          'widget_pdf_compact_2x2_preview.xml',
          'widget_pdf_studio_4x2_preview.xml',
        ]) {
          final xml = File(p.join(resDir, 'layout', layoutName))
              .readAsStringSync();
          expect(xml.contains('ConstraintLayout'), isFalse);
          expect(xml.toLowerCase().contains(forbiddenCompact), isFalse);
          expect(
            xml.toLowerCase().contains(forbiddenSpaced.toLowerCase()),
            isFalse,
          );
        }

        // Verify previewImage and Android 12+ previewLayout metadata
        final info2x2 = File(
          p.join(resDir, 'xml', 'widget_pdf_compact_2x2_info.xml'),
        ).readAsStringSync();
        final info4x2V31 = File(
          p.join(resDir, 'xml-v31', 'widget_pdf_studio_4x2_info.xml'),
        ).readAsStringSync();
        expect(info2x2, contains('android:previewImage'));
        expect(info4x2V31, contains('android:previewLayout'));

        // Verify all 14 localized strings.xml files (values + ja, de, ar, es, fr, pt, ko, it, zh, tr, nl, in, pl)
        final stringFiles = Directory(resDir)
            .listSync()
            .whereType<Directory>()
            .where((d) => p.basename(d.path).startsWith('values'))
            .map((d) => File(p.join(d.path, 'strings.xml')))
            .where((f) => f.existsSync())
            .toList();

        final valuesDirsWithStrings = stringFiles
            .map((f) => p.basename(f.parent.path))
            .toSet();
        expect(
          valuesDirsWithStrings,
          <String>{
            'values',
            'values-ja',
            'values-de',
            'values-ar',
            'values-es',
            'values-fr',
            'values-pt',
            'values-ko',
            'values-it',
            'values-zh',
            'values-tr',
            'values-nl',
            'values-in',
            'values-pl',
          },
        );

        for (final strFile in stringFiles) {
          final content = strFile.readAsStringSync().toLowerCase();
          expect(content.contains(forbiddenCompact), isFalse);
          expect(content.contains(forbiddenSpaced.toLowerCase()), isFalse);
        }
      },
    );
  });
}
