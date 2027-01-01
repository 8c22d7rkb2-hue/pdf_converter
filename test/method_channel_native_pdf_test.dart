import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_converter/core/native/method_channel_native_pdf.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methodChannel = MethodChannel(NativePdfChannels.method);
  const progressMethodChannel = MethodChannel(NativePdfChannels.progress);
  const standardCodec = StandardMethodCodec();

  late MethodChannelNativePdf bridge;
  final recordedCalls = <MethodCall>[];

  setUp(() {
    recordedCalls.clear();
    bridge = MethodChannelNativePdf();
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(methodChannel, null);
    messenger.setMockMethodCallHandler(progressMethodChannel, null);
  });

  group('MethodChannelNativePdf full 11-operation wire protocol', () {
    test('1. scanDocumentsWithCamera serializes maxPages and parses path list', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <Object?>['/tmp/scans/p1.jpg', '/tmp/scans/p2.jpg'];
      });

      final paths = await bridge.scanDocumentsWithCamera(maxPages: 12);
      expect(paths, equals(<String>['/tmp/scans/p1.jpg', '/tmp/scans/p2.jpg']));
      expect(recordedCalls.single.method, 'scanDocumentsWithCamera');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object>{'maxPages': 12}),
      );

      await expectLater(
        () => bridge.scanDocumentsWithCamera(maxPages: 0),
        throwsA(
          isA<NativePdfException>().having(
            (e) => e.code,
            'code',
            NativePdfException.invalidArgs,
          ),
        ),
      );
    });

    test('2. inspectPdf sends path & password and deserializes PdfDocumentInfo', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'path': '/docs/invoice.pdf',
          'pageCount': 6,
          'fileSizeBytes': 842100,
          'isEncrypted': true,
          'firstPageWidthPt': 595.28,
          'firstPageHeightPt': 841.89,
        };
      });

      final info = await bridge.inspectPdf(
        '/docs/invoice.pdf',
        password: 'reiwa-secret',
      );
      expect(recordedCalls.single.method, 'inspectPdf');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object?>{
          'path': '/docs/invoice.pdf',
          'password': 'reiwa-secret',
        }),
      );
      expect(info.path, '/docs/invoice.pdf');
      expect(info.pageCount, 6);
      expect(info.fileSizeBytes, 842100);
      expect(info.isEncrypted, isTrue);
      expect(info.firstPageWidthPt, closeTo(595.28, 0.001));
      expect(info.firstPageHeightPt, closeTo(841.89, 0.001));
    });

    test('3. renderPageThumbnail sends pageIndex/widthPx/password and returns PNG Uint8List', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return MockNativePdfPlatform.deterministic1x1PngBytes;
      });

      final png = await bridge.renderPageThumbnail(
        path: '/docs/invoice.pdf',
        pageIndex: 2,
        widthPx: 480,
        password: 'pw',
      );
      expect(recordedCalls.single.method, 'renderPageThumbnail');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object?>{
          'path': '/docs/invoice.pdf',
          'pageIndex': 2,
          'widthPx': 480,
          'password': 'pw',
        }),
      );
      expect(png.sublist(0, 4), equals(<int>[0x89, 0x50, 0x4E, 0x47]));
    });

    test('4. imagesToPdf serializes cropQuadNormalized, filter, rotation, paperSize & marginPt', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'path': '/exports/scan_letter.pdf',
          'pageCount': 2,
          'fileSizeBytes': 512000,
          'isEncrypted': false,
          'firstPageWidthPt': 612.0,
          'firstPageHeightPt': 792.0,
        };
      });

      const customQuad = <NormalizedPoint>[
        NormalizedPoint(0.05, 0.08),
        NormalizedPoint(0.95, 0.06),
        NormalizedPoint(0.96, 0.94),
        NormalizedPoint(0.04, 0.92),
      ];

      final doc = await bridge.imagesToPdf(
        const ImagesToPdfRequest(
          pages: <SourceImagePageSpec>[
            SourceImagePageSpec(
              sourcePath: '/tmp/img1.heic',
              filter: ScanFilterMode.crispBw,
              rotationQuarterTurns: 5, // normalizes to 1 (90 deg CW)
              cropQuadNormalized: customQuad,
            ),
            SourceImagePageSpec(
              sourcePath: '/tmp/img2.jpg',
              filter: ScanFilterMode.magicContrast,
            ),
          ],
          paperSize: PdfPaperSize.usLetter,
          marginPreset: PageMarginPreset.standard,
          outputFileName: 'scan_letter.pdf',
        ),
      );

      expect(recordedCalls.single.method, 'imagesToPdf');
      final args = Map<String, Object?>.from(
        recordedCalls.single.arguments as Map<Object?, Object?>,
      );
      expect(args['paperSize'], 'usLetter');
      expect(args['marginPreset'], 'standard');
      expect(args['marginPt'], 36.0);
      expect(args['outputFileName'], 'scan_letter.pdf');

      final pages = args['pages']! as List<Object?>;
      expect(pages.length, 2);
      final firstPage = Map<String, Object?>.from(
        pages.first! as Map<Object?, Object?>,
      );
      expect(firstPage['sourcePath'], '/tmp/img1.heic');
      expect(firstPage['filter'], 'crispBw');
      expect(firstPage['rotationQuarterTurns'], 1);
      final quadList = firstPage['cropQuadNormalized']! as List<Object?>;
      expect(quadList.length, 4);
      expect(
        quadList.first,
        equals(<String, Object>{'x': 0.05, 'y': 0.08}),
      );

      expect(doc.pageCount, 2);
      expect(doc.firstPageWidthPt, 612.0);
    });

    test('5. compressPdf serializes tier & targetDpi and computes savedPercentage', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'outputPath': '/exports/portal_ready.pdf',
          'beforeBytes': 5000000,
          'afterBytes': 1250000,
          'pageCount': 8,
        };
      });

      final res = await bridge.compressPdf(
        const CompressPdfRequest(
          inputPath: '/docs/resume_portfolio.pdf',
          tier: CompressionTier.balanced140DpiPortal,
          outputFileName: 'portal_ready.pdf',
        ),
      );

      expect(recordedCalls.single.method, 'compressPdf');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object>{
          'inputPath': '/docs/resume_portfolio.pdf',
          'tier': 'balanced140DpiPortal',
          'targetDpi': 140,
          'outputFileName': 'portal_ready.pdf',
        }),
      );
      expect(res.outputPath, '/exports/portal_ready.pdf');
      expect(res.savedBytes, 3750000);
      expect(res.savedPercentage, closeTo(75.0, 0.001));
      expect(res.pageCount, 8);
    });

    test('6. mergePdfs serializes ordered inputPaths and returns merged PdfDocumentInfo', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'path': '/exports/combined.pdf',
          'pageCount': 11,
          'fileSizeBytes': 1940000,
          'isEncrypted': false,
          'firstPageWidthPt': 595.28,
          'firstPageHeightPt': 841.89,
        };
      });

      final merged = await bridge.mergePdfs(
        const MergePdfsRequest(
          inputPaths: <String>['/docs/a.pdf', '/docs/b.pdf', '/docs/c.pdf'],
          outputFileName: 'combined.pdf',
        ),
      );

      expect(recordedCalls.single.method, 'mergePdfs');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object>{
          'inputPaths': <String>['/docs/a.pdf', '/docs/b.pdf', '/docs/c.pdf'],
          'outputFileName': 'combined.pdf',
        }),
      );
      expect(merged.pageCount, 11);
    });

    test('7. organizePdf serializes keptPages with normalized clockwise rotationDegrees', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'path': '/exports/reordered.pdf',
          'pageCount': 2,
          'fileSizeBytes': 410000,
          'isEncrypted': false,
          'firstPageWidthPt': 841.89,
          'firstPageHeightPt': 595.28,
        };
      });

      final organized = await bridge.organizePdf(
        const OrganizePdfRequest(
          inputPath: '/docs/source.pdf',
          keptPages: <PageManipulationSpec>[
            PageManipulationSpec(sourcePageIndex: 4, rotationDegrees: -90),
            PageManipulationSpec(sourcePageIndex: 1, rotationDegrees: 180),
          ],
          outputFileName: 'reordered.pdf',
        ),
      );

      expect(recordedCalls.single.method, 'organizePdf');
      final args = Map<String, Object?>.from(
        recordedCalls.single.arguments as Map<Object?, Object?>,
      );
      final kept = args['keptPages']! as List<Object?>;
      expect(
        kept[0],
        equals(<String, Object>{
          'sourcePageIndex': 4,
          'rotationDegrees': 270,
        }),
      );
      expect(
        kept[1],
        equals(<String, Object>{
          'sourcePageIndex': 1,
          'rotationDegrees': 180,
        }),
      );
      expect(organized.pageCount, 2);
    });

    test('8. pdfToImages serializes dpi, dpiValue, format & pageIndices', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'imagePaths': <String>[
            '/exports/images/page_001_300dpi.png',
            '/exports/images/page_004_300dpi.png',
          ],
        };
      });

      final images = await bridge.pdfToImages(
        const PdfToImagesRequest(
          inputPath: '/docs/brochure.pdf',
          dpi: ExportImageDpi.dpi300,
          format: ExportImageFormat.png,
          pageIndices: <int>[0, 3],
        ),
      );

      expect(recordedCalls.single.method, 'pdfToImages');
      expect(
        recordedCalls.single.arguments,
        equals(<String, Object?>{
          'inputPath': '/docs/brochure.pdf',
          'dpi': 'dpi300',
          'dpiValue': 300,
          'format': 'png',
          'pageIndices': <int>[0, 3],
        }),
      );
      expect(images.imagePaths.length, 2);
    });

    test('9. burnInOverlays transmits Uint8List pngBytes and normalized coordinates', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        return <String, Object>{
          'path': '/exports/stamped_hanko.pdf',
          'pageCount': 3,
          'fileSizeBytes': 620000,
          'isEncrypted': false,
          'firstPageWidthPt': 595.28,
          'firstPageHeightPt': 841.89,
        };
      });

      final hankoPng = MockNativePdfPlatform.deterministic1x1PngBytes;
      final stamped = await bridge.burnInOverlays(
        BurnInOverlaysRequest(
          inputPath: '/docs/estimate.pdf',
          overlays: <PdfOverlayStampSpec>[
            PdfOverlayStampSpec(
              pageIndex: 0,
              normalizedLeft: 0.74,
              normalizedTop: 0.18,
              normalizedWidth: 0.12,
              normalizedHeight: 0.085,
              pngBytes: hankoPng,
              rotationDegrees: -3.5,
            ),
          ],
          outputFileName: 'stamped_hanko.pdf',
        ),
      );

      expect(recordedCalls.single.method, 'burnInOverlays');
      final args = Map<String, Object?>.from(
        recordedCalls.single.arguments as Map<Object?, Object?>,
      );
      final overlays = args['overlays']! as List<Object?>;
      final firstStamp = Map<String, Object?>.from(
        overlays.single! as Map<Object?, Object?>,
      );
      expect(firstStamp['pageIndex'], 0);
      expect(firstStamp['normalizedLeft'], 0.74);
      expect(firstStamp['normalizedTop'], 0.18);
      expect(firstStamp['normalizedWidth'], 0.12);
      expect(firstStamp['normalizedHeight'], 0.085);
      expect(firstStamp['rotationDegrees'], -3.5);
      expect(firstStamp['pngBytes'], isA<Uint8List>());
      expect(firstStamp['pngBytes'], equals(hankoPng));
      expect(stamped.path, '/exports/stamped_hanko.pdf');
    });

    test('10 & 11. lockPdfWithPassword and unlockPdfWithPassword serialize credentials cleanly', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
        recordedCalls.add(call);
        final isLock = call.method == 'lockPdfWithPassword';
        return <String, Object>{
          'path': isLock ? '/exports/locked.pdf' : '/exports/unlocked.pdf',
          'pageCount': 4,
          'fileSizeBytes': 480000,
          'isEncrypted': isLock,
          'firstPageWidthPt': 595.28,
          'firstPageHeightPt': 841.89,
        };
      });

      final locked = await bridge.lockPdfWithPassword(
        const PasswordProtectRequest(
          inputPath: '/docs/raw.pdf',
          userPassword: 'user-secret',
          outputFileName: 'locked.pdf',
        ),
      );
      expect(locked.isEncrypted, isTrue);
      expect(recordedCalls.first.method, 'lockPdfWithPassword');
      expect(
        recordedCalls.first.arguments,
        equals(<String, Object>{
          'inputPath': '/docs/raw.pdf',
          'userPassword': 'user-secret',
          'ownerPassword': 'user-secret',
          'outputFileName': 'locked.pdf',
        }),
      );

      final unlocked = await bridge.unlockPdfWithPassword(
        const UnlockPdfRequest(
          inputPath: '/exports/locked.pdf',
          password: 'user-secret',
          outputFileName: 'unlocked.pdf',
        ),
      );
      expect(unlocked.isEncrypted, isFalse);
      expect(recordedCalls.last.method, 'unlockPdfWithPassword');
      expect(
        recordedCalls.last.arguments,
        equals(<String, Object>{
          'inputPath': '/exports/locked.pdf',
          'password': 'user-secret',
          'outputFileName': 'unlocked.pdf',
        }),
      );
    });
  });

  group('Standardized NativePdfException error mapping & EventChannel progress', () {
    test('Translates all 8 standardized PlatformException codes into NativePdfException', () async {
      const errorCodes = <String>[
        NativePdfException.invalidArgs,
        NativePdfException.fileNotFound,
        NativePdfException.passwordRequired,
        NativePdfException.invalidPassword,
        NativePdfException.corruptPdf,
        NativePdfException.scannerUnavailable,
        NativePdfException.cancelled,
        NativePdfException.ioError,
      ];

      for (final code in errorCodes) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(methodChannel, (call) async {
          throw PlatformException(
            code: code,
            message: 'Simulated failure for $code',
          );
        });

        await expectLater(
          () => bridge.inspectPdf('/docs/test.pdf'),
          throwsA(
            isA<NativePdfException>()
                .having((e) => e.code, 'code', code)
                .having((e) => e.message, 'message', contains(code)),
          ),
        );
      }
    });

    test('operationProgressStream receives EventChannel progress and clamps to [0.0, 1.0]', () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      messenger.setMockMethodCallHandler(progressMethodChannel, (call) async {
        expect(call.method, anyOf('listen', 'cancel'));
        return null;
      });

      final received = <double>[];
      final sub = bridge.operationProgressStream.listen(received.add);

      Future<void> pushProgress(Object value) async {
        final data = standardCodec.encodeSuccessEnvelope(value);
        final completer = Completer<void>();
        messenger.handlePlatformMessage(
          NativePdfChannels.progress,
          data,
          (_) => completer.complete(),
        );
        await completer.future;
      }

      await pushProgress(0.0);
      await pushProgress(0.45);
      await pushProgress(1.0);
      await pushProgress(-0.35);
      await pushProgress(1.85);
      await Future<void>.delayed(Duration.zero);

      expect(received, equals(<double>[0.0, 0.45, 1.0, 0.0, 1.0]));
      await sub.cancel();
    });
  });
}
