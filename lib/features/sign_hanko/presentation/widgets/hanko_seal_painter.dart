import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/hanko_seal_spec.dart';

/// Renders authentic vermilion (`#D73327`) Japanese Hanko electronic seals
/// (`丸印`, `日付印`, `角印`) using bundled `KanjiSealSerif` (`NotoSerifJP-Bold.ttf`)
/// on a 100% transparent background.
class HankoSealPainter extends CustomPainter {
  const HankoSealPainter({
    required this.spec,
  });

  static const List<String> _sealFontFallbacks = <String>[
    'IBMPlexSansArabic',
    'NotoSansKR',
    'Noto Sans KR',
    'Apple SD Gothic Neo',
    'Malgun Gothic',
    'MicrosoftJhengHei',
    'PingFang TC',
    'Noto Sans TC',
    'PlusJakartaSans',
    'Inter',
  ];

  static final RegExp _rtlScriptPattern = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]',
  );

  final HankoSealSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 4) return;

    final squareRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );

    switch (spec.style) {
      case HankoStyle.maruin:
        _paintMaruin(canvas, squareRect);
      case HankoStyle.hizukein:
        _paintHizukein(canvas, squareRect);
      case HankoStyle.kakuin:
        _paintKakuin(canvas, squareRect);
    }
  }

  void _paintMaruin(Canvas canvas, Rect bounds) {
    final center = bounds.center;
    final outerRadius = bounds.width * 0.455;
    final outerStrokeWidth = outerRadius * 0.068;

    final outerRingPaint = Paint()
      ..color = hankoVermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStrokeWidth
      ..isAntiAlias = true;
    canvas.drawCircle(center, outerRadius, outerRingPaint);

    final innerRadius = outerRadius - outerStrokeWidth * 0.85;
    final innerHairlinePaint = Paint()
      ..color = hankoVermilion.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, outerRadius * 0.015)
      ..isAntiAlias = true;
    canvas.drawCircle(center, innerRadius, innerHairlinePaint);

    final columnsRtl = spec.maruinColumnsRightToLeft;
    final innerBoxSize = innerRadius * 1.38;
    final textArea = Rect.fromCenter(
      center: center,
      width: innerBoxSize,
      height: innerBoxSize * 1.06,
    );
    _paintVerticalColumnsRtl(
      canvas: canvas,
      area: textArea,
      columnsRightToLeft: columnsRtl,
      circularSingleCharBoost:
          columnsRtl.length == 1 && columnsRtl.first.length == 1,
    );
  }

  void _paintHizukein(Canvas canvas, Rect bounds) {
    final center = bounds.center;
    final outerRadius = bounds.width * 0.455;
    final strokeWidth = outerRadius * 0.065;
    final dividerStroke = math.max(1.5, strokeWidth * 0.72);

    final borderPaint = Paint()
      ..color = hankoVermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    final dividerPaint = Paint()
      ..color = hankoVermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = dividerStroke
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    final shapeRect = Rect.fromCircle(center: center, radius: outerRadius);
    final topDividerY = shapeRect.top + shapeRect.height * 0.335;
    final bottomDividerY = shapeRect.top + shapeRect.height * 0.665;

    if (spec.hizukeinRoundedSquare) {
      final rrect = RRect.fromRectAndRadius(
        shapeRect,
        Radius.circular(shapeRect.width * 0.14),
      );
      canvas.drawRRect(rrect, borderPaint);
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawLine(
        Offset(shapeRect.left, topDividerY),
        Offset(shapeRect.right, topDividerY),
        dividerPaint,
      );
      canvas.drawLine(
        Offset(shapeRect.left, bottomDividerY),
        Offset(shapeRect.right, bottomDividerY),
        dividerPaint,
      );
      canvas.restore();
    } else {
      canvas.drawCircle(center, outerRadius, borderPaint);
      final clipRadius = outerRadius - strokeWidth * 0.35;
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: center, radius: clipRadius)),
      );
      canvas.drawLine(
        Offset(shapeRect.left, topDividerY),
        Offset(shapeRect.right, topDividerY),
        dividerPaint,
      );
      canvas.drawLine(
        Offset(shapeRect.left, bottomDividerY),
        Offset(shapeRect.right, bottomDividerY),
        dividerPaint,
      );
      canvas.restore();
    }

    final innerInset = strokeWidth * 0.9;
    final chordWidthTopBottom =
        spec.hizukeinRoundedSquare ? shapeRect.width * 0.80 : outerRadius * 1.30;
    final centerBandWidth =
        spec.hizukeinRoundedSquare ? shapeRect.width * 0.88 : outerRadius * 1.76;

    final topBandRect = Rect.fromLTRB(
      center.dx - chordWidthTopBottom / 2,
      shapeRect.top + innerInset,
      center.dx + chordWidthTopBottom / 2,
      topDividerY - dividerStroke * 0.6,
    );
    final middleBandRect = Rect.fromLTRB(
      center.dx - centerBandWidth / 2,
      topDividerY + dividerStroke * 0.6,
      center.dx + centerBandWidth / 2,
      bottomDividerY - dividerStroke * 0.6,
    );
    final bottomBandRect = Rect.fromLTRB(
      center.dx - chordWidthTopBottom / 2,
      bottomDividerY + dividerStroke * 0.6,
      center.dx + chordWidthTopBottom / 2,
      shapeRect.bottom - innerInset,
    );

    _paintFittedHorizontalText(
      canvas: canvas,
      rect: topBandRect,
      text: spec.effectiveHizukeinTopText,
      maxFontSizeFactor: 0.72,
    );
    _paintFittedHorizontalText(
      canvas: canvas,
      rect: middleBandRect,
      text: spec.formattedHizukeinDate,
      maxFontSizeFactor: 0.66,
      useTabularFigures: true,
    );
    _paintFittedHorizontalText(
      canvas: canvas,
      rect: bottomBandRect,
      text: spec.effectiveHizukeinBottomText,
      maxFontSizeFactor: 0.72,
    );
  }

  void _paintKakuin(Canvas canvas, Rect bounds) {
    final inset = bounds.width * 0.065;
    final outerSquare = bounds.deflate(inset);
    final outerStroke = outerSquare.width * 0.058;
    final cornerRadius = Radius.circular(outerSquare.width * 0.042);

    final outerRRect = RRect.fromRectAndRadius(outerSquare, cornerRadius);
    final outerPaint = Paint()
      ..color = hankoVermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke
      ..isAntiAlias = true;
    canvas.drawRRect(outerRRect, outerPaint);

    final innerFrameSquare = outerSquare.deflate(outerStroke * 0.85);
    final innerFramePaint = Paint()
      ..color = hankoVermilion.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, outerSquare.width * 0.012)
      ..isAntiAlias = true;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        innerFrameSquare,
        Radius.circular(innerFrameSquare.width * 0.03),
      ),
      innerFramePaint,
    );

    final contentRect = innerFrameSquare.deflate(outerSquare.width * 0.045);
    final cols = spec.kakuinColumnsRightToLeft;
    _paintVerticalColumnsRtl(
      canvas: canvas,
      area: contentRect,
      columnsRightToLeft: cols,
      circularSingleCharBoost: cols.length == 1 && cols.first.length == 1,
    );
  }

  void _paintVerticalColumnsRtl({
    required Canvas canvas,
    required Rect area,
    required List<List<String>> columnsRightToLeft,
    bool circularSingleCharBoost = false,
  }) {
    if (columnsRightToLeft.isEmpty) return;

    final colCount = columnsRightToLeft.length;
    final maxRows = columnsRightToLeft.fold<int>(
      1,
      (prev, col) => math.max(prev, col.length),
    );

    final colWidth = area.width / colCount;
    final rowHeight = area.height / maxRows;
    final rawGlyphSize = circularSingleCharBoost
        ? math.min(area.width, area.height) * 0.82
        : math.min(colWidth * 0.88, rowHeight * 0.90);
    final fontSize = rawGlyphSize.clamp(8.0, area.height);

    for (var colIndex = 0; colIndex < colCount; colIndex++) {
      // Right-to-left column X center: colIndex 0 is rightmost column.
      final colCenterX = area.right - (colIndex + 0.5) * colWidth;
      final chars = columnsRightToLeft[colIndex];
      final thisRowHeight = area.height / math.max(1, chars.length);

      for (var rowIndex = 0; rowIndex < chars.length; rowIndex++) {
        final rowCenterY = area.top + (rowIndex + 0.5) * thisRowHeight;
        final glyph = chars[rowIndex];
        final isRtl = _rtlScriptPattern.hasMatch(glyph);
        final painter = TextPainter(
          text: TextSpan(
            text: glyph,
            style: TextStyle(
              fontFamily: kanjiSealFontFamily,
              fontFamilyFallback: _sealFontFallbacks,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: isRtl ? 0.0 : null,
              color: hankoVermilion,
              height: 1.0,
            ),
          ),
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        )..layout();

        painter.paint(
          canvas,
          Offset(
            colCenterX - painter.width / 2,
            rowCenterY - painter.height / 2,
          ),
        );
      }
    }
  }

  void _paintFittedHorizontalText({
    required Canvas canvas,
    required Rect rect,
    required String text,
    required double maxFontSizeFactor,
    bool useTabularFigures = false,
  }) {
    if (text.isEmpty || rect.width <= 4 || rect.height <= 4) return;

    final isRtl = _rtlScriptPattern.hasMatch(text);
    double fontSize = (rect.height * maxFontSizeFactor).clamp(7.0, 96.0);
    TextPainter buildPainter(double size) {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: kanjiSealFontFamily,
            fontFamilyFallback: _sealFontFallbacks,
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: isRtl ? 0.0 : null,
            color: hankoVermilion,
            height: 1.0,
            fontFeatures: useTabularFigures
                ? const <FontFeature>[FontFeature.tabularFigures()]
                : null,
          ),
        ),
        maxLines: 1,
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      )..layout();
    }

    var painter = buildPainter(fontSize);
    if (painter.width > rect.width && painter.width > 0) {
      final scale = (rect.width / painter.width) * 0.96;
      fontSize = (fontSize * scale).clamp(6.0, fontSize);
      painter = buildPainter(fontSize);
    }

    painter.paint(
      canvas,
      Offset(
        rect.center.dx - painter.width / 2,
        rect.center.dy - painter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant HankoSealPainter oldDelegate) {
    return oldDelegate.spec != spec;
  }
}
