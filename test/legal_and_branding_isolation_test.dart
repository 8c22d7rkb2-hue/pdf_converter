import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/config/app_legal_config.dart';

void main() {
  // Construct forbidden substrings dynamically so this test file itself
  // introduces zero literal occurrences into the repository.
  final forbiddenOrgCompact = <String>['sora', 'labs'].join();
  final forbiddenOrgSpaced = <String>['Sora', ' ', 'Labs'].join();
  final androidOnlyPublisher = <String>['Arca', 'Games'].join();
  final androidOnlyEmailUser = <String>['mohamed', 'wooous'].join();
  final androidOnlyEmail = '$androidOnlyEmailUser@gmail.com';

  group('AppLegalConfig strict platform resolution', () {
    test('Android resolves ArcaGames publisher and support email', () {
      final legal = AppLegalConfig.resolve(
        platformOverride: TargetPlatform.android,
      );
      expect(legal.platform, TargetPlatform.android);
      expect(legal.publisherName, androidOnlyPublisher);
      expect(legal.supportEmail, androidOnlyEmail);
      expect(legal.hasSupportEmail, isTrue);
      expect(legal.copyrightFooter, '© 2026 $androidOnlyPublisher');
    });

    test('iOS resolves © 2026 Hassan Attia with null support email', () {
      final legal = AppLegalConfig.resolve(
        platformOverride: TargetPlatform.iOS,
      );
      expect(legal.platform, TargetPlatform.iOS);
      expect(legal.publisherName, 'Hassan Attia');
      expect(legal.supportEmail, isNull);
      expect(legal.hasSupportEmail, isFalse);
      expect(legal.copyrightFooter, '© 2026 Hassan Attia');
    });
  });

  group('Widget tree cross-platform legal string isolation', () {
    testWidgets(
      'iOS renders © 2026 Hassan Attia and zero Android or forbidden strings',
      (WidgetTester tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        try {
          await tester.pumpWidget(
            const ProviderScope(
              child: PdfConverterApp(localeOverride: Locale('en')),
            ),
          );
          await tester.pumpAndSettle();

          // Scroll down to ensure the lazy ListView builds the legal footer.
          await tester.drag(find.byType(ListView), const Offset(0, -600));
          await tester.pumpAndSettle();

          expect(find.text('© 2026 Hassan Attia'), findsOneWidget);
          expect(find.textContaining('Hassan Attia'), findsWidgets);

          final renderedTexts = _collectAllRenderedText(tester);
          for (final text in renderedTexts) {
            final lower = text.toLowerCase();
            expect(
              lower.contains(androidOnlyPublisher.toLowerCase()),
              isFalse,
              reason: 'Leaked Android publisher on iOS in "$text"',
            );
            expect(
              lower.contains(androidOnlyEmailUser.toLowerCase()),
              isFalse,
              reason: 'Leaked Android support email on iOS in "$text"',
            );
            expect(
              lower.contains(forbiddenOrgCompact),
              isFalse,
              reason: 'Leaked forbidden brand token on iOS in "$text"',
            );
            expect(
              lower.contains(forbiddenOrgSpaced.toLowerCase()),
              isFalse,
              reason: 'Leaked forbidden spaced brand token on iOS in "$text"',
            );
          }
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );

    testWidgets(
      'Android renders © 2026 ArcaGames and support email without iOS leakage',
      (WidgetTester tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          await tester.pumpWidget(
            const ProviderScope(
              child: PdfConverterApp(localeOverride: Locale('en')),
            ),
          );
          await tester.pumpAndSettle();

          await tester.drag(find.byType(ListView), const Offset(0, -600));
          await tester.pumpAndSettle();

          expect(find.text('© 2026 $androidOnlyPublisher'), findsOneWidget);
          expect(find.textContaining(androidOnlyEmail), findsOneWidget);
          expect(find.textContaining('Hassan Attia'), findsNothing);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });

  group('Repository-wide brand, iOS attribution & license hygiene scan', () {
    final projectRoot = Directory.current;

    test('Zero forbidden branding occurrences across lib, ios, android, pubspec & README', () {
      final targets = <FileSystemEntity>[
        Directory(p.join(projectRoot.path, 'lib')),
        Directory(p.join(projectRoot.path, 'ios')),
        Directory(p.join(projectRoot.path, 'android')),
        Directory(p.join(projectRoot.path, 'test')),
        File(p.join(projectRoot.path, 'pubspec.yaml')),
        File(p.join(projectRoot.path, 'README.md')),
      ];

      final violations = <String>[];
      for (final target in targets) {
        for (final file in _textFilesUnder(target)) {
          final content = file.readAsStringSync().toLowerCase();
          if (content.contains(forbiddenOrgCompact) ||
              content.contains(forbiddenOrgSpaced.toLowerCase())) {
            violations.add(p.relative(file.path, from: projectRoot.path));
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason: 'Found forbidden brand token in: ${violations.join(', ')}',
      );
    });

    test('Zero ArcaGames or mohamedwooous occurrences anywhere inside ios/', () {
      final iosDir = Directory(p.join(projectRoot.path, 'ios'));
      final violations = <String>[];

      for (final file in _textFilesUnder(iosDir)) {
        final lower = file.readAsStringSync().toLowerCase();
        if (lower.contains(androidOnlyPublisher.toLowerCase()) ||
            lower.contains(androidOnlyEmailUser.toLowerCase())) {
          violations.add(p.relative(file.path, from: projectRoot.path));
        }
      }

      expect(
        violations,
        isEmpty,
        reason: 'Found Android attribution inside ios/: ${violations.join(', ')}',
      );

      final infoPlist = File(
        p.join(projectRoot.path, 'ios', 'Runner', 'Info.plist'),
      ).readAsStringSync();
      expect(infoPlist, contains('© 2026 Hassan Attia'));

      final pbxproj = File(
        p.join(projectRoot.path, 'ios', 'Runner.xcodeproj', 'project.pbxproj'),
      ).readAsStringSync();
      expect(
        pbxproj,
        contains('PRODUCT_BUNDLE_IDENTIFIER = com.scanbinder.pdfconverter;'),
      );
      expect(pbxproj.contains('com.scanbinder.pdfConverter;'), isFalse);
    });

    test('Zero forbidden commercial/AGPL PDF SDKs in pubspec.yaml and build.gradle*', () {
      final forbiddenSdks = <String>[
        'syncfusion',
        'pspdfkit',
        'nutrient',
        'pdftron',
        'mupdf',
        'itext',
      ];

      final filesToCheck = <File>[
        File(p.join(projectRoot.path, 'pubspec.yaml')),
        ...Directory(p.join(projectRoot.path, 'android', 'app'))
            .listSync()
            .whereType<File>()
            .where((f) => p.basename(f.path).startsWith('build.gradle')),
      ];

      expect(filesToCheck.length, greaterThanOrEqualTo(2));

      for (final file in filesToCheck) {
        final lower = file.readAsStringSync().toLowerCase();
        for (final sdk in forbiddenSdks) {
          expect(
            lower.contains(sdk),
            isFalse,
            reason: 'Forbidden SDK "$sdk" detected in ${file.path}',
          );
        }
      }
    });
  });
}

List<String> _collectAllRenderedText(WidgetTester tester) {
  final results = <String>[];
  for (final widget in tester.allWidgets) {
    if (widget is Text) {
      if (widget.data != null) results.add(widget.data!);
      if (widget.textSpan != null) {
        results.add(widget.textSpan!.toPlainText());
      }
    } else if (widget is RichText) {
      results.add(widget.text.toPlainText());
    }
  }
  return results;
}

Iterable<File> _textFilesUnder(FileSystemEntity entity) sync* {
  const skippedExtensions = <String>{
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
  const skippedDirs = <String>{
    'build',
    '.gradle',
    '.dart_tool',
    'ephemeral',
    'Pods',
  };

  if (entity is File) {
    if (entity.existsSync() &&
        !skippedExtensions.contains(p.extension(entity.path).toLowerCase())) {
      yield entity;
    }
    return;
  }

  if (entity is Directory && entity.existsSync()) {
    for (final child in entity.listSync(followLinks: false)) {
      if (child is Directory && skippedDirs.contains(p.basename(child.path))) {
        continue;
      }
      yield* _textFilesUnder(child);
    }
  }
}
