import 'dart:ui';

import '../../../core/native/native_pdf_models.dart';

/// Deterministic 4×5 (`20`-element) `ColorFilter.matrix` presets mirroring the
/// native iOS `CoreImage` and Android `ColorMatrix` document filters in real time.
abstract final class DocumentFilterMatrices {
  static const List<double> originalMatrix = <double>[
    1.0, 0.0, 0.0, 0.0, 0.0,
    0.0, 1.0, 0.0, 0.0, 0.0,
    0.0, 0.0, 1.0, 0.0, 0.0,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  /// Luminance grayscale with `1.05` subtle contrast boost (`offset = -6.4`).
  static const List<double> grayscaleMatrix = <double>[
    0.22323, 0.75096, 0.07581, 0.0, -6.4,
    0.22323, 0.75096, 0.07581, 0.0, -6.4,
    0.22323, 0.75096, 0.07581, 0.0, -6.4,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  /// Vivid `1.28` contrast + paper highlight lift while keeping color ink seals sharp.
  static const List<double> magicContrastMatrix = <double>[
    1.36, -0.06, -0.02, 0.0, -25.8,
    -0.02, 1.34, -0.04, 0.0, -25.8,
    -0.03, -0.05, 1.36, 0.0, -25.8,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  /// High-contrast monochrome document curve turning pale shadows `#FFFFFF`
  /// and darkening text strokes.
  static const List<double> crispBwMatrix = <double>[
    0.52087, 1.75224, 0.17689, 0.0, -165.0,
    0.52087, 1.75224, 0.17689, 0.0, -165.0,
    0.52087, 1.75224, 0.17689, 0.0, -165.0,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ];

  static List<double> matrixForMode(ScanFilterMode mode) {
    return switch (mode) {
      ScanFilterMode.original => originalMatrix,
      ScanFilterMode.grayscale => grayscaleMatrix,
      ScanFilterMode.magicContrast => magicContrastMatrix,
      ScanFilterMode.crispBw => crispBwMatrix,
    };
  }

  static ColorFilter forMode(ScanFilterMode mode) {
    return ColorFilter.matrix(matrixForMode(mode));
  }
}
