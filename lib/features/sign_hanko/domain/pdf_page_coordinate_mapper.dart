import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/native/native_pdf_models.dart';

/// Pure coordinate mapper converting between viewport letterboxed stage pixels
/// and normalized `[0.0 .. 1.0]` PDF page coordinates for native overlay burn-in.
abstract final class PdfPageCoordinateMapper {
  static const double minNormalizedDimension = 0.03;

  /// Computes the aspect-fitted PDF page rectangle inside [containerSize] using
  /// `applyBoxFit(BoxFit.contain, pagePointSize, containerSize)`.
  static Rect computeContainedPageRect({
    required Size containerSize,
    required Size pagePointSize,
  }) {
    if (containerSize.width <= 0 ||
        containerSize.height <= 0 ||
        pagePointSize.width <= 0 ||
        pagePointSize.height <= 0) {
      return Offset.zero & containerSize;
    }

    final fitted = applyBoxFit(BoxFit.contain, pagePointSize, containerSize);
    return Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & containerSize,
    );
  }

  /// Converts a placed overlay's stage pixel [stageRect] into a normalized
  /// `[0.0 .. 1.0]` [PdfOverlayStampSpec] strictly relative to [containedPageRect],
  /// clamping dimensions and edges safely inside the PDF page bounds.
  static PdfOverlayStampSpec stageRectToNormalizedSpec({
    required int pageIndex,
    required Rect stageRect,
    required Rect containedPageRect,
    required Uint8List pngBytes,
    double rotationDegrees = 0.0,
  }) {
    final pageW = containedPageRect.width <= 0 ? 1.0 : containedPageRect.width;
    final pageH =
        containedPageRect.height <= 0 ? 1.0 : containedPageRect.height;

    final normW =
        (stageRect.width / pageW).clamp(minNormalizedDimension, 1.0);
    final normH =
        (stageRect.height / pageH).clamp(minNormalizedDimension, 1.0);

    final rawLeft = (stageRect.left - containedPageRect.left) / pageW;
    final rawTop = (stageRect.top - containedPageRect.top) / pageH;

    final normLeft = rawLeft.clamp(0.0, 1.0 - normW);
    final normTop = rawTop.clamp(0.0, 1.0 - normH);

    return PdfOverlayStampSpec(
      pageIndex: pageIndex,
      normalizedLeft: normLeft,
      normalizedTop: normTop,
      normalizedWidth: normW,
      normalizedHeight: normH,
      pngBytes: pngBytes,
      rotationDegrees: _normalizeDegrees(rotationDegrees),
    );
  }

  /// Converts normalized `[0.0 .. 1.0]` overlay bounds back into stage pixel
  /// [Rect] relative to [containedPageRect] whenever the viewport resizes.
  static Rect normalizedToStageRect({
    required double normalizedLeft,
    required double normalizedTop,
    required double normalizedWidth,
    required double normalizedHeight,
    required Rect containedPageRect,
  }) {
    final clampedW = normalizedWidth.clamp(minNormalizedDimension, 1.0);
    final clampedH = normalizedHeight.clamp(minNormalizedDimension, 1.0);
    final clampedL = normalizedLeft.clamp(0.0, 1.0 - clampedW);
    final clampedT = normalizedTop.clamp(0.0, 1.0 - clampedH);

    return Rect.fromLTWH(
      containedPageRect.left + clampedL * containedPageRect.width,
      containedPageRect.top + clampedT * containedPageRect.height,
      clampedW * containedPageRect.width,
      clampedH * containedPageRect.height,
    );
  }

  static double _normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    if (mod > 180.0) return mod - 360.0;
    if (mod <= -180.0) return mod + 360.0;
    return mod;
  }
}
