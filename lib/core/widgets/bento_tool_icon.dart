import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The 8 bespoke Swiss/Japanese Precision Studio tool emblem variants.
enum BentoToolKind {
  photoToPdf,
  cameraScan,
  compressPdf,
  mergeSplit,
  pdfToImage,
  hankoAndSign,
  passwordLock,
  privateVault,
  browseFiles,
}

/// Bespoke duo-tone geometric vector icon widget drawn via [CustomPainter].
class BentoToolIcon extends StatelessWidget {
  const BentoToolIcon({
    super.key,
    required this.kind,
    this.size = 46,
    this.showContainer = true,
    this.semanticLabel,
  });

  final BentoToolKind kind;
  final double size;
  final bool showContainer;
  final String? semanticLabel;

  Color _accentForKind(StudioPalette palette) {
    switch (kind) {
      case BentoToolKind.photoToPdf:
        return palette.crimson;
      case BentoToolKind.cameraScan:
        return palette.indigoAccent;
      case BentoToolKind.compressPdf:
        return palette.success;
      case BentoToolKind.mergeSplit:
        return palette.amberAccent;
      case BentoToolKind.pdfToImage:
        return palette.indigoAccent;
      case BentoToolKind.hankoAndSign:
        return AppColors.hankoVermilion;
      case BentoToolKind.passwordLock:
        return palette.crimson;
      case BentoToolKind.privateVault:
        return palette.success;
      case BentoToolKind.browseFiles:
        return palette.amberAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final accent = _accentForKind(palette);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final glyph = CustomPaint(
      size: Size.square(showContainer ? size * 0.60 : size),
      painter: BentoToolIconPainter(
        kind: kind,
        primaryStroke: palette.textPrimary,
        accentColor: accent,
        vermilionColor: AppColors.hankoVermilion,
        surfaceColor: palette.surface,
      ),
    );

    Widget result = glyph;
    if (showContainer) {
      result = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              accent.withValues(alpha: isDark ? 0.22 : 0.14),
              accent.withValues(alpha: isDark ? 0.10 : 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(size * 0.31),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.38 : 0.24),
            width: 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: glyph,
      );
    }

    if (semanticLabel != null && semanticLabel!.isNotEmpty) {
      return Semantics(
        label: semanticLabel,
        image: true,
        child: result,
      );
    }
    return result;
  }
}

/// Crisp vector [CustomPainter] rendering each PDF studio tool emblem.
class BentoToolIconPainter extends CustomPainter {
  const BentoToolIconPainter({
    required this.kind,
    required this.primaryStroke,
    required this.accentColor,
    required this.vermilionColor,
    required this.surfaceColor,
  });

  final BentoToolKind kind;
  final Color primaryStroke;
  final Color accentColor;
  final Color vermilionColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sw = math.max(1.5, w * 0.068);

    final strokePaint = Paint()
      ..color = primaryStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentStroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentFill = Paint()
      ..color = accentColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.fill;

    final accentSolidFill = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    switch (kind) {
      case BentoToolKind.photoToPdf:
        _paintPhotoToPdf(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
          accentSolidFill,
        );
      case BentoToolKind.cameraScan:
        _paintCameraScan(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
        );
      case BentoToolKind.compressPdf:
        _paintCompressPdf(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
        );
      case BentoToolKind.mergeSplit:
        _paintMergeSplit(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
        );
      case BentoToolKind.pdfToImage:
        _paintPdfToImage(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
          accentSolidFill,
        );
      case BentoToolKind.hankoAndSign:
        _paintHankoAndSign(canvas, w, h, strokePaint, sw);
      case BentoToolKind.passwordLock:
        _paintPasswordLock(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
          accentSolidFill,
        );
      case BentoToolKind.privateVault:
        _paintPrivateVault(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
          accentSolidFill,
        );
      case BentoToolKind.browseFiles:
        _paintBrowseFiles(
          canvas,
          w,
          h,
          strokePaint,
          accentStroke,
          accentFill,
          accentSolidFill,
        );
    }
  }

  void _paintPhotoToPdf(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
    Paint accentSolid,
  ) {
    // Back PDF sheet with folded corner
    final docRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.08, w * 0.66, h * 0.80),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(docRect, accentFill);
    canvas.drawRRect(docRect, stroke);

    // Foreground photo card
    final photoRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.28, w * 0.56, h * 0.56),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(
      photoRect,
      Paint()
        ..color = surfaceColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(photoRect, accentStroke);

    // Sun dot + geometric mountain peak inside photo card
    canvas.drawCircle(Offset(w * 0.24, h * 0.44), w * 0.055, accentSolid);
    final mountain = Path()
      ..moveTo(w * 0.15, h * 0.73)
      ..lineTo(w * 0.32, h * 0.54)
      ..lineTo(w * 0.43, h * 0.65)
      ..lineTo(w * 0.50, h * 0.57)
      ..lineTo(w * 0.57, h * 0.73);
    canvas.drawPath(mountain, accentStroke);
  }

  void _paintCameraScan(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
  ) {
    // Inner tilted document silhouette
    final inner = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.20, w * 0.52, h * 0.60),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(inner, accentFill);
    canvas.drawRRect(inner, stroke);

    // 4 Swiss viewfinder corner brackets
    final b = w * 0.14;
    final m = w * 0.09;
    final brackets = Path()
      // Top-left
      ..moveTo(m, m + b)
      ..lineTo(m, m)
      ..lineTo(m + b, m)
      // Top-right
      ..moveTo(w - m - b, m)
      ..lineTo(w - m, m)
      ..lineTo(w - m, m + b)
      // Bottom-left
      ..moveTo(m, h - m - b)
      ..lineTo(m, h - m)
      ..lineTo(m + b, h - m)
      // Bottom-right
      ..moveTo(w - m - b, h - m)
      ..lineTo(w - m, h - m)
      ..lineTo(w - m, h - m - b);
    canvas.drawPath(brackets, accentStroke);

    // Horizontal precision laser scan line
    canvas.drawLine(
      Offset(w * 0.14, h * 0.50),
      Offset(w * 0.86, h * 0.50),
      accentStroke,
    );
  }

  void _paintCompressPdf(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
  ) {
    // Compact central PDF sheet
    final sheet = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.25, w * 0.56, h * 0.50),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(sheet, accentFill);
    canvas.drawRRect(sheet, stroke);

    // Ruled compression density lines
    canvas.drawLine(
      Offset(w * 0.34, h * 0.43),
      Offset(w * 0.66, h * 0.43),
      accentStroke,
    );
    canvas.drawLine(
      Offset(w * 0.34, h * 0.57),
      Offset(w * 0.56, h * 0.57),
      stroke,
    );

    // Top downward & bottom upward compression chevrons
    final arrows = Path()
      ..moveTo(w * 0.38, h * 0.09)
      ..lineTo(w * 0.50, h * 0.20)
      ..lineTo(w * 0.62, h * 0.09)
      ..moveTo(w * 0.38, h * 0.91)
      ..lineTo(w * 0.50, h * 0.80)
      ..lineTo(w * 0.62, h * 0.91);
    canvas.drawPath(arrows, accentStroke);
  }

  void _paintMergeSplit(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
  ) {
    // Left page card
    final leftCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.36, h * 0.46),
      Radius.circular(w * 0.07),
    );
    // Right page card
    final rightCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.56, h * 0.14, w * 0.36, h * 0.46),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(leftCard, accentFill);
    canvas.drawRRect(rightCard, accentFill);
    canvas.drawRRect(leftCard, stroke);
    canvas.drawRRect(rightCard, stroke);

    // Converging merge tracks into bottom unified bar
    final mergeFlow = Path()
      ..moveTo(w * 0.26, h * 0.64)
      ..lineTo(w * 0.26, h * 0.75)
      ..lineTo(w * 0.50, h * 0.75)
      ..moveTo(w * 0.74, h * 0.64)
      ..lineTo(w * 0.74, h * 0.75)
      ..lineTo(w * 0.50, h * 0.75)
      ..moveTo(w * 0.50, h * 0.75)
      ..lineTo(w * 0.50, h * 0.90)
      ..moveTo(w * 0.40, h * 0.82)
      ..lineTo(w * 0.50, h * 0.91)
      ..lineTo(w * 0.60, h * 0.82);
    canvas.drawPath(mergeFlow, accentStroke);
  }

  void _paintPdfToImage(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
    Paint accentSolid,
  ) {
    // Source sheet top-left
    final source = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.10, w * 0.48, h * 0.56),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(source, stroke);
    canvas.drawLine(
      Offset(w * 0.20, h * 0.26),
      Offset(w * 0.46, h * 0.26),
      stroke,
    );

    // Exported high-DPI image tile bottom-right
    final tile = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.36, w * 0.54, h * 0.54),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(
      tile,
      Paint()
        ..color = surfaceColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(tile, accentFill);
    canvas.drawRRect(tile, accentStroke);

    canvas.drawCircle(Offset(w * 0.52, h * 0.53), w * 0.05, accentSolid);
    final hills = Path()
      ..moveTo(w * 0.43, h * 0.80)
      ..lineTo(w * 0.59, h * 0.63)
      ..lineTo(w * 0.71, h * 0.74)
      ..lineTo(w * 0.82, h * 0.64);
    canvas.drawPath(hills, accentStroke);
  }

  void _paintHankoAndSign(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    double sw,
  ) {
    // Smooth calligraphic Bezier ink signature curve across bottom-left
    final inkCurve = Path()
      ..moveTo(w * 0.08, h * 0.78)
      ..cubicTo(w * 0.18, h * 0.52, w * 0.32, h * 0.88, w * 0.44, h * 0.68)
      ..quadraticBezierTo(w * 0.52, h * 0.58, w * 0.60, h * 0.76);
    canvas.drawPath(inkCurve, stroke);

    // Authentic Japanese Vermilion Maruin (丸印) seal top-right
    final sealCenter = Offset(w * 0.64, h * 0.35);
    final sealRadius = w * 0.25;
    final vermilionFill = Paint()
      ..color = vermilionColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final vermilionRing = Paint()
      ..color = vermilionColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw * 1.08
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(sealCenter, sealRadius, vermilionFill);
    canvas.drawCircle(sealCenter, sealRadius, vermilionRing);

    // Stylized vertical Kanji seal strokes inside the vermilion ring
    canvas.drawLine(
      Offset(sealCenter.dx, sealCenter.dy - sealRadius * 0.54),
      Offset(sealCenter.dx, sealCenter.dy + sealRadius * 0.54),
      vermilionRing,
    );
    canvas.drawLine(
      Offset(sealCenter.dx - sealRadius * 0.45, sealCenter.dy - sealRadius * 0.15),
      Offset(sealCenter.dx + sealRadius * 0.45, sealCenter.dy - sealRadius * 0.15),
      vermilionRing,
    );
    canvas.drawLine(
      Offset(sealCenter.dx - sealRadius * 0.36, sealCenter.dy + sealRadius * 0.26),
      Offset(sealCenter.dx + sealRadius * 0.36, sealCenter.dy + sealRadius * 0.26),
      vermilionRing,
    );
  }

  void _paintPasswordLock(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
    Paint accentSolid,
  ) {
    // Shackle arch
    final shackle = Path()
      ..moveTo(w * 0.31, h * 0.44)
      ..lineTo(w * 0.31, h * 0.29)
      ..arcToPoint(
        Offset(w * 0.69, h * 0.29),
        radius: Radius.circular(w * 0.19),
      )
      ..lineTo(w * 0.69, h * 0.44);
    canvas.drawPath(shackle, stroke);

    // Lock body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.44, w * 0.64, h * 0.44),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(body, accentFill);
    canvas.drawRRect(body, accentStroke);

    // Keyhole pin + slot
    canvas.drawCircle(Offset(w * 0.50, h * 0.62), w * 0.055, accentSolid);
    canvas.drawLine(
      Offset(w * 0.50, h * 0.66),
      Offset(w * 0.50, h * 0.76),
      accentStroke,
    );
  }

  void _paintPrivateVault(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
    Paint accentSolid,
  ) {
    // Outer Swiss vault frame
    final vault = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.12, w * 0.76, h * 0.76),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(vault, accentFill);
    canvas.drawRRect(vault, stroke);

    // Precision dial wheel + 4 cardinal spokes
    final center = Offset(w * 0.50, h * 0.50);
    final dialRadius = w * 0.19;
    canvas.drawCircle(center, dialRadius, accentStroke);
    canvas.drawCircle(center, w * 0.05, accentSolid);

    for (var i = 0; i < 4; i++) {
      final angle = (math.pi / 4) + (i * math.pi / 2);
      final p1 = Offset(
        center.dx + math.cos(angle) * (dialRadius * 0.45),
        center.dy + math.sin(angle) * (dialRadius * 0.45),
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * (dialRadius * 1.15),
        center.dy + math.sin(angle) * (dialRadius * 1.15),
      );
      canvas.drawLine(p1, p2, accentStroke);
    }
  }

  void _paintBrowseFiles(
    Canvas canvas,
    double w,
    double h,
    Paint stroke,
    Paint accentStroke,
    Paint accentFill,
    Paint accentSolid,
  ) {
    // Precision Swiss folder silhouette with top tab
    final folderPath = Path()
      ..moveTo(w * 0.12, h * 0.27)
      ..quadraticBezierTo(w * 0.12, h * 0.20, w * 0.19, h * 0.20)
      ..lineTo(w * 0.39, h * 0.20)
      ..lineTo(w * 0.47, h * 0.30)
      ..lineTo(w * 0.81, h * 0.30)
      ..quadraticBezierTo(w * 0.88, h * 0.30, w * 0.88, h * 0.37)
      ..lineTo(w * 0.88, h * 0.76)
      ..quadraticBezierTo(w * 0.88, h * 0.83, w * 0.81, h * 0.83)
      ..lineTo(w * 0.19, h * 0.83)
      ..quadraticBezierTo(w * 0.12, h * 0.83, w * 0.12, h * 0.76)
      ..close();

    canvas.drawPath(folderPath, accentFill);
    canvas.drawPath(folderPath, stroke);

    // Inner image sun + mountain peak accent inside the folder
    canvas.drawCircle(Offset(w * 0.34, h * 0.49), w * 0.055, accentSolid);
    final mountain = Path()
      ..moveTo(w * 0.25, h * 0.71)
      ..lineTo(w * 0.44, h * 0.54)
      ..lineTo(w * 0.56, h * 0.65)
      ..lineTo(w * 0.66, h * 0.57)
      ..lineTo(w * 0.76, h * 0.71);
    canvas.drawPath(mountain, accentStroke);
  }

  @override
  bool shouldRepaint(covariant BentoToolIconPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.primaryStroke != primaryStroke ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.vermilionColor != vermilionColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}
