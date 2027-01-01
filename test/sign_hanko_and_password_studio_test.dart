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
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/password_lock/presentation/pdf_password_studio_screen.dart';
import 'package:pdf_converter/features/shared/export_celebration/export_celebration_screen.dart';
import 'package:pdf_converter/features/sign_hanko/data/saved_stamps_repository.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/sign_hanko_studio_screen.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int caseIdx = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = Directory.systemTemp.createTempSync('scanbinder_sign_pwd_test_');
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

  ProviderContainer createContainer({required bool isProUnlocked}) {
    caseIdx += 1;
    return ProviderContainer(
      overrides: <Override>[
        nativePdfPlatformProvider.overrideWithValue(mockNative),
        proEntitlementStateProvider.overrideWith((ref) => isProUnlocked),
        libraryDatabaseFactoryOverrideProvider.overrideWith(
          (ref) => createDatabaseFactoryFfi(noIsolate: true),
        ),
        libraryDatabasePathOverrideProvider
            .overrideWithValue(inMemoryDatabasePath),
        libraryManagedDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'managed_$caseIdx')),
        ),
        savedStampsDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'stamps_$caseIdx')),
        ),
      ],
    );
  }

  Widget wrapScreen(
    ProviderContainer container,
    Widget home, {
    Locale locale = const Locale('en'),
    Key? appKey,
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        key: appKey,
        locale: locale,
        supportedLocales: PdfConverterApp.coreLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.light(locale),
        home: home,
      ),
    );
  }

  group('SignAndHankoStudioScreen Free vs Pro & Burn-In Verification', () {
    testWidgets(
      'Free user previews 電子署名法 notice, hits Pro gate on Hanko placement, and burns in Handwritten Signature within daily quota',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createContainer(isProUnlocked: false);
        addTearDown(container.dispose);

        final seeded = await mockNative.seedSamplePdf(
          fileName: 'agreement.pdf',
          pageCount: 2,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final doc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Service Agreement',
        );

        await tester.pumpWidget(
          wrapScreen(
            container,
            SignAndHankoStudioScreen(initialDocument: doc),
            locale: const Locale('ja'),
          ),
        );
        await tester.pumpAndSettle();

        // Open Hanko generator sheet -> verify 電子署名法 legal notice & Pro gate
        await tester.tap(
          find.byKey(const ValueKey<String>('sign_studio_add_hanko_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('hanko_legal_notice_card')),
          findsOneWidget,
        );
        expect(find.textContaining('電子署名法'), findsOneWidget);

        final placeHankoBtn =
            find.byKey(const ValueKey<String>('hanko_place_on_page_button'));
        await tester.ensureVisible(placeHankoBtn);
        await tester.pumpAndSettle();
        await tester.tap(placeHankoBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('pro_upgrade_prompt_sheet')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('pro_upgrade_dismiss_button')),
        );
        await tester.pumpAndSettle();

        // Close Hanko preview sheet
        Navigator.of(tester.element(find.byType(SignAndHankoStudioScreen))).pop();
        await tester.pumpAndSettle();

        // Draw a Handwritten Ink Signature (Free-eligible!) and burn it in
        await tester.tap(
          find.byKey(const ValueKey<String>('sign_studio_add_signature_button')),
        );
        await tester.pumpAndSettle();

        await tester.drag(
          find.byKey(const ValueKey<String>('vector_signature_canvas')),
          const Offset(110, 24),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('sig_place_on_page_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('sign_apply_burn_in_cta_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExportCelebrationScreen), findsOneWidget);
        expect(
          container
              .read(studioQuotaPolicyProvider)
              .remainingFreeAdvancedExportsToday,
          1,
        );
      },
    );

    testWidgets(
      'Pro user places Signature + 日付印 (令和9.01.05) Hanko, scales & rotates, and burns in 2 normalized PNG overlays into SQLite',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createContainer(isProUnlocked: true);
        addTearDown(container.dispose);

        final seeded = await mockNative.seedSamplePdf(
          fileName: 'po_2027.pdf',
          pageCount: 2,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final doc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Purchase Order 2027',
        );

        await tester.pumpWidget(
          wrapScreen(
            container,
            SignAndHankoStudioScreen(
              initialDocument: doc,
              initialHankoDateOverride: DateTime(2027, 1, 5),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Add Handwritten Signature
        await tester.tap(
          find.byKey(const ValueKey<String>('sign_studio_add_signature_button')),
        );
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const ValueKey<String>('vector_signature_canvas')),
          const Offset(120, -18),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('sig_place_on_page_button')),
        );
        await tester.pumpAndSettle();

        // 2. Add 日付印 (令和9.01.05) Hanko Seal
        await tester.tap(
          find.byKey(const ValueKey<String>('sign_studio_add_hanko_button')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('hanko_tab_hizukein')),
        );
        await tester.pumpAndSettle();
        expect(find.text('令和9.01.05'), findsOneWidget);

        final placeBtn =
            find.byKey(const ValueKey<String>('hanko_place_on_page_button'));
        await tester.ensureVisible(placeBtn);
        await tester.pumpAndSettle();
        await tester.tap(placeBtn);
        await tester.pumpAndSettle();

        // 3. Scale + Rotate active Hanko stamp via manipulation toolbar
        await tester.tap(
          find.byKey(const ValueKey<String>('stamp_toolbar_scale_up')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('stamp_toolbar_rotate_right')),
        );
        await tester.pumpAndSettle();

        // 4. Burn in overlays
        await tester.tap(
          find.byKey(const ValueKey<String>('sign_apply_burn_in_cta_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExportCelebrationScreen), findsOneWidget);

        final burnCalls = mockNative.callLog
            .where((c) => c.operation == 'burnInOverlays')
            .toList();
        expect(burnCalls.length, 1);

        final req = BurnInOverlaysRequest.fromMap(burnCalls.single.arguments);
        expect(req.overlays.length, 2);
        for (final ov in req.overlays) {
          expect(ov.pageIndex, 0);
          expect(ov.pngBytes.length, greaterThan(40));
          // PNG magic signature 0x89 0x50 0x4E 0x47
          expect(ov.pngBytes.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
          expect(ov.normalizedLeft, inInclusiveRange(0.0, 1.0));
          expect(ov.normalizedTop, inInclusiveRange(0.0, 1.0));
          expect(ov.normalizedWidth, inInclusiveRange(0.03, 1.0));
          expect(ov.normalizedHeight, inInclusiveRange(0.03, 1.0));
        }
        expect(req.overlays[1].rotationDegrees, closeTo(15.0, 1e-3));

        final libraryDocs =
            await tester.runAsync(() => repo.listLibraryDocuments()) ??
                const <PdfDocumentRecord>[];
        expect(
          libraryDocs.any((d) => d.sourceTool == DocumentSourceTool.signedHanko),
          isTrue,
        );
      },
    );
  });

  group('PdfPasswordStudioScreen AES Lock & Unlock Flow', () {
    testWidgets(
      'Locks unencrypted PDF with AES password, rejects wrong unlock password inline, and unlocks with valid password',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = createContainer(isProUnlocked: true);
        addTearDown(container.dispose);

        final seeded = await mockNative.seedSamplePdf(
          fileName: 'tax_return.pdf',
          pageCount: 3,
        );
        final repo = container.read(documentLibraryRepositoryProvider);
        final plainDoc = await repo.importExternalPdfFile(
          sourcePath: seeded.path,
          preferredTitle: 'Tax Return 2026',
        );

        // 1. Lock PDF
        await tester.pumpWidget(
          wrapScreen(
            container,
            PdfPasswordStudioScreen(initialDocument: plainDoc),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('password_lock_open_input')),
          'VaultKey#2026',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('password_lock_confirm_input')),
          'VaultKey#2026',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('password_execute_cta_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExportCelebrationScreen), findsOneWidget);
        expect(
          mockNative.callLog.any((c) => c.operation == 'lockPdfWithPassword'),
          isTrue,
        );

        final docsAfterLock =
            await tester.runAsync(() => repo.listLibraryDocuments()) ??
                const <PdfDocumentRecord>[];
        final lockedRecord = docsAfterLock.firstWhere(
          (d) => d.sourceTool == DocumentSourceTool.passwordLocked,
        );
        expect(lockedRecord.isEncrypted, isTrue);

        // 2. Open PdfPasswordStudioScreen seeded with lockedRecord -> auto-selects Unlock mode
        await tester.pumpWidget(
          wrapScreen(
            container,
            PdfPasswordStudioScreen(
              key: const ValueKey<String>('unlock_studio_instance'),
              initialDocument: lockedRecord,
            ),
            appKey: const ValueKey<String>('unlock_material_app'),
          ),
        );
        await tester.pumpAndSettle();

        // Wrong password -> inline localized INVALID_PASSWORD error
        await tester.enterText(
          find.byKey(const ValueKey<String>('password_unlock_current_input')),
          'wrong-secret',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('password_execute_cta_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Incorrect password. Please try again.'),
          findsOneWidget,
        );

        // Valid password -> unlocks cleanly and persists isEncrypted == false
        await tester.enterText(
          find.byKey(const ValueKey<String>('password_unlock_current_input')),
          'VaultKey#2026',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('password_execute_cta_button')),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExportCelebrationScreen), findsOneWidget);
        expect(
          mockNative.callLog.any((c) => c.operation == 'unlockPdfWithPassword'),
          isTrue,
        );

        final docsAfterUnlock =
            await tester.runAsync(() => repo.listLibraryDocuments()) ??
                const <PdfDocumentRecord>[];
        final unlockedRecord = docsAfterUnlock.firstWhere(
          (d) => d.sourceTool == DocumentSourceTool.passwordUnlocked,
        );
        expect(unlockedRecord.isEncrypted, isFalse);
      },
    );
  });
}
