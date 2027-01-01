import 'package:flutter/foundation.dart';

import '../localization/locale_paper_defaults.dart';

export '../localization/locale_paper_defaults.dart'
    show PdfPaperSize, defaultPaperSizeForLocale;

/// Document scan enhancement filter modes.
enum ScanFilterMode {
  original('original'),
  crispBw('crispBw'),
  magicContrast('magicContrast'),
  grayscale('grayscale');

  const ScanFilterMode(this.wireKey);
  final String wireKey;

  static ScanFilterMode fromWireKey(String key) {
    for (final mode in ScanFilterMode.values) {
      if (mode.wireKey == key || mode.name == key) return mode;
    }
    return ScanFilterMode.original;
  }
}

/// Page margin presets in PostScript points for Image/Scan-to-PDF layout.
enum PageMarginPreset {
  none(wireKey: 'none', marginPt: 0.0),
  compact(wireKey: 'compact', marginPt: 18.0),
  standard(wireKey: 'standard', marginPt: 36.0);

  const PageMarginPreset({required this.wireKey, required this.marginPt});
  final String wireKey;
  final double marginPt;

  static PageMarginPreset fromWireKey(String key) {
    for (final preset in PageMarginPreset.values) {
      if (preset.wireKey == key || preset.name == key) return preset;
    }
    return PageMarginPreset.compact;
  }
}

/// 3-tier offline PDF compression presets.
enum CompressionTier {
  /// ~200 DPI print-grade downsample (~32% size reduction).
  light200Dpi(wireKey: 'light200Dpi', targetDpi: 200),

  /// ~140 DPI + adaptive JPEG tuned for < 2 MB job/government upload portals.
  balanced140DpiPortal(wireKey: 'balanced140DpiPortal', targetDpi: 140),

  /// ~96 DPI maximum size reduction for messaging and email attachments.
  max96Dpi(wireKey: 'max96Dpi', targetDpi: 96);

  const CompressionTier({required this.wireKey, required this.targetDpi});
  final String wireKey;
  final int targetDpi;

  static CompressionTier fromWireKey(String key) {
    for (final tier in CompressionTier.values) {
      if (tier.wireKey == key || tier.name == key) return tier;
    }
    return CompressionTier.balanced140DpiPortal;
  }
}

/// Target raster image encoding format for PDF-to-Images export.
enum ExportImageFormat {
  jpg(wireKey: 'jpg', fileExtension: 'jpg'),
  png(wireKey: 'png', fileExtension: 'png');

  const ExportImageFormat({
    required this.wireKey,
    required this.fileExtension,
  });
  final String wireKey;
  final String fileExtension;

  static ExportImageFormat fromWireKey(String key) {
    for (final fmt in ExportImageFormat.values) {
      if (fmt.wireKey == key || fmt.name == key) return fmt;
    }
    return ExportImageFormat.jpg;
  }
}

/// Target raster resolution for PDF-to-Images export.
enum ExportImageDpi {
  dpi150(wireKey: 'dpi150', dpiValue: 150),
  dpi300(wireKey: 'dpi300', dpiValue: 300);

  const ExportImageDpi({required this.wireKey, required this.dpiValue});
  final String wireKey;
  final int dpiValue;

  static ExportImageDpi fromWireKey(String key) {
    for (final dpi in ExportImageDpi.values) {
      if (dpi.wireKey == key || dpi.name == key) return dpi;
    }
    return ExportImageDpi.dpi150;
  }
}

/// Normalized `[0.0..1.0]` point used for 4-corner perspective crop quads.
@immutable
class NormalizedPoint {
  const NormalizedPoint(this.x, this.y);

  final double x;
  final double y;

  /// Full-bleed clockwise crop rectangle `(0,0) -> (1,0) -> (1,1) -> (0,1)`.
  static const List<NormalizedPoint> fullPageQuad = <NormalizedPoint>[
    NormalizedPoint(0.0, 0.0),
    NormalizedPoint(1.0, 0.0),
    NormalizedPoint(1.0, 1.0),
    NormalizedPoint(0.0, 1.0),
  ];

  Map<String, Object> toMap() => <String, Object>{'x': x, 'y': y};

  factory NormalizedPoint.fromMap(Map<Object?, Object?> map) {
    return NormalizedPoint(
      (map['x'] as num?)?.toDouble() ?? 0.0,
      (map['y'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NormalizedPoint && other.x == x && other.y == y);

  @override
  int get hashCode => Object.hash(x, y);
}

/// Per-image page instructions for `imagesToPdf`.
@immutable
class SourceImagePageSpec {
  const SourceImagePageSpec({
    required this.sourcePath,
    this.filter = ScanFilterMode.original,
    this.rotationQuarterTurns = 0,
    this.cropQuadNormalized = NormalizedPoint.fullPageQuad,
  });

  final String sourcePath;
  final ScanFilterMode filter;
  final int rotationQuarterTurns;
  final List<NormalizedPoint> cropQuadNormalized;

  int get normalizedQuarterTurns => ((rotationQuarterTurns % 4) + 4) % 4;

  Map<String, Object> toMap() => <String, Object>{
        'sourcePath': sourcePath,
        'filter': filter.wireKey,
        'rotationQuarterTurns': normalizedQuarterTurns,
        'cropQuadNormalized':
            cropQuadNormalized.map((point) => point.toMap()).toList(),
      };

  factory SourceImagePageSpec.fromMap(Map<Object?, Object?> map) {
    final rawQuad = map['cropQuadNormalized'] as List<Object?>?;
    final parsedQuad = (rawQuad != null && rawQuad.length == 4)
        ? rawQuad
            .map(
              (entry) => NormalizedPoint.fromMap(
                Map<Object?, Object?>.from(entry! as Map<Object?, Object?>),
              ),
            )
            .toList(growable: false)
        : NormalizedPoint.fullPageQuad;

    return SourceImagePageSpec(
      sourcePath: map['sourcePath'] as String? ?? '',
      filter: ScanFilterMode.fromWireKey(map['filter'] as String? ?? ''),
      rotationQuarterTurns: (map['rotationQuarterTurns'] as num?)?.toInt() ?? 0,
      cropQuadNormalized: parsedQuad,
    );
  }
}

/// Request payload for converting batch images/scans into a single PDF.
@immutable
class ImagesToPdfRequest {
  const ImagesToPdfRequest({
    required this.pages,
    required this.paperSize,
    required this.outputFileName,
    this.marginPreset = PageMarginPreset.compact,
  });

  final List<SourceImagePageSpec> pages;
  final PdfPaperSize paperSize;
  final PageMarginPreset marginPreset;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'pages': pages.map((page) => page.toMap()).toList(),
        'paperSize': paperSize.wireKey,
        'marginPreset': marginPreset.wireKey,
        'marginPt': marginPreset.marginPt,
        'outputFileName': outputFileName,
      };

  factory ImagesToPdfRequest.fromMap(Map<Object?, Object?> map) {
    final rawPages = map['pages'] as List<Object?>? ?? const <Object?>[];
    return ImagesToPdfRequest(
      pages: rawPages
          .map(
            (item) => SourceImagePageSpec.fromMap(
              Map<Object?, Object?>.from(item! as Map<Object?, Object?>),
            ),
          )
          .toList(growable: false),
      paperSize: PdfPaperSize.fromWireKey(map['paperSize'] as String? ?? 'a4'),
      marginPreset: PageMarginPreset.fromWireKey(
        map['marginPreset'] as String? ?? 'compact',
      ),
      outputFileName: map['outputFileName'] as String? ?? 'document.pdf',
    );
  }
}

/// Request payload for 3-tier offline PDF compression.
@immutable
class CompressPdfRequest {
  const CompressPdfRequest({
    required this.inputPath,
    required this.tier,
    required this.outputFileName,
  });

  final String inputPath;
  final CompressionTier tier;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'inputPath': inputPath,
        'tier': tier.wireKey,
        'targetDpi': tier.targetDpi,
        'outputFileName': outputFileName,
      };

  factory CompressPdfRequest.fromMap(Map<Object?, Object?> map) {
    return CompressPdfRequest(
      inputPath: map['inputPath'] as String? ?? '',
      tier: CompressionTier.fromWireKey(map['tier'] as String? ?? ''),
      outputFileName: map['outputFileName'] as String? ?? 'compressed.pdf',
    );
  }
}

/// Result metrics returned after offline PDF compression completes.
@immutable
class CompressPdfResult {
  const CompressPdfResult({
    required this.outputPath,
    required this.beforeBytes,
    required this.afterBytes,
    required this.pageCount,
  });

  final String outputPath;
  final int beforeBytes;
  final int afterBytes;
  final int pageCount;

  int get savedBytes => beforeBytes > afterBytes ? beforeBytes - afterBytes : 0;

  double get savedPercentage =>
      beforeBytes <= 0 ? 0.0 : (savedBytes / beforeBytes) * 100.0;

  Map<String, Object> toMap() => <String, Object>{
        'outputPath': outputPath,
        'beforeBytes': beforeBytes,
        'afterBytes': afterBytes,
        'pageCount': pageCount,
      };

  factory CompressPdfResult.fromMap(Map<Object?, Object?> map) {
    return CompressPdfResult(
      outputPath: map['outputPath'] as String? ?? '',
      beforeBytes: (map['beforeBytes'] as num?)?.toInt() ?? 0,
      afterBytes: (map['afterBytes'] as num?)?.toInt() ?? 0,
      pageCount: (map['pageCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Request payload for merging multiple ordered PDFs into one output file.
@immutable
class MergePdfsRequest {
  const MergePdfsRequest({
    required this.inputPaths,
    required this.outputFileName,
  });

  final List<String> inputPaths;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'inputPaths': inputPaths,
        'outputFileName': outputFileName,
      };

  factory MergePdfsRequest.fromMap(Map<Object?, Object?> map) {
    final rawPaths = map['inputPaths'] as List<Object?>? ?? const <Object?>[];
    return MergePdfsRequest(
      inputPaths: rawPaths.map((e) => e.toString()).toList(growable: false),
      outputFileName: map['outputFileName'] as String? ?? 'merged.pdf',
    );
  }
}

/// Single page selection & clockwise rotation spec (`0`, `90`, `180`, `270`).
@immutable
class PageManipulationSpec {
  const PageManipulationSpec({
    required this.sourcePageIndex,
    this.rotationDegrees = 0,
  });

  final int sourcePageIndex;
  final int rotationDegrees;

  int get normalizedRotationDegrees {
    final mod = ((rotationDegrees % 360) + 360) % 360;
    if (mod == 90 || mod == 180 || mod == 270) return mod;
    return 0;
  }

  Map<String, Object> toMap() => <String, Object>{
        'sourcePageIndex': sourcePageIndex,
        'rotationDegrees': normalizedRotationDegrees,
      };

  factory PageManipulationSpec.fromMap(Map<Object?, Object?> map) {
    return PageManipulationSpec(
      sourcePageIndex: (map['sourcePageIndex'] as num?)?.toInt() ?? 0,
      rotationDegrees: (map['rotationDegrees'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Request payload for splitting, reordering, deleting, or rotating pages.
@immutable
class OrganizePdfRequest {
  const OrganizePdfRequest({
    required this.inputPath,
    required this.keptPages,
    required this.outputFileName,
  });

  final String inputPath;
  final List<PageManipulationSpec> keptPages;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'inputPath': inputPath,
        'keptPages': keptPages.map((spec) => spec.toMap()).toList(),
        'outputFileName': outputFileName,
      };

  factory OrganizePdfRequest.fromMap(Map<Object?, Object?> map) {
    final rawPages = map['keptPages'] as List<Object?>? ?? const <Object?>[];
    return OrganizePdfRequest(
      inputPath: map['inputPath'] as String? ?? '',
      keptPages: rawPages
          .map(
            (item) => PageManipulationSpec.fromMap(
              Map<Object?, Object?>.from(item! as Map<Object?, Object?>),
            ),
          )
          .toList(growable: false),
      outputFileName: map['outputFileName'] as String? ?? 'organized.pdf',
    );
  }
}

/// Request payload for rendering PDF pages into high-DPI JPG or PNG files.
@immutable
class PdfToImagesRequest {
  const PdfToImagesRequest({
    required this.inputPath,
    this.dpi = ExportImageDpi.dpi150,
    this.format = ExportImageFormat.jpg,
    this.pageIndices,
  });

  final String inputPath;
  final ExportImageDpi dpi;
  final ExportImageFormat format;
  final List<int>? pageIndices;

  Map<String, Object?> toMap() => <String, Object?>{
        'inputPath': inputPath,
        'dpi': dpi.wireKey,
        'dpiValue': dpi.dpiValue,
        'format': format.wireKey,
        'pageIndices': pageIndices,
      };

  factory PdfToImagesRequest.fromMap(Map<Object?, Object?> map) {
    final rawIndices = map['pageIndices'] as List<Object?>?;
    return PdfToImagesRequest(
      inputPath: map['inputPath'] as String? ?? '',
      dpi: ExportImageDpi.fromWireKey(map['dpi'] as String? ?? 'dpi150'),
      format: ExportImageFormat.fromWireKey(map['format'] as String? ?? 'jpg'),
      pageIndices: rawIndices
          ?.map((e) => (e! as num).toInt())
          .toList(growable: false),
    );
  }
}

/// Exported image file paths produced by `pdfToImages`.
@immutable
class PdfToImagesResult {
  const PdfToImagesResult({required this.imagePaths});

  final List<String> imagePaths;

  Map<String, Object> toMap() => <String, Object>{
        'imagePaths': imagePaths,
      };

  factory PdfToImagesResult.fromMap(Map<Object?, Object?> map) {
    final raw = map['imagePaths'] as List<Object?>? ?? const <Object?>[];
    return PdfToImagesResult(
      imagePaths: raw.map((e) => e.toString()).toList(growable: false),
    );
  }
}

/// Normalized `[0.0..1.0]` placement spec for burning a signature or Hanko stamp
/// directly into a target PDF page.
@immutable
class PdfOverlayStampSpec {
  const PdfOverlayStampSpec({
    required this.pageIndex,
    required this.normalizedLeft,
    required this.normalizedTop,
    required this.normalizedWidth,
    required this.normalizedHeight,
    required this.pngBytes,
    this.rotationDegrees = 0.0,
  });

  final int pageIndex;
  final double normalizedLeft;
  final double normalizedTop;
  final double normalizedWidth;
  final double normalizedHeight;
  final Uint8List pngBytes;
  final double rotationDegrees;

  Map<String, Object> toMap() => <String, Object>{
        'pageIndex': pageIndex,
        'normalizedLeft': normalizedLeft,
        'normalizedTop': normalizedTop,
        'normalizedWidth': normalizedWidth,
        'normalizedHeight': normalizedHeight,
        'pngBytes': pngBytes,
        'rotationDegrees': rotationDegrees,
      };

  factory PdfOverlayStampSpec.fromMap(Map<Object?, Object?> map) {
    final rawBytes = map['pngBytes'];
    final bytes = rawBytes is Uint8List
        ? rawBytes
        : rawBytes is List<int>
            ? Uint8List.fromList(rawBytes)
            : Uint8List(0);
    return PdfOverlayStampSpec(
      pageIndex: (map['pageIndex'] as num?)?.toInt() ?? 0,
      normalizedLeft: (map['normalizedLeft'] as num?)?.toDouble() ?? 0.0,
      normalizedTop: (map['normalizedTop'] as num?)?.toDouble() ?? 0.0,
      normalizedWidth: (map['normalizedWidth'] as num?)?.toDouble() ?? 0.2,
      normalizedHeight: (map['normalizedHeight'] as num?)?.toDouble() ?? 0.1,
      pngBytes: bytes,
      rotationDegrees: (map['rotationDegrees'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Request payload for permanently flattening vector signatures & Hanko seals.
@immutable
class BurnInOverlaysRequest {
  const BurnInOverlaysRequest({
    required this.inputPath,
    required this.overlays,
    required this.outputFileName,
  });

  final String inputPath;
  final List<PdfOverlayStampSpec> overlays;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'inputPath': inputPath,
        'overlays': overlays.map((overlay) => overlay.toMap()).toList(),
        'outputFileName': outputFileName,
      };

  factory BurnInOverlaysRequest.fromMap(Map<Object?, Object?> map) {
    final rawOverlays = map['overlays'] as List<Object?>? ?? const <Object?>[];
    return BurnInOverlaysRequest(
      inputPath: map['inputPath'] as String? ?? '',
      overlays: rawOverlays
          .map(
            (entry) => PdfOverlayStampSpec.fromMap(
              Map<Object?, Object?>.from(entry! as Map<Object?, Object?>),
            ),
          )
          .toList(growable: false),
      outputFileName: map['outputFileName'] as String? ?? 'signed.pdf',
    );
  }
}

/// Request payload for offline AES PDF encryption.
@immutable
class PasswordProtectRequest {
  const PasswordProtectRequest({
    required this.inputPath,
    required this.userPassword,
    required this.outputFileName,
    this.ownerPassword,
  });

  final String inputPath;
  final String userPassword;
  final String? ownerPassword;
  final String outputFileName;

  String get effectiveOwnerPassword =>
      (ownerPassword != null && ownerPassword!.isNotEmpty)
          ? ownerPassword!
          : userPassword;

  Map<String, Object> toMap() => <String, Object>{
        'inputPath': inputPath,
        'userPassword': userPassword,
        'ownerPassword': effectiveOwnerPassword,
        'outputFileName': outputFileName,
      };

  factory PasswordProtectRequest.fromMap(Map<Object?, Object?> map) {
    return PasswordProtectRequest(
      inputPath: map['inputPath'] as String? ?? '',
      userPassword: map['userPassword'] as String? ?? '',
      ownerPassword: map['ownerPassword'] as String?,
      outputFileName: map['outputFileName'] as String? ?? 'locked.pdf',
    );
  }
}

/// Request payload for decrypting a password-protected PDF.
@immutable
class UnlockPdfRequest {
  const UnlockPdfRequest({
    required this.inputPath,
    required this.password,
    required this.outputFileName,
  });

  final String inputPath;
  final String password;
  final String outputFileName;

  Map<String, Object> toMap() => <String, Object>{
        'inputPath': inputPath,
        'password': password,
        'outputFileName': outputFileName,
      };

  factory UnlockPdfRequest.fromMap(Map<Object?, Object?> map) {
    return UnlockPdfRequest(
      inputPath: map['inputPath'] as String? ?? '',
      password: map['password'] as String? ?? '',
      outputFileName: map['outputFileName'] as String? ?? 'unlocked.pdf',
    );
  }
}

/// Summary metadata of an inspected or newly produced PDF file.
@immutable
class PdfDocumentInfo {
  const PdfDocumentInfo({
    required this.path,
    required this.pageCount,
    required this.fileSizeBytes,
    required this.isEncrypted,
    required this.firstPageWidthPt,
    required this.firstPageHeightPt,
  });

  final String path;
  final int pageCount;
  final int fileSizeBytes;
  final bool isEncrypted;
  final double firstPageWidthPt;
  final double firstPageHeightPt;

  Map<String, Object> toMap() => <String, Object>{
        'path': path,
        'pageCount': pageCount,
        'fileSizeBytes': fileSizeBytes,
        'isEncrypted': isEncrypted,
        'firstPageWidthPt': firstPageWidthPt,
        'firstPageHeightPt': firstPageHeightPt,
      };

  factory PdfDocumentInfo.fromMap(Map<Object?, Object?> map) {
    return PdfDocumentInfo(
      path: map['path'] as String? ?? '',
      pageCount: (map['pageCount'] as num?)?.toInt() ?? 0,
      fileSizeBytes: (map['fileSizeBytes'] as num?)?.toInt() ?? 0,
      isEncrypted: map['isEncrypted'] as bool? ?? false,
      firstPageWidthPt: (map['firstPageWidthPt'] as num?)?.toDouble() ?? 595.28,
      firstPageHeightPt:
          (map['firstPageHeightPt'] as num?)?.toDouble() ?? 841.89,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PdfDocumentInfo &&
        other.path == path &&
        other.pageCount == pageCount &&
        other.fileSizeBytes == fileSizeBytes &&
        other.isEncrypted == isEncrypted &&
        other.firstPageWidthPt == firstPageWidthPt &&
        other.firstPageHeightPt == firstPageHeightPt;
  }

  @override
  int get hashCode => Object.hash(
        path,
        pageCount,
        fileSizeBytes,
        isEncrypted,
        firstPageWidthPt,
        firstPageHeightPt,
      );
}

/// Structured exception thrown across native Swift/Kotlin and Dart PDF engines.
@immutable
class NativePdfException implements Exception {
  const NativePdfException({
    required this.code,
    required this.message,
    this.details,
  });

  static const String invalidArgs = 'INVALID_ARGS';
  static const String invalidArgument = invalidArgs;
  static const String fileNotFound = 'FILE_NOT_FOUND';
  static const String passwordRequired = 'PASSWORD_REQUIRED';
  static const String invalidPassword = 'INVALID_PASSWORD';
  static const String corruptPdf = 'CORRUPT_PDF';
  static const String scannerUnavailable = 'SCANNER_UNAVAILABLE';
  static const String cancelled = 'CANCELLED';
  static const String ioError = 'IO_ERROR';

  final String code;
  final String message;
  final Object? details;

  @override
  String toString() => 'NativePdfException($code): $message';
}
