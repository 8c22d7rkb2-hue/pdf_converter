import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/features/merge_split/domain/page_range_parser.dart';
import 'package:pdf_converter/features/pdf_to_images/services/zip_export_service.dart';

import 'helpers/test_png_generator.dart';

void main() {
  group('PageRangeParser 1-based range & separator parsing', () {
    test('Parses complex 1-based ranges into deduplicated 0-based indices', () {
      final result = PageRangeParser.parse(
        '1-3, 5, 2, 8-10',
        maxPageCount: 10,
      );
      expect(result.isValid, isTrue);
      expect(result.error, isNull);
      expect(result.pageIndicesZeroBased, <int>[0, 1, 2, 4, 7, 8, 9]);
    });

    test('Supports Japanese (、) and Arabic (،) commas and full-width hyphens', () {
      final jpResult = PageRangeParser.parse('1－2、4', maxPageCount: 5);
      expect(jpResult.isValid, isTrue);
      expect(jpResult.pageIndicesZeroBased, <int>[0, 1, 3]);

      final arResult = PageRangeParser.parse('2-3، 5', maxPageCount: 5);
      expect(arResult.isValid, isTrue);
      expect(arResult.pageIndicesZeroBased, <int>[1, 2, 4]);
    });

    test('Rejects empty, out-of-bounds, reversed, and non-numeric tokens cleanly', () {
      expect(
        PageRangeParser.parse('   ', maxPageCount: 6).error,
        PageRangeErrorCode.emptyInput,
      );
      expect(
        PageRangeParser.parse('0-2', maxPageCount: 6).error,
        PageRangeErrorCode.outOfBounds,
      );
      expect(
        PageRangeParser.parse('1-7', maxPageCount: 6).error,
        PageRangeErrorCode.outOfBounds,
      );
      expect(
        PageRangeParser.parse('5-2', maxPageCount: 6).error,
        PageRangeErrorCode.reversedRange,
      );
      expect(
        PageRangeParser.parse('1, abc', maxPageCount: 6).error,
        PageRangeErrorCode.invalidToken,
      );
    });
  });

  group('ZipExportService pure-Dart .zip packager', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('scanbinder_zip_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('Packages sequential exported pages into a valid decodable .zip archive', () async {
      final pagesDir = Directory(p.join(tempDir.path, 'pages'));
      final imagePaths = TestPngGenerator.writeTempPngPages(pagesDir, count: 3);

      final zipOutDir = Directory(p.join(tempDir.path, 'zip_out'));
      final service = ZipExportService(outputDirectoryOverride: zipOutDir);

      final zipPath = await service.createImagesZip(
        imagePaths: imagePaths,
        baseName: 'Annual Report 2026',
      );

      final zipFile = File(zipPath);
      expect(zipFile.existsSync(), isTrue);
      expect(p.basename(zipPath), 'Annual_Report_2026_images.zip');

      final decoded = ZipDecoder().decodeBytes(zipFile.readAsBytesSync());
      expect(decoded.files.length, 3);
      expect(
        decoded.files.map((f) => f.name).toList(),
        <String>[
          'Annual_Report_2026_p001.png',
          'Annual_Report_2026_p002.png',
          'Annual_Report_2026_p003.png',
        ],
      );
      for (final entry in decoded.files) {
        expect(entry.size, greaterThan(40));
      }
    });
  });
}
