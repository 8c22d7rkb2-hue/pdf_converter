import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf_converter/features/sign_hanko/domain/hanko_seal_spec.dart';
import 'package:pdf_converter/features/sign_hanko/domain/japanese_era_formatter.dart';
import 'package:pdf_converter/features/sign_hanko/domain/pdf_page_coordinate_mapper.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/widgets/hanko_seal_painter.dart';

void main() {
  group('JapaneseEraFormatter Gregorian & Reiwa / Heisei formatting', () {
    test('Formats Gregorian dates with zero-padded YYYY.MM.DD', () {
      expect(
        JapaneseEraFormatter.format(
          DateTime(2027, 1, 5),
          HankoDateCalendarMode.gregorian,
        ),
        '2027.01.05',
      );
    });

    test('Formats Reiwa dates accurately including 令和元 and 令和9', () {
      expect(
        JapaneseEraFormatter.format(
          DateTime(2027, 1, 5),
          HankoDateCalendarMode.reiwa,
        ),
        '令和9.01.05',
      );
      expect(
        JapaneseEraFormatter.format(
          DateTime(2019, 5, 1),
          HankoDateCalendarMode.reiwa,
        ),
        '令和元.05.01',
      );
    });

    test('Falls back accurately to Heisei (平成31 / 平成元) and pre-Heisei dates', () {
      expect(
        JapaneseEraFormatter.format(
          DateTime(2019, 4, 30),
          HankoDateCalendarMode.reiwa,
        ),
        '平成31.04.30',
      );
      expect(
        JapaneseEraFormatter.format(
          DateTime(1989, 1, 8),
          HankoDateCalendarMode.reiwa,
        ),
        '平成元.01.08',
      );
      expect(
        JapaneseEraFormatter.format(
          DateTime(1985, 7, 20),
          HankoDateCalendarMode.reiwa,
        ),
        '1985.07.20',
      );
    });
  });

  group('HankoSealSpec & HankoSealPainter 3-Style Vermilion Engine', () {
    test('Enforces authentic #D73327 vermilion and KanjiSealSerif font binding', () {
      final spec = HankoSealSpec();
      expect(hankoVermilion, const Color(0xFFD73327));
      expect(spec.inkColor, const Color(0xFFD73327));
      expect(kanjiSealFontFamily, 'KanjiSealSerif');
      expect(spec.fontFamily, 'KanjiSealSerif');
    });

    test('Maruin (丸印) arranges 1-3 Kanji vertically and 4 Kanji in 2x2 RTL columns', () {
      final emptyFallback = HankoSealSpec(
        style: HankoStyle.maruin,
        maruinText: '   ',
      );
      expect(emptyFallback.effectiveMaruinChars, <String>['佐', '藤']);
      expect(emptyFallback.maruinColumnsRightToLeft, <List<String>>[
        <String>['佐', '藤'],
      ]);

      final fourChar = HankoSealSpec(
        style: HankoStyle.maruin,
        maruinText: '山田太郎Extra',
      );
      expect(fourChar.effectiveMaruinChars, <String>['山', '田', '太', '郎']);
      expect(fourChar.maruinColumnsRightToLeft, <List<String>>[
        <String>['山', '田'],
        <String>['太', '郎'],
      ]);
    });

    test('Hizukein (日付印) & Kakuin (角印) presets and multi-column layouts render cleanly', () {
      final hizuke = HankoSealSpec(
        style: HankoStyle.hizukein,
        hizukeinTopText: '営業部',
        hizukeinBottomText: '検収済',
        hizukeinDate: DateTime(2027, 1, 5),
        calendarMode: HankoDateCalendarMode.reiwa,
      );
      expect(hizuke.formattedHizukeinDate, '令和9.01.05');

      expect(
        KakuinWorkflowPreset.values.map((p) => p.kanji).toList(),
        <String>['済', '承認', '検収', '秘', '至急'],
      );

      final companySeal = HankoSealSpec(
        style: HankoStyle.kakuin,
        kakuinText: '株式会社東京商事',
      );
      expect(companySeal.kakuinColumnsRightToLeft, <List<String>>[
        <String>['株', '式', '会', '社'],
        <String>['東', '京', '商', '事'],
      ]);

      // Verify CustomPainter executes cleanly at 512x512 across all 3 styles
      for (final testSpec in <HankoSealSpec>[
        HankoSealSpec(style: HankoStyle.maruin, maruinText: '山田太郎'),
        hizuke,
        companySeal,
      ]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 512, 512));
        HankoSealPainter(spec: testSpec).paint(canvas, const Size(512, 512));
        final pic = recorder.endRecording();
        pic.dispose();
      }
    });
  });

  group('PdfPageCoordinateMapper letterboxed BoxFit.contain & [0..1] normalization', () {
    test('Computes letterboxed contained page rect and normalizes relative to PDF page', () {
      // Wide 400x400 stage containing a portrait 200x400 (1:2) PDF page ->
      // letterboxed horizontally to Left=100, Top=0, Width=200, Height=400.
      final contained = PdfPageCoordinateMapper.computeContainedPageRect(
        containerSize: const Size(400, 400),
        pagePointSize: const Size(200, 400),
      );
      expect(contained.left, closeTo(100.0, 1e-4));
      expect(contained.top, closeTo(0.0, 1e-4));
      expect(contained.width, closeTo(200.0, 1e-4));
      expect(contained.height, closeTo(400.0, 1e-4));

      // Place a 50x80 stamp at stage (150, 100) -> relative (50/200=0.25, 100/400=0.25)
      final spec = PdfPageCoordinateMapper.stageRectToNormalizedSpec(
        pageIndex: 0,
        stageRect: const Rect.fromLTWH(150, 100, 50, 80),
        containedPageRect: contained,
        pngBytes: Uint8List.fromList(const <int>[1, 2, 3]),
        rotationDegrees: 15.0,
      );
      expect(spec.normalizedLeft, closeTo(0.25, 1e-4));
      expect(spec.normalizedTop, closeTo(0.25, 1e-4));
      expect(spec.normalizedWidth, closeTo(0.25, 1e-4));
      expect(spec.normalizedHeight, closeTo(0.20, 1e-4));
      expect(spec.rotationDegrees, closeTo(15.0, 1e-4));

      // Round-trip back to resized stage
      final roundTrip = PdfPageCoordinateMapper.normalizedToStageRect(
        normalizedLeft: spec.normalizedLeft,
        normalizedTop: spec.normalizedTop,
        normalizedWidth: spec.normalizedWidth,
        normalizedHeight: spec.normalizedHeight,
        containedPageRect: contained,
      );
      expect(roundTrip.left, closeTo(150.0, 1e-4));
      expect(roundTrip.top, closeTo(100.0, 1e-4));
      expect(roundTrip.width, closeTo(50.0, 1e-4));
      expect(roundTrip.height, closeTo(80.0, 1e-4));
    });

    test('Clamps out-of-bounds drags safely inside [0..1] PDF page edges', () {
      const contained = Rect.fromLTWH(40, 20, 300, 420);
      final clamped = PdfPageCoordinateMapper.stageRectToNormalizedSpec(
        pageIndex: 1,
        stageRect: const Rect.fromLTWH(-90, 999, 60, 84),
        containedPageRect: contained,
        pngBytes: Uint8List.fromList(const <int>[9]),
      );
      expect(clamped.normalizedWidth, closeTo(0.20, 1e-4));
      expect(clamped.normalizedHeight, closeTo(0.20, 1e-4));
      expect(clamped.normalizedLeft, closeTo(0.0, 1e-4));
      expect(clamped.normalizedTop, closeTo(0.80, 1e-4));
    });
  });
}
