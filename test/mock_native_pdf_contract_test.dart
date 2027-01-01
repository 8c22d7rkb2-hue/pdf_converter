import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_converter/core/native/method_channel_native_pdf.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockNativePdfPlatform full 11-operation contract', () {
    late MockNativePdfPlatform mock;

    setUp(() {
      mock = MockNativePdfPlatform(simulatedScanPageCount: 3);
    });

    tearDown(() async {
      await mock.dispose(deleteTempFiles: true);
    });

    test('1 & 2 & 3 & 4: scanDocumentsWithCamera -> imagesToPdf -> inspectPdf -> renderPageThumbnail', () async {
      final progressEvents = <double>[];
      final sub = mock.operationProgressStream.listen(progressEvents.add);

      // 1. Camera scan
      final scannedPaths = await mock.scanDocumentsWithCamera(maxPages: 5);
      expect(scannedPaths.length, 3);
      for (final path in scannedPaths) {
        expect(File(path).existsSync(), isTrue);
      }

      // 2. Images to PDF (A4, crisp B/W & magic contrast)
      final createdPdf = await mock.imagesToPdf(
        ImagesToPdfRequest(
          pages: <SourceImagePageSpec>[
            SourceImagePageSpec(
              sourcePath: scannedPaths[0],
              filter: ScanFilterMode.crispBw,
            ),
            SourceImagePageSpec(
              sourcePath: scannedPaths[1],
              filter: ScanFilterMode.magicContrast,
              rotationQuarterTurns: 1,
            ),
            SourceImagePageSpec(
              sourcePath: scannedPaths[2],
              filter: ScanFilterMode.grayscale,
            ),
          ],
          paperSize: PdfPaperSize.a4,
          marginPreset: PageMarginPreset.compact,
          outputFileName: 'scanned_bundle.pdf',
        ),
      );

      expect(createdPdf.pageCount, 3);
      expect(createdPdf.isEncrypted, isFalse);
      expect(createdPdf.firstPageWidthPt, closeTo(595.28, 0.01));
      expect(createdPdf.firstPageHeightPt, closeTo(841.89, 0.01));

      final pdfBytes = File(createdPdf.path).readAsBytesSync();
      expect(ascii.decode(pdfBytes.sublist(0, 8)), '%PDF-1.4');

      // 3. Inspect PDF
      final inspected = await mock.inspectPdf(createdPdf.path);
      expect(inspected, equals(createdPdf));

      // 4. Render page thumbnail (deterministic PNG signature)
      final thumb = await mock.renderPageThumbnail(
        path: createdPdf.path,
        pageIndex: 0,
        widthPx: 360,
      );
      expect(thumb.sublist(0, 4), equals(<int>[0x89, 0x50, 0x4E, 0x47]));

      await Future<void>.delayed(Duration.zero);
      expect(progressEvents, isNotEmpty);
      expect(progressEvents.last, 1.0);
      await sub.cancel();
    });

    test('5: compressPdf honours light (~32%), balanced (~78% & < 2 MB), and max (~89%) tiers', () async {
      final seed = await mock.seedSamplePdf(
        fileName: 'heavy_scan.pdf',
        pageCount: 5,
        targetSizeBytes: 4000000, // ~4.0 MB
      );

      final light = await mock.compressPdf(
        CompressPdfRequest(
          inputPath: seed.path,
          tier: CompressionTier.light200Dpi,
          outputFileName: 'light.pdf',
        ),
      );
      expect(light.savedPercentage, closeTo(32.0, 0.5));
      expect(light.pageCount, 5);

      final balanced = await mock.compressPdf(
        CompressPdfRequest(
          inputPath: seed.path,
          tier: CompressionTier.balanced140DpiPortal,
          outputFileName: 'balanced.pdf',
        ),
      );
      expect(balanced.savedPercentage, closeTo(78.0, 0.5));
      expect(balanced.afterBytes, lessThan(2 * 1024 * 1024));

      final maxCompressed = await mock.compressPdf(
        CompressPdfRequest(
          inputPath: seed.path,
          tier: CompressionTier.max96Dpi,
          outputFileName: 'max.pdf',
        ),
      );
      expect(maxCompressed.savedPercentage, closeTo(89.0, 0.5));
      expect(maxCompressed.afterBytes, lessThan(balanced.afterBytes));
    });

    test('6 & 7: mergePdfs combines documents and organizePdf splits/rotates pages', () async {
      final pdfA = await mock.seedSamplePdf(
        fileName: 'part_a.pdf',
        pageCount: 2,
        targetSizeBytes: 500000,
      );
      final pdfB = await mock.seedSamplePdf(
        fileName: 'part_b.pdf',
        pageCount: 3,
        targetSizeBytes: 700000,
      );

      // 6. Merge
      final merged = await mock.mergePdfs(
        MergePdfsRequest(
          inputPaths: <String>[pdfA.path, pdfB.path],
          outputFileName: 'merged_5p.pdf',
        ),
      );
      expect(merged.pageCount, 5);

      // 7. Organize (extract 2 pages, rotating first kept page by 90 degrees)
      final organized = await mock.organizePdf(
        OrganizePdfRequest(
          inputPath: merged.path,
          keptPages: const <PageManipulationSpec>[
            PageManipulationSpec(sourcePageIndex: 3, rotationDegrees: 90),
            PageManipulationSpec(sourcePageIndex: 0, rotationDegrees: 0),
          ],
          outputFileName: 'split_rotated.pdf',
        ),
      );
      expect(organized.pageCount, 2);
      // 90-degree rotation swaps A4 portrait (595.28 x 841.89) -> landscape (841.89 x 595.28)
      expect(organized.firstPageWidthPt, closeTo(841.89, 0.01));
      expect(organized.firstPageHeightPt, closeTo(595.28, 0.01));
    });

    test('8 & 9: pdfToImages (150/300 DPI JPG/PNG) and burnInOverlays (signature & Hanko stamp)', () async {
      final doc = await mock.seedSamplePdf(
        fileName: 'contract.pdf',
        pageCount: 3,
        targetSizeBytes: 600000,
      );

      // 8. PDF to Images
      final pngResult = await mock.pdfToImages(
        PdfToImagesRequest(
          inputPath: doc.path,
          dpi: ExportImageDpi.dpi300,
          format: ExportImageFormat.png,
          pageIndices: const <int>[0, 2],
        ),
      );
      expect(pngResult.imagePaths.length, 2);
      expect(
        File(pngResult.imagePaths.first).readAsBytesSync().sublist(0, 4),
        equals(<int>[0x89, 0x50, 0x4E, 0x47]),
      );

      final jpgResult = await mock.pdfToImages(
        PdfToImagesRequest(
          inputPath: doc.path,
          dpi: ExportImageDpi.dpi150,
          format: ExportImageFormat.jpg,
        ),
      );
      expect(jpgResult.imagePaths.length, 3);
      expect(
        File(jpgResult.imagePaths.first).readAsBytesSync().sublist(0, 2),
        equals(<int>[0xFF, 0xD8]),
      );

      // 9. Burn in vector signature / Hanko seal overlay
      final stamped = await mock.burnInOverlays(
        BurnInOverlaysRequest(
          inputPath: doc.path,
          overlays: <PdfOverlayStampSpec>[
            PdfOverlayStampSpec(
              pageIndex: 2,
              normalizedLeft: 0.72,
              normalizedTop: 0.80,
              normalizedWidth: 0.14,
              normalizedHeight: 0.10,
              pngBytes: MockNativePdfPlatform.deterministic1x1PngBytes,
            ),
          ],
          outputFileName: 'contract_stamped.pdf',
        ),
      );
      expect(stamped.pageCount, 3);
      expect(stamped.fileSizeBytes, greaterThan(doc.fileSizeBytes));
    });

    test('10 & 11: lockPdfWithPassword enforces PASSWORD_REQUIRED / INVALID_PASSWORD and unlockPdfWithPassword restores access', () async {
      final plain = await mock.seedSamplePdf(
        fileName: 'confidential.pdf',
        pageCount: 2,
        targetSizeBytes: 300000,
      );

      // 10. Lock with AES password
      final locked = await mock.lockPdfWithPassword(
        PasswordProtectRequest(
          inputPath: plain.path,
          userPassword: 'Reiwa2026!Seal',
          outputFileName: 'confidential_locked.pdf',
        ),
      );
      expect(locked.isEncrypted, isTrue);

      // Rendering thumbnail without password -> PASSWORD_REQUIRED
      await expectLater(
        () => mock.renderPageThumbnail(path: locked.path, pageIndex: 0),
        throwsA(
          isA<NativePdfException>().having(
            (e) => e.code,
            'code',
            NativePdfException.passwordRequired,
          ),
        ),
      );

      // Unlocking with wrong password -> INVALID_PASSWORD
      await expectLater(
        () => mock.unlockPdfWithPassword(
          UnlockPdfRequest(
            inputPath: locked.path,
            password: 'wrong-password',
            outputFileName: 'failed_unlock.pdf',
          ),
        ),
        throwsA(
          isA<NativePdfException>().having(
            (e) => e.code,
            'code',
            NativePdfException.invalidPassword,
          ),
        ),
      );

      // 11. Valid unlock -> isEncrypted == false & thumbnail renders cleanly
      final unlocked = await mock.unlockPdfWithPassword(
        UnlockPdfRequest(
          inputPath: locked.path,
          password: 'Reiwa2026!Seal',
          outputFileName: 'confidential_unlocked.pdf',
        ),
      );
      expect(unlocked.isEncrypted, isFalse);
      expect(unlocked.pageCount, 2);

      final thumb = await mock.renderPageThumbnail(
        path: unlocked.path,
        pageIndex: 1,
      );
      expect(thumb, isNotEmpty);
      expect(mock.callLog.length, 5);
    });
  });

  group('MethodChannelNativePdf PlatformException mapping', () {
    const channel = MethodChannel(NativePdfChannels.method);

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('Maps PlatformException codes directly into NativePdfException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        expect(call.method, 'inspectPdf');
        throw PlatformException(
          code: NativePdfException.corruptPdf,
          message: 'Cross-reference stream truncated',
        );
      });

      final bridge = MethodChannelNativePdf();
      await expectLater(
        () => bridge.inspectPdf('/tmp/broken.pdf'),
        throwsA(
          isA<NativePdfException>()
              .having((e) => e.code, 'code', NativePdfException.corruptPdf)
              .having(
                (e) => e.message,
                'message',
                contains('Cross-reference'),
              ),
        ),
      );
    });
  });
}
