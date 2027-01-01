import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';

void main() {
  final root = Directory.current.path;

  final dartBridgeFile = File(
    p.join(root, 'lib', 'core', 'native', 'method_channel_native_pdf.dart'),
  );
  final swiftPluginFile = File(
    p.join(root, 'ios', 'Runner', 'NativePdfPlugin.swift'),
  );
  final swiftAppDelegateFile = File(
    p.join(root, 'ios', 'Runner', 'AppDelegate.swift'),
  );
  final xcodePbxprojFile = File(
    p.join(root, 'ios', 'Runner.xcodeproj', 'project.pbxproj'),
  );
  final kotlinPluginFile = File(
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
      'NativePdfPlugin.kt',
    ),
  );
  final kotlinMainActivityFile = File(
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
  );

  const requiredMethods = <String>[
    'scanDocumentsWithCamera',
    'inspectPdf',
    'renderPageThumbnail',
    'imagesToPdf',
    'compressPdf',
    'mergePdfs',
    'organizePdf',
    'pdfToImages',
    'burnInOverlays',
    'lockPdfWithPassword',
    'unlockPdfWithPassword',
  ];

  const requiredErrorCodes = <String>[
    NativePdfException.invalidArgs,
    NativePdfException.fileNotFound,
    NativePdfException.passwordRequired,
    NativePdfException.invalidPassword,
    NativePdfException.corruptPdf,
    NativePdfException.scannerUnavailable,
    NativePdfException.cancelled,
    NativePdfException.ioError,
  ];

  group('Phase 2 Native Swift & Kotlin Engine Source Integrity', () {
    test('All native source & Xcode project files exist on disk', () {
      expect(dartBridgeFile.existsSync(), isTrue);
      expect(swiftPluginFile.existsSync(), isTrue);
      expect(swiftAppDelegateFile.existsSync(), isTrue);
      expect(xcodePbxprojFile.existsSync(), isTrue);
      expect(kotlinPluginFile.existsSync(), isTrue);
      expect(kotlinMainActivityFile.existsSync(), isTrue);
    });

    test('All 11 method names and both channel identifiers align across Dart, Swift & Kotlin', () {
      final dartSrc = dartBridgeFile.readAsStringSync();
      final swiftSrc = swiftPluginFile.readAsStringSync();
      final kotlinSrc = kotlinPluginFile.readAsStringSync();

      expect(swiftSrc, contains(NativePdfChannels.method));
      expect(swiftSrc, contains(NativePdfChannels.progress));
      expect(kotlinSrc, contains(NativePdfChannels.method));
      expect(kotlinSrc, contains(NativePdfChannels.progress));

      for (final method in requiredMethods) {
        expect(
          dartSrc,
          contains("'$method'"),
          reason: 'MethodChannelNativePdf missing "$method"',
        );
        expect(
          swiftSrc,
          contains('"$method"'),
          reason: 'NativePdfPlugin.swift missing "$method"',
        );
        expect(
          kotlinSrc,
          contains('"$method"'),
          reason: 'NativePdfPlugin.kt missing "$method"',
        );
      }

      for (final errorCode in requiredErrorCodes) {
        expect(
          swiftSrc,
          contains('"$errorCode"'),
          reason: 'NativePdfPlugin.swift missing error code "$errorCode"',
        );
        expect(
          kotlinSrc,
          contains('"$errorCode"'),
          reason: 'NativePdfPlugin.kt missing error code "$errorCode"',
        );
      }
    });

    test('iOS AppDelegate & project.pbxproj properly register NativePdfPlugin.swift', () {
      final appDelegateSrc = swiftAppDelegateFile.readAsStringSync();
      final pbxprojSrc = xcodePbxprojFile.readAsStringSync();

      expect(appDelegateSrc, contains('NativePdfPlugin.register'));

      // Verify PBXBuildFile, PBXFileReference, Runner group, and Sources build phase entries
      expect(
        pbxprojSrc,
        contains('NativePdfPlugin.swift in Sources */ = {isa = PBXBuildFile;'),
      );
      expect(
        pbxprojSrc,
        contains(
          'NativePdfPlugin.swift */ = {isa = PBXFileReference;',
        ),
      );

      final uuidMatches = RegExp(
        r'([0-9A-F]{24}) /\* NativePdfPlugin\.swift( in Sources)? \*/',
      ).allMatches(pbxprojSrc);
      // Should appear in PBXBuildFile, PBXFileReference, PBXGroup children, and PBXSourcesBuildPhase files (>= 4 occurrences)
      expect(uuidMatches.length, greaterThanOrEqualTo(4));
    });

    test('Android MainActivity & NativePdfPlugin enforce background IO, PdfBox init, and zero stubs', () {
      final mainActivitySrc = kotlinMainActivityFile.readAsStringSync();
      final kotlinSrc = kotlinPluginFile.readAsStringSync();
      final swiftSrc = swiftPluginFile.readAsStringSync();

      expect(mainActivitySrc, contains('FlutterFragmentActivity'));
      expect(mainActivitySrc, contains('NativePdfPlugin()'));
      expect(kotlinSrc, contains('PDFBoxResourceLoader.init'));
      expect(kotlinSrc, contains('Dispatchers.IO'));
      expect(kotlinSrc, contains('JPEGFactory.createFromStream'));
      expect(kotlinSrc, contains('LosslessFactory.createFromImage'));
      expect(kotlinSrc, contains('setPolyToPoly'));
      expect(kotlinSrc, contains('GmsDocumentScanning'));

      expect(swiftSrc, contains('DispatchQueue.global(qos: .userInitiated)'));
      expect(swiftSrc, contains('VNDocumentCameraViewController'));
      expect(swiftSrc, contains('CIPerspectiveCorrection'));
      expect(swiftSrc, contains('PDFDocumentWriteOption.userPasswordOption'));

      final stubPatterns = <String>[
        'TODO(',
        'FlutterMethodNotImplemented',
        'notImplemented()',
        'UnimplementedError',
      ];
      for (final stub in stubPatterns) {
        expect(
          swiftSrc.contains(stub),
          isFalse,
          reason: 'Stub "$stub" found in NativePdfPlugin.swift',
        );
        expect(
          kotlinSrc.contains(stub),
          isFalse,
          reason: 'Stub "$stub" found in NativePdfPlugin.kt',
        );
      }
    });

    test('Zero forbidden branding or cross-platform attribution leakage in new native files', () {
      final forbiddenOrgCompact = <String>['sora', 'labs'].join();
      final forbiddenOrgSpaced = <String>['Sora', ' ', 'Labs'].join();
      final androidPublisher = <String>['Arca', 'Games'].join().toLowerCase();
      final androidEmailUser =
          <String>['mohamed', 'wooous'].join().toLowerCase();

      for (final file in <File>[
        swiftPluginFile,
        swiftAppDelegateFile,
        kotlinPluginFile,
        kotlinMainActivityFile,
      ]) {
        final lower = file.readAsStringSync().toLowerCase();
        expect(lower.contains(forbiddenOrgCompact), isFalse);
        expect(lower.contains(forbiddenOrgSpaced.toLowerCase()), isFalse);
      }

      for (final iosFile in <File>[
        swiftPluginFile,
        swiftAppDelegateFile,
        xcodePbxprojFile,
      ]) {
        final lower = iosFile.readAsStringSync().toLowerCase();
        expect(lower.contains(androidPublisher), isFalse);
        expect(lower.contains(androidEmailUser), isFalse);
      }
    });
  });
}
