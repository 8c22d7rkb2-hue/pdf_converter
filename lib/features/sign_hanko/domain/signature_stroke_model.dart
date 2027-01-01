import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Executive fountain/gel ink colors supported on the Vector Signature Pad.
enum SignatureInkColor {
  inkBlack(wireKey: 'inkBlack', color: Color(0xFF111827)),
  executiveNavy(wireKey: 'executiveNavy', color: Color(0xFF1E3A8A)),
  vermilionRed(wireKey: 'vermilionRed', color: Color(0xFFD73327));

  const SignatureInkColor({
    required this.wireKey,
    required this.color,
  });

  final String wireKey;
  final Color color;

  static SignatureInkColor fromWireKey(String key) {
    for (final value in SignatureInkColor.values) {
      if (value.wireKey == key || value.name == key) return value;
    }
    return SignatureInkColor.inkBlack;
  }
}

/// Nib stroke thickness presets for handwritten signatures.
enum SignatureNibWeight {
  fine(wireKey: 'fine', baseWidth: 2.2),
  medium(wireKey: 'medium', baseWidth: 3.4),
  bold(wireKey: 'bold', baseWidth: 5.0);

  const SignatureNibWeight({
    required this.wireKey,
    required this.baseWidth,
  });

  final String wireKey;
  final double baseWidth;

  double get minWidth => baseWidth * 0.55;
  double get maxWidth => baseWidth * 1.45;
}

/// Single pointer sample with millisecond timestamp for velocity-simulated nib tapering.
@immutable
class SignatureStrokePoint {
  const SignatureStrokePoint({
    required this.x,
    required this.y,
    required this.timestampMs,
  });

  final double x;
  final double y;
  final int timestampMs;

  Offset get offset => Offset(x, y);
}

/// Continuous handwritten stroke with velocity-simulated width smoothing.
@immutable
class SignatureStroke {
  const SignatureStroke({
    required this.points,
    this.inkColor = SignatureInkColor.inkBlack,
    this.nibWeight = SignatureNibWeight.medium,
  });

  /// Exponential moving average smoothing factor specified by Phase 6 Step 2.1.
  static const double velocitySmoothingAlpha = 0.35;

  /// Pointer velocity (px/ms) at which the nib tapers to [SignatureNibWeight.minWidth].
  static const double briskFlickVelocityPxPerMs = 2.4;

  final List<SignatureStrokePoint> points;
  final SignatureInkColor inkColor;
  final SignatureNibWeight nibWeight;

  bool get isEmpty => points.isEmpty;

  /// Computes dynamic per-segment stroke widths smoothed via EMA (`alpha = 0.35`):
  /// slower movement yields fuller nib thickness (`baseWidth * 1.45`), while
  /// brisk flicks taper smoothly (`baseWidth * 0.55`).
  List<double> computeSmoothedSegmentWidths() {
    if (points.length <= 1) {
      return <double>[nibWeight.baseWidth];
    }

    final minW = nibWeight.minWidth;
    final maxW = nibWeight.maxWidth;
    final widths = <double>[];
    double smoothedWidth = nibWeight.baseWidth;

    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final dx = curr.x - prev.x;
      final dy = curr.y - prev.y;
      final dist = math.sqrt(dx * dx + dy * dy);
      final dtMs = math.max(1, curr.timestampMs - prev.timestampMs);
      final velocity = dist / dtMs; // px per ms

      final t = (velocity / briskFlickVelocityPxPerMs).clamp(0.0, 1.0);
      final targetWidth = maxW - (maxW - minW) * t;

      smoothedWidth = i == 1
          ? targetWidth
          : (velocitySmoothingAlpha * targetWidth) +
              ((1.0 - velocitySmoothingAlpha) * smoothedWidth);
      widths.add(smoothedWidth.clamp(minW, maxW));
    }
    return widths;
  }

  /// Computes tight bounding box of this stroke including half-stroke radius.
  Rect computeBoundingBox() {
    if (points.isEmpty) return Rect.zero;
    double minX = points.first.x;
    double maxX = points.first.x;
    double minY = points.first.y;
    double maxY = points.first.y;

    for (final pt in points) {
      if (pt.x < minX) minX = pt.x;
      if (pt.x > maxX) maxX = pt.x;
      if (pt.y < minY) minY = pt.y;
      if (pt.y > maxY) maxY = pt.y;
    }
    final pad = nibWeight.maxWidth * 0.75;
    return Rect.fromLTRB(minX - pad, minY - pad, maxX + pad, maxY + pad);
  }
}

/// Distinguishes Free-eligible handwritten ink signatures from Pro Hanko seals.
enum SavedStampKind {
  signature('signature'),
  hanko('hanko');

  const SavedStampKind(this.wireKey);
  final String wireKey;

  static SavedStampKind fromWireKey(String key) {
    for (final value in SavedStampKind.values) {
      if (value.wireKey == key || value.name == key) return value;
    }
    return SavedStampKind.signature;
  }
}

/// Persisted reusable signature or Hanko stamp metadata entry in `<appDocs>/stamps/`.
@immutable
class SavedStampAsset {
  const SavedStampAsset({
    required this.id,
    required this.kind,
    required this.label,
    required this.pngPath,
    required this.aspectRatio,
    required this.createdAtMs,
  });

  final String id;
  final SavedStampKind kind;
  final String label;
  final String pngPath;
  final double aspectRatio;
  final int createdAtMs;

  Map<String, Object> toJson() => <String, Object>{
        'id': id,
        'kind': kind.wireKey,
        'label': label,
        'pngPath': pngPath,
        'aspectRatio': aspectRatio,
        'createdAtMs': createdAtMs,
      };

  factory SavedStampAsset.fromJson(Map<String, Object?> map) {
    return SavedStampAsset(
      id: map['id'] as String? ?? '',
      kind: SavedStampKind.fromWireKey(map['kind'] as String? ?? 'signature'),
      label: map['label'] as String? ?? 'Stamp',
      pngPath: map['pngPath'] as String? ?? '',
      aspectRatio: ((map['aspectRatio'] as num?)?.toDouble() ?? 1.0)
          .clamp(0.15, 8.0),
      createdAtMs: (map['createdAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}
