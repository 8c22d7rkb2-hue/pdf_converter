import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../core/native/native_pdf_models.dart';

/// Immutable 4-corner normalized `[0.0 .. 1.0]` perspective crop quadrilateral
/// ordered strictly clockwise: `[topLeft, topRight, bottomRight, bottomLeft]`.
///
/// Guarantees strict convexity, minimum edge separation, and non-degenerate
/// internal vertex angles (`15° .. 165°`) so iOS `CIPerspectiveCorrection` and
/// Android `Matrix.setPolyToPoly` never receive a singular or bowtie polygon.
@immutable
class NormalizedQuad {
  const NormalizedQuad({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
  });

  const NormalizedQuad.full()
      : topLeft = const Offset(0.0, 0.0),
        topRight = const Offset(1.0, 0.0),
        bottomRight = const Offset(1.0, 1.0),
        bottomLeft = const Offset(0.0, 1.0);

  static const double minEdgeLength = 0.08;
  static const double minVertexAngleDeg = 15.0;
  static const double maxVertexAngleDeg = 165.0;
  static const double _fullFrameEpsilon = 1e-4;

  final Offset topLeft;
  final Offset topRight;
  final Offset bottomRight;
  final Offset bottomLeft;

  List<Offset> get corners => <Offset>[
        topLeft,
        topRight,
        bottomRight,
        bottomLeft,
      ];

  bool get isFullFrame {
    return (topLeft.dx - 0.0).abs() <= _fullFrameEpsilon &&
        (topLeft.dy - 0.0).abs() <= _fullFrameEpsilon &&
        (topRight.dx - 1.0).abs() <= _fullFrameEpsilon &&
        (topRight.dy - 0.0).abs() <= _fullFrameEpsilon &&
        (bottomRight.dx - 1.0).abs() <= _fullFrameEpsilon &&
        (bottomRight.dy - 1.0).abs() <= _fullFrameEpsilon &&
        (bottomLeft.dx - 0.0).abs() <= _fullFrameEpsilon &&
        (bottomLeft.dy - 1.0).abs() <= _fullFrameEpsilon;
  }

  List<NormalizedPoint> toNormalizedPoints() {
    return <NormalizedPoint>[
      NormalizedPoint(topLeft.dx, topLeft.dy),
      NormalizedPoint(topRight.dx, topRight.dy),
      NormalizedPoint(bottomRight.dx, bottomRight.dy),
      NormalizedPoint(bottomLeft.dx, bottomLeft.dy),
    ];
  }

  factory NormalizedQuad.fromNormalizedPoints(List<NormalizedPoint> points) {
    if (points.length != 4) {
      return const NormalizedQuad.full();
    }
    final candidate = <Offset>[
      Offset(points[0].x.clamp(0.0, 1.0), points[0].y.clamp(0.0, 1.0)),
      Offset(points[1].x.clamp(0.0, 1.0), points[1].y.clamp(0.0, 1.0)),
      Offset(points[2].x.clamp(0.0, 1.0), points[2].y.clamp(0.0, 1.0)),
      Offset(points[3].x.clamp(0.0, 1.0), points[3].y.clamp(0.0, 1.0)),
    ];
    if (!isValidConvexClockwise(candidate)) {
      return const NormalizedQuad.full();
    }
    return NormalizedQuad(
      topLeft: candidate[0],
      topRight: candidate[1],
      bottomRight: candidate[2],
      bottomLeft: candidate[3],
    );
  }

  /// Moves [cornerIndex] (`0..3`) toward [candidate], clamping to `[0.0, 1.0]`
  /// and binary-searching along the drag vector if [candidate] would violate
  /// convexity, edge separation, or internal vertex angle bounds.
  NormalizedQuad moveCorner(int cornerIndex, Offset candidate) {
    if (cornerIndex < 0 || cornerIndex > 3) return this;

    final clampedTarget = Offset(
      candidate.dx.clamp(0.0, 1.0),
      candidate.dy.clamp(0.0, 1.0),
    );

    final baseCorners = corners;
    final startCorner = baseCorners[cornerIndex];

    List<Offset> buildTrial(Offset pos) {
      final list = List<Offset>.of(baseCorners, growable: false);
      list[cornerIndex] = pos;
      return list;
    }

    final fullTrial = buildTrial(clampedTarget);
    if (isValidConvexClockwise(fullTrial)) {
      return _fromList(fullTrial);
    }

    // Binary search for the furthest valid point along the drag vector.
    var low = 0.0;
    var high = 1.0;
    var bestOffset = startCorner;

    for (var step = 0; step < 18; step++) {
      final mid = (low + high) * 0.5;
      final interpolated = Offset.lerp(startCorner, clampedTarget, mid)!;
      if (isValidConvexClockwise(buildTrial(interpolated))) {
        bestOffset = interpolated;
        low = mid;
      } else {
        high = mid;
      }
    }

    return _fromList(buildTrial(bestOffset));
  }

  /// Verifies strict clockwise convexity, minimum edge length, and bounded
  /// internal angles (`15°..165°`) in screen coordinates (`+X` right, `+Y` down).
  static bool isValidConvexClockwise(List<Offset> pts) {
    if (pts.length != 4) return false;

    for (final pt in pts) {
      if (pt.dx.isNaN ||
          pt.dy.isNaN ||
          pt.dx < -1e-6 ||
          pt.dx > 1.0 + 1e-6 ||
          pt.dy < -1e-6 ||
          pt.dy > 1.0 + 1e-6) {
        return false;
      }
    }

    // 1. Check minimum edge separation on all 4 sides + both diagonals.
    for (var i = 0; i < 4; i++) {
      final next = pts[(i + 1) % 4];
      final edgeLen = (next - pts[i]).distance;
      if (edgeLen < minEdgeLength) {
        return false;
      }
    }
    if ((pts[2] - pts[0]).distance < minEdgeLength ||
        (pts[3] - pts[1]).distance < minEdgeLength) {
      return false;
    }

    // 2. Check strict clockwise cross-products and internal vertex angles.
    for (var i = 0; i < 4; i++) {
      final prev = pts[(i + 3) % 4];
      final curr = pts[i];
      final next = pts[(i + 1) % 4];

      final e1 = curr - prev;
      final e2 = next - curr;

      // In screen coordinates (+X right, +Y down), clockwise turns yield cross > 0.
      final cross = (e1.dx * e2.dy) - (e1.dy * e2.dx);
      if (cross <= 1e-4) {
        return false;
      }

      // Internal angle at vertex `curr` between `(prev - curr)` and `(next - curr)`.
      final u = prev - curr;
      final v = next - curr;
      final denom = u.distance * v.distance;
      if (denom <= 1e-6) return false;

      final cosAngle = ((u.dx * v.dx + u.dy * v.dy) / denom).clamp(-1.0, 1.0);
      final angleDeg = math.acos(cosAngle) * 180.0 / math.pi;
      if (angleDeg < minVertexAngleDeg || angleDeg > maxVertexAngleDeg) {
        return false;
      }
    }

    // 3. Verify positive signed polygon area (shoelace).
    var signedDoubleArea = 0.0;
    for (var i = 0; i < 4; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % 4];
      signedDoubleArea += (a.dx * b.dy) - (b.dx * a.dy);
    }
    return signedDoubleArea > (minEdgeLength * minEdgeLength);
  }

  static NormalizedQuad _fromList(List<Offset> list) {
    return NormalizedQuad(
      topLeft: list[0],
      topRight: list[1],
      bottomRight: list[2],
      bottomLeft: list[3],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NormalizedQuad &&
        other.topLeft == topLeft &&
        other.topRight == topRight &&
        other.bottomRight == bottomRight &&
        other.bottomLeft == bottomLeft;
  }

  @override
  int get hashCode =>
      Object.hash(topLeft, topRight, bottomRight, bottomLeft);
}
