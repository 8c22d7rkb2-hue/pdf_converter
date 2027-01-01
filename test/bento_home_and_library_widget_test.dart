import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  final forbiddenOrgCompact = <String>['sora', 'labs'].join();
  final forbiddenOrgSpaced = <String>['Sora', ' ', 'Labs'].join();
  final androidPublisher = <String>['Arca', 'Games'].join();
  final androidEmailUser = <String>['mohamed', 'wooous'].join();
  final androidEmail = '$androidEmailUser@gmail.com';

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  int dbCounter = 0;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('scanbinder_hub_widget_');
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

  List<Override> buildTestOverrides() {
    dbCounter += 1;
    return <Override>[
      nativePdfPlatformProvider.overrideWithValue(mockNative),
      libraryDatabaseFactoryOverrideProvider.overrideWith(
        (ref) => createDatabaseFactoryFfi(noIsolate: true),
      ),
      libraryDatabasePathOverrideProvider
          .overrideWithValue(inMemoryDatabasePath),
      libraryManagedDirectoryOverrideProvider.overrideWithValue(
        Directory(p.join(tempDir.path, 'managed_$dbCounter')),
      ),
    ];
  }

  group('Bento Home Hub, Library Tab & Settings Tab Widget Verification', () {
    testWidgets(
      'Renders Bento Home Hub & recent non-vaulted documents across en, ja, de, and ar (RTL) without overflow on 390x844',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final samplePdf = await mockNative.seedSamplePdf(
          fileName: 'quarterly_review.pdf',
          pageCount: 6,
          targetSizeBytes: 980000,
        );

        for (final locale in PdfConverterApp.coreLocales) {
          final container = ProviderContainer(overrides: buildTestOverrides());

          final repo = container.read(documentLibraryRepositoryProvider);
          await repo.importExternalPdfFile(
            sourcePath: samplePdf.path,
            preferredTitle: 'Quarterly Review 2026',
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              key: ValueKey<String>('hub_scope_${locale.languageCode}'),
              container: container,
              child: PdfConverterApp(localeOverride: locale),
            ),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const ValueKey<String>('bento_card_cameraScan')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('bento_card_photoToPdf')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey<String>('bento_card_compressPdf')),
            findsOneWidget,
          );

          if (locale.languageCode == 'ar') {
            final ctx =
                tester.element(find.byType(WorkspaceShellScreen));
            expect(Directionality.of(ctx), TextDirection.rtl);
          }

          // Scroll down to Recent Documents and verify the imported PDF renders
          await tester.drag(find.byType(ListView), const Offset(0, -680));
          await tester.pumpAndSettle();
          expect(
            find.text('Quarterly Review 2026'),
            findsOneWidget,
            reason: 'Expected Recent Document in locale ${locale.languageCode}',
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(const SizedBox.shrink());
          await container.read(libraryDatabaseProvider).close();
          container.dispose();
        }
      },
    );

    testWidgets(
      'Library tab creates folders via dialog, toggles favorites, and filters reactively by search query',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final pdf1 = await mockNative.seedSamplePdf(fileName: 'alpha.pdf');
        final pdf2 = await mockNative.seedSamplePdf(fileName: 'beta.pdf');

        final container = ProviderContainer(overrides: buildTestOverrides());
        addTearDown(container.dispose);
        final repo = container.read(documentLibraryRepositoryProvider);
        final doc1 = await repo.importExternalPdfFile(
          sourcePath: pdf1.path,
          preferredTitle: 'Invoice Tokyo',
        );
        await repo.importExternalPdfFile(
          sourcePath: pdf2.path,
          preferredTitle: 'Contract Berlin',
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const PdfConverterApp(localeOverride: Locale('en')),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Library tab
        await tester.tap(find.byKey(const ValueKey<String>('nav_tab_library')));
        await tester.pumpAndSettle();

        expect(find.text('Invoice Tokyo'), findsOneWidget);
        expect(find.text('Contract Berlin'), findsOneWidget);

        // Create a new folder via dialog
        await tester.tap(
          find.byKey(const ValueKey<String>('create_folder_chip')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('new_folder_name_input')),
          'Tax 2026',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('new_folder_confirm_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tax 2026'), findsOneWidget);

        // Toggle favorite on Invoice Tokyo and filter by Favorites
        await tester.tap(
          find.byKey(ValueKey<String>('fav_toggle_${doc1.id}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('filter_chip_favorites')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Invoice Tokyo'), findsOneWidget);
        expect(find.text('Contract Berlin'), findsNothing);

        // Reset to All and filter via search query
        await tester.tap(find.byKey(const ValueKey<String>('filter_chip_all')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('library_search_field')),
          'Berlin',
        );
        await tester.pumpAndSettle();
        expect(find.text('Contract Berlin'), findsOneWidget);
        expect(find.text('Invoice Tokyo'), findsNothing);
      },
    );

    testWidgets(
      'Settings tab strictly isolates Android (ArcaGames + email) vs iOS (© 2026 Hassan Attia, zero Android/forbidden strings)',
      (WidgetTester tester) async {
        // 1. Android Settings check
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: buildTestOverrides(),
              child: const PdfConverterApp(localeOverride: Locale('en')),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(const ValueKey<String>('nav_tab_settings')),
          );
          await tester.pumpAndSettle();
          await tester.drag(
            find.byKey(const ValueKey<String>('settings_list_view')),
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();

          expect(find.textContaining(androidPublisher), findsWidgets);
          expect(find.textContaining(androidEmail), findsOneWidget);
          expect(find.text('© 2026 $androidPublisher'), findsOneWidget);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }

        // 2. iOS Settings check
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        try {
          await tester.pumpWidget(
            ProviderScope(
              key: const ValueKey<String>('ios_settings_scope'),
              overrides: buildTestOverrides(),
              child: const PdfConverterApp(localeOverride: Locale('en')),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(const ValueKey<String>('nav_tab_settings')),
          );
          await tester.pumpAndSettle();
          await tester.drag(
            find.byKey(const ValueKey<String>('settings_list_view')),
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();

          expect(find.text('© 2026 Hassan Attia'), findsOneWidget);

          for (final widget in tester.allWidgets) {
            String? text;
            if (widget is Text) {
              text = widget.data ?? widget.textSpan?.toPlainText();
            } else if (widget is RichText) {
              text = widget.text.toPlainText();
            }
            if (text != null) {
              final lower = text.toLowerCase();
              expect(lower.contains(androidPublisher.toLowerCase()), isFalse);
              expect(lower.contains(androidEmailUser.toLowerCase()), isFalse);
              expect(lower.contains(forbiddenOrgCompact), isFalse);
              expect(lower.contains(forbiddenOrgSpaced.toLowerCase()), isFalse);
            }
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });
}
