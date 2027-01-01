import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/ads/ad_coordinator.dart';
import 'package:pdf_converter/core/config/app_legal_config.dart';
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/review/peak_joy_review_service.dart';
import 'package:pdf_converter/core/settings/app_preferences_controller.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/compressor/presentation/pdf_compressor_screen.dart';
import 'package:pdf_converter/features/home/presentation/bento_home_hub_screen.dart';
import 'package:pdf_converter/features/legal/legal_document_screen.dart';
import 'package:pdf_converter/features/legal/privacy_policy_constants.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/library/presentation/document_library_screen.dart';
import 'package:pdf_converter/features/merge_split/presentation/merge_split_studio_screen.dart';
import 'package:pdf_converter/features/monetization/application/pro_entitlement_controller.dart';
import 'package:pdf_converter/features/monetization/data/billing_gateway.dart';
import 'package:pdf_converter/features/monetization/presentation/pro_paywall_screen.dart';
import 'package:pdf_converter/features/password_lock/presentation/pdf_password_studio_screen.dart';
import 'package:pdf_converter/features/pdf_to_images/presentation/pdf_to_images_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'package:pdf_converter/features/settings/presentation/settings_screen.dart';
import 'package:pdf_converter/features/shared/export_celebration/export_celebration_screen.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/sign_hanko_studio_screen.dart';
import 'package:pdf_converter/features/vault/presentation/vault_shell_screen.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final List<int> _tinyPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
);

void main() {
  sqfliteFfiInit();

  // Construct forbidden tokens dynamically so this file introduces 0 literal occurrences.
  final forbiddenCompact = <String>['sora', 'labs'].join();
  final forbiddenSpaced = <String>['Sora', ' ', 'Labs'].join();
  final androidPublisher = <String>['Arca', 'Games'].join();
  final androidEmailUser = <String>['mohamed', 'wooous'].join();
  final androidEmail = '$androidEmailUser@gmail.com';
  final bannerAdClassToken = <String>['Banner', 'Ad'].join();
  final adWidgetClassToken = <String>['Ad', 'Widget'].join();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  late File samplePngFile;
  int containerSeq = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PersistentOnboardingNotifier.prefsKey: true,
    });
    tempDir = await Directory.systemTemp.createTemp('phase7_all_locales_audit_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native')),
    );
    samplePngFile = File(p.join(tempDir.path, 'page1.png'))
      ..writeAsBytesSync(_tinyPngBytes);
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

  ProviderContainer buildContainer({
    TargetPlatform? platformOverride,
    bool isPro = false,
  }) {
    containerSeq += 1;
    final fakeBilling = FakeBillingGateway();
    return ProviderContainer(
      overrides: <Override>[
        if (platformOverride != null)
          targetPlatformOverrideProvider.overrideWithValue(platformOverride),
        nativePdfPlatformProvider.overrideWithValue(mockNative),
        billingGatewayProvider.overrideWithValue(fakeBilling),
        adMobGatewayProvider.overrideWithValue(MockAdMobGateway()),
        inAppReviewGatewayProvider.overrideWithValue(
          MockInAppReviewGateway(available: false),
        ),
        proEntitlementStateProvider.overrideWith((ref) => isPro),
        initialOnboardingCompletedProvider.overrideWithValue(true),
        libraryDatabaseFactoryOverrideProvider.overrideWith(
          (ref) => createDatabaseFactoryFfi(noIsolate: true),
        ),
        libraryDatabasePathOverrideProvider
            .overrideWithValue(inMemoryDatabasePath),
        libraryManagedDirectoryOverrideProvider.overrideWithValue(
          Directory(p.join(tempDir.path, 'managed_$containerSeq')),
        ),
      ],
    );
  }

  group('All 14 Supported Locales Narrow 360x800 & 1.1x Overflow Stress Suite', () {
    testWidgets(
      'Pumps every Studio, Library, Vault, Settings, Paywall, Legal & Celebration screen across all 14 locales at 360x800 @ 1.1x with 0 overflows',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = buildContainer(isPro: false);
        addTearDown(container.dispose);

        late PdfDocumentRecord seededDoc;
        await tester.runAsync(() async {
          final pdfFile = await mockNative.seedSamplePdf(
            fileName: 'stress_seed.pdf',
            pageCount: 3,
          );
          seededDoc = await container
              .read(documentLibraryRepositoryProvider)
              .registerGeneratedPdf(
                filePath: pdfFile.path,
                title: 'Stress_Audit_2026',
                sourceTool: DocumentSourceTool.compressed,
                pageCount: 3,
                fileSizeBytes: 1420000,
                isEncrypted: false,
              );
        });

        final layoutErrors = <String>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails details) {
          layoutErrors.add(details.exceptionAsString());
        };

        try {
          for (final locale in PdfConverterApp.coreLocales) {
            final screens = <String, Widget>{
              'BentoHomeHubScreen': BentoHomeHubScreen(
                onNavigateToLibraryTab: () {},
              ),
              'DocumentLibraryScreen': const DocumentLibraryScreen(),
              'VaultShellScreen': const VaultShellScreen(),
              'SettingsScreen': const SettingsScreen(),
              'ProPaywallScreen': const ProPaywallScreen(
                triggerReason: QuotaBlockReason.proPortalTierRequired,
              ),
              'PrivacyPolicy': const LegalDocumentScreen(
                documentType: LegalDocumentType.privacyPolicy,
              ),
              'TermsOfUse': const LegalDocumentScreen(
                documentType: LegalDocumentType.termsOfUse,
              ),
              'ScanToPdfStudioScreen': ScanToPdfStudioScreen(
                initialImagePaths: <String>[samplePngFile.path],
              ),
              'PdfCompressorScreen': PdfCompressorScreen(
                initialDocument: seededDoc,
              ),
              'MergeSplitStudioScreen': MergeSplitStudioScreen(
                initialDocument: seededDoc,
              ),
              'PdfToImagesScreen': PdfToImagesScreen(
                initialDocument: seededDoc,
              ),
              'SignAndHankoStudioScreen': SignAndHankoStudioScreen(
                initialDocument: seededDoc,
              ),
              'PdfPasswordStudioScreen': PdfPasswordStudioScreen(
                initialDocument: seededDoc,
              ),
              'ExportCelebrationScreen': ExportCelebrationScreen(
                exportedDocument: seededDoc,
                operationBadgeLabel: 'Compress PDF',
                beforeSizeBytes: 6400000,
              ),
            };

            for (final entry in screens.entries) {
              await tester.pumpWidget(
                UncontrolledProviderScope(
                  container: container,
                  child: MediaQuery(
                    data: const MediaQueryData(
                      size: Size(360, 800),
                      textScaler: TextScaler.linear(1.1),
                    ),
                    child: MaterialApp(
                      locale: locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates:
                          const <LocalizationsDelegate<dynamic>>[
                        AppLocalizations.delegate,
                        ...GlobalMaterialLocalizations.delegates,
                      ],
                      theme: AppTheme.light(locale),
                      home: Scaffold(body: entry.value),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();

              if (locale.languageCode == 'ar' &&
                  entry.key == 'ProPaywallScreen') {
                final ctx = tester.element(find.byType(ProPaywallScreen));
                expect(Directionality.of(ctx), TextDirection.rtl);
                final theme = Theme.of(ctx);
                expect(
                  theme.textTheme.bodyMedium?.fontFamily,
                  'IBMPlexSansArabic',
                );
                expect(theme.textTheme.bodyMedium?.letterSpacing, 0.0);
                expect(
                  theme.textTheme.bodyMedium?.fontStyle,
                  isNot(FontStyle.italic),
                );
              }
            }
          }
        } finally {
          FlutterError.onError = previousOnError;
        }

        expect(
          layoutErrors,
          isEmpty,
          reason: 'Overflow/layout errors detected: ${layoutErrors.join(' | ')}',
        );
      },
    );
  });

  group('Platform Legal Isolation Across All 14 Locales & Repository Hygiene', () {
    testWidgets(
      'Settings, Paywall & Legal screens isolate Android vs iOS attribution strictly across all 14 locales',
      (WidgetTester tester) async {
        for (final platform in <TargetPlatform>[
          TargetPlatform.android,
          TargetPlatform.iOS,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          final container = buildContainer(platformOverride: platform);

          try {
            for (final locale in PdfConverterApp.coreLocales) {
              for (final widget in <Widget>[
                const Scaffold(body: SettingsScreen()),
                const ProPaywallScreen(),
                const LegalDocumentScreen(
                  documentType: LegalDocumentType.privacyPolicy,
                ),
                const LegalDocumentScreen(
                  documentType: LegalDocumentType.termsOfUse,
                ),
              ]) {
                await tester.pumpWidget(
                  UncontrolledProviderScope(
                    container: container,
                    child: MaterialApp(
                      locale: locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates:
                          const <LocalizationsDelegate<dynamic>>[
                        AppLocalizations.delegate,
                        ...GlobalMaterialLocalizations.delegates,
                      ],
                      theme: AppTheme.light(locale),
                      home: widget,
                    ),
                  ),
                );
                await tester.pumpAndSettle();

                // Scroll to bottom so lazy ListView builds attribution cards
                final scrollables = find.byType(Scrollable);
                if (scrollables.evaluate().isNotEmpty) {
                  await tester.drag(scrollables.first, const Offset(0, -1200));
                  await tester.pumpAndSettle();
                }

                final allText = _collectRenderedText(tester).join('\n');
                final lower = allText.toLowerCase();

                expect(lower.contains(forbiddenCompact), isFalse);
                expect(lower.contains(forbiddenSpaced.toLowerCase()), isFalse);

                if (platform == TargetPlatform.android) {
                  expect(
                    allText.contains(androidPublisher),
                    isTrue,
                    reason:
                        'Missing Android publisher on ${widget.runtimeType} (${locale.languageCode})',
                  );
                  if (widget is! ProPaywallScreen) {
                    expect(
                      allText.contains(androidEmail),
                      isTrue,
                      reason:
                          'Missing Android support email on ${widget.runtimeType} (${locale.languageCode})',
                    );
                  }
                } else {
                  expect(
                    allText.contains('© 2026 Hassan Attia'),
                    isTrue,
                    reason:
                        'Missing © 2026 Hassan Attia on iOS ${widget.runtimeType} (${locale.languageCode})',
                  );
                  expect(
                    lower.contains(androidPublisher.toLowerCase()),
                    isFalse,
                    reason:
                        'Leaked Android publisher on iOS ${widget.runtimeType} (${locale.languageCode})',
                  );
                  expect(
                    lower.contains(androidEmailUser.toLowerCase()),
                    isFalse,
                    reason:
                        'Leaked Android email on iOS ${widget.runtimeType} (${locale.languageCode})',
                  );
                }
              }
            }
          } finally {
            container.dispose();
            debugDefaultTargetPlatformOverride = null;
          }
        }
      },
    );

    test(
      'Repository scan verifies 14 locales, zero BannerAd/AdWidget, zero forbidden branding, clean ios/, and valid codemagic.yaml',
      () {
        final root = Directory.current;

        // 1. Supported locales == 14 Core Locales (including en, ja, de, ar + 10 added locales)
        final codes = AppLocalizations.supportedLocales
            .map((l) => l.languageCode)
            .toSet();
        expect(AppLocalizations.supportedLocales.length, 14);
        expect(
          codes,
          containsAll(<String>[
            'en',
            'ja',
            'de',
            'ar',
            'es',
            'fr',
            'pt',
            'ko',
            'it',
            'zh',
            'tr',
            'nl',
            'id',
            'pl',
          ]),
        );

        // 2. Zero BannerAd or AdWidget usage anywhere in lib/
        final libDir = Directory(p.join(root.path, 'lib'));
        for (final file in _textFiles(libDir)) {
          final content = file.readAsStringSync();
          expect(
            content.contains(bannerAdClassToken),
            isFalse,
            reason: 'Found forbidden Banner ad usage in ${file.path}',
          );
          expect(
            content.contains(adWidgetClassToken),
            isFalse,
            reason: 'Found forbidden Ad widget usage in ${file.path}',
          );
        }

        // 3. Zero forbidden org tokens anywhere including codemagic.yaml
        final codemagicFile = File(p.join(root.path, 'codemagic.yaml'));
        expect(codemagicFile.existsSync(), isTrue);
        final codemagicText = codemagicFile.readAsStringSync();
        expect(codemagicText.contains('android-production-aab'), isTrue);
        expect(codemagicText.contains('ios-production-ipa'), isTrue);
        expect(codemagicText.contains('com.scanbinder.pdfconverter'), isTrue);
        expect(codemagicText.contains('dart analyze'), isTrue);
        expect(codemagicText.contains('flutter test'), isTrue);

        for (final entity in <FileSystemEntity>[
          libDir,
          Directory(p.join(root.path, 'android')),
          Directory(p.join(root.path, 'ios')),
          File(p.join(root.path, 'pubspec.yaml')),
          codemagicFile,
        ]) {
          for (final file in _textFiles(entity)) {
            final lower = file.readAsStringSync().toLowerCase();
            expect(
              lower.contains(forbiddenCompact) ||
                  lower.contains(forbiddenSpaced.toLowerCase()),
              isFalse,
              reason: 'Found forbidden brand token in ${file.path}',
            );
          }
        }

        // 4. Zero Android attribution inside ios/
        for (final file in _textFiles(Directory(p.join(root.path, 'ios')))) {
          final lower = file.readAsStringSync().toLowerCase();
          expect(
            lower.contains(androidPublisher.toLowerCase()) ||
                lower.contains(androidEmailUser.toLowerCase()),
            isFalse,
            reason: 'Leaked Android attribution in ${file.path}',
          );
        }
      },
    );
  });
}

List<String> _collectRenderedText(WidgetTester tester) {
  final out = <String>[];
  for (final widget in tester.allWidgets) {
    if (widget is Text) {
      if (widget.data != null) out.add(widget.data!);
      if (widget.textSpan != null) out.add(widget.textSpan!.toPlainText());
    } else if (widget is RichText) {
      out.add(widget.text.toPlainText());
    }
  }
  return out;
}

Iterable<File> _textFiles(FileSystemEntity entity) sync* {
  const skipExt = <String>{
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.gif',
    '.ico',
    '.ttf',
    '.otf',
    '.jar',
    '.jks',
    '.keystore',
    '.zip',
  };
  const skipDirs = <String>{'build', '.gradle', '.dart_tool', 'ephemeral', 'Pods'};

  if (entity is File) {
    if (entity.existsSync() &&
        !skipExt.contains(p.extension(entity.path).toLowerCase())) {
      yield entity;
    }
    return;
  }
  if (entity is Directory && entity.existsSync()) {
    for (final child in entity.listSync(followLinks: false)) {
      if (child is Directory && skipDirs.contains(p.basename(child.path))) {
        continue;
      }
      yield* _textFiles(child);
    }
  }
}
