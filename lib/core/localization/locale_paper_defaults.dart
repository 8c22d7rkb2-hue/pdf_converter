import 'dart:ui';

/// Supported PDF page dimensions in standard PostScript points (1 pt = 1/72 in).
enum PdfPaperSize {
  /// ISO 216 A4: 210 × 297 mm -> 595.28 × 841.89 pt.
  a4(wireKey: 'a4', widthPt: 595.28, heightPt: 841.89),

  /// North American US Letter: 8.5 × 11 in -> 612.0 × 792.0 pt.
  usLetter(wireKey: 'usLetter', widthPt: 612.0, heightPt: 792.0),

  /// Adapts each PDF page box directly to the source image's aspect dimensions.
  fitImage(wireKey: 'fitImage', widthPt: null, heightPt: null);

  const PdfPaperSize({
    required this.wireKey,
    required this.widthPt,
    required this.heightPt,
  });

  final String wireKey;
  final double? widthPt;
  final double? heightPt;

  bool get hasFixedDimensions => widthPt != null && heightPt != null;

  Size? get dimensionsPt =>
      hasFixedDimensions ? Size(widthPt!, heightPt!) : null;

  static PdfPaperSize fromWireKey(String key) {
    for (final candidate in PdfPaperSize.values) {
      if (candidate.wireKey == key || candidate.name == key) {
        return candidate;
      }
    }
    return PdfPaperSize.a4;
  }
}

/// Returns the smart regional default paper size for [locale]:
/// - `en` -> [PdfPaperSize.usLetter] (612.0 × 792.0 pt)
/// - `ja`, `de`, `ar`, and all fallbacks -> [PdfPaperSize.a4] (595.28 × 841.89 pt)
PdfPaperSize defaultPaperSizeForLocale(Locale locale) {
  if (locale.languageCode.toLowerCase() == 'en') {
    return PdfPaperSize.usLetter;
  }
  return PdfPaperSize.a4;
}
