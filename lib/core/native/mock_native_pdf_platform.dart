import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'native_pdf_models.dart';
import 'native_pdf_platform.dart';

/// Immutable record of an operation invoked on [MockNativePdfPlatform].
class MockPdfCallRecord {
  const MockPdfCallRecord({
    required this.operation,
    required this.arguments,
  });

  final String operation;
  final Map<String, Object?> arguments;
}

class _MockPdfMetadata {
  const _MockPdfMetadata({
    required this.path,
    required this.pageCount,
    required this.fileSizeBytes,
    required this.isEncrypted,
    required this.firstPageWidthPt,
    required this.firstPageHeightPt,
    this.userPassword,
    this.ownerPassword,
  });

  final String path;
  final int pageCount;
  final int fileSizeBytes;
  final bool isEncrypted;
  final double firstPageWidthPt;
  final double firstPageHeightPt;
  final String? userPassword;
  final String? ownerPassword;

  bool matchesPassword(String? candidate) {
    if (!isEncrypted) return true;
    if (candidate == null || candidate.isEmpty) return false;
    return candidate == userPassword || candidate == ownerPassword;
  }

  PdfDocumentInfo toDocumentInfo() => PdfDocumentInfo(
        path: path,
        pageCount: pageCount,
        fileSizeBytes: fileSizeBytes,
        isEncrypted: isEncrypted,
        firstPageWidthPt: firstPageWidthPt,
        firstPageHeightPt: firstPageHeightPt,
      );
}

/// Deterministic, fast in-memory + temp-file mock implementation of [NativePdfPlatform]
/// for unit and widget tests across Phases 1–7.
class MockNativePdfPlatform extends NativePdfPlatform {
  MockNativePdfPlatform({
    Directory? workingDirectory,
    this.simulatedScanPageCount = 2,
    this.simulateScannerUnavailable = false,
    this.simulateScanCancelled = false,
  }) : _workingDirectory = workingDirectory ??
            Directory.systemTemp.createTempSync('scanbinder_mock_pdf_');

  final Directory _workingDirectory;
  int simulatedScanPageCount;
  bool simulateScannerUnavailable;
  bool simulateScanCancelled;
  int? nextCompressedSizeOverrideBytes;

  final List<MockPdfCallRecord> callLog = <MockPdfCallRecord>[];
  final List<String> savedGalleryImagePaths = <String>[];
  final Map<String, _MockPdfMetadata> _registry = <String, _MockPdfMetadata>{};
  final Set<String> _corruptPaths = <String>{};
  final StreamController<double> _progressController =
      StreamController<double>.broadcast();
  int _outputSequence = 0;

  Directory get workingDirectory => _workingDirectory;

  /// Deterministic valid 1×1 transparent/slate PNG payload (67 bytes).
  static final Uint8List deterministic1x1PngBytes = Uint8List.fromList(
    const <int>[
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR length + type
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1 dimensions
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, // 8-bit RGBA + CRC
      0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, // IDAT length + type
      0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01,
      0x0D, 0x0A, 0x2D, 0xB4, // IDAT CRC
      0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, // IEND
      0xAE, 0x42, 0x60, 0x82,
    ],
  );

  /// Minimal valid JPEG SOI + APP0 + EOI byte payload for `.jpg` test exports.
  static final Uint8List deterministicMinimalJpgBytes = Uint8List.fromList(
    const <int>[
      0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46,
      0x49, 0x46, 0x00, 0x01, 0x01, 0x00, 0x00, 0x01,
      0x00, 0x01, 0x00, 0x00, 0xFF, 0xD9,
    ],
  );

  @override
  Stream<double> get operationProgressStream => _progressController.stream;

  /// Marks [path] so subsequent operations throw `CORRUPT_PDF`.
  void markPathCorrupt(String path) {
    _corruptPaths.add(_normalizeKey(path));
  }

  /// Helper for tests to seed a realistic valid `%PDF-1.4` file of exact byte length.
  Future<PdfDocumentInfo> seedSamplePdf({
    String fileName = 'seed_sample.pdf',
    int pageCount = 4,
    int targetSizeBytes = 3200000,
    PdfPaperSize paperSize = PdfPaperSize.a4,
  }) async {
    final widthPt = paperSize.widthPt ?? 595.28;
    final heightPt = paperSize.heightPt ?? 841.89;
    return _writeMockPdf(
      outputFileName: fileName,
      pageCount: pageCount,
      widthPt: widthPt,
      heightPt: heightPt,
      targetSizeBytes: targetSizeBytes,
      isEncrypted: false,
    );
  }

  @override
  Future<List<String>> scanDocumentsWithCamera({int maxPages = 24}) async {
    _record('scanDocumentsWithCamera', <String, Object?>{'maxPages': maxPages});
    if (simulateScannerUnavailable) {
      throw const NativePdfException(
        code: NativePdfException.scannerUnavailable,
        message: 'Native document scanner is unavailable on this device.',
      );
    }
    if (simulateScanCancelled) {
      throw const NativePdfException(
        code: NativePdfException.cancelled,
        message: 'Document scan cancelled by user.',
      );
    }

    _emitProgress(<double>[0.3, 1.0]);
    final count = math.max(1, math.min(maxPages, simulatedScanPageCount));
    final paths = <String>[];
    for (var i = 0; i < count; i++) {
      final path = _allocateFilePath('scan_page_${i + 1}.png');
      File(path).writeAsBytesSync(deterministic1x1PngBytes, flush: true);
      paths.add(path);
    }
    return paths;
  }

  @override
  Future<PdfDocumentInfo> inspectPdf(String path, {String? password}) async {
    _record('inspectPdf', <String, Object?>{'path': path, 'password': password});
    final meta = _resolveExistingPdf(path);
    _verifyUnlockedOrAuthorized(meta, password);
    return meta.toDocumentInfo();
  }

  @override
  Future<Uint8List> renderPageThumbnail({
    required String path,
    required int pageIndex,
    int widthPx = 360,
    String? password,
  }) async {
    _record('renderPageThumbnail', <String, Object?>{
      'path': path,
      'pageIndex': pageIndex,
      'widthPx': widthPx,
      'password': password,
    });
    final meta = _resolveExistingPdf(path);
    _verifyUnlockedOrAuthorized(meta, password);
    if (pageIndex < 0 || pageIndex >= meta.pageCount) {
      throw NativePdfException(
        code: NativePdfException.invalidArgument,
        message:
            'Page index $pageIndex out of bounds for ${meta.pageCount}-page PDF.',
      );
    }
    return Uint8List.fromList(deterministic1x1PngBytes);
  }

  @override
  Future<PdfDocumentInfo> imagesToPdf(ImagesToPdfRequest request) async {
    _record('imagesToPdf', request.toMap());
    if (request.pages.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgument,
        message: 'imagesToPdf requires at least one source image page.',
      );
    }

    _emitProgress(<double>[0.25, 0.65, 1.0]);
    final first = request.pages.first;
    final rotatedOdd = first.normalizedQuarterTurns.isOdd;
    final baseW = request.paperSize.widthPt ?? 600.0;
    final baseH = request.paperSize.heightPt ?? 800.0;
    final widthPt = rotatedOdd ? baseH : baseW;
    final heightPt = rotatedOdd ? baseW : baseH;

    // Realistic photo-PDF size (~640 KB per page) so 3-tier compression tests
    // have authentic multi-megabyte byte counts to shrink.
    final targetBytes = request.pages.length * 640000;

    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: request.pages.length,
      widthPt: widthPt,
      heightPt: heightPt,
      targetSizeBytes: targetBytes,
      isEncrypted: false,
    );
  }

  @override
  Future<CompressPdfResult> compressPdf(CompressPdfRequest request) async {
    _record('compressPdf', request.toMap());
    final source = _resolveExistingPdf(request.inputPath);
    if (source.isEncrypted) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'Unlock encrypted PDF before compressing.',
      );
    }

    _emitProgress(<double>[0.25, 0.70, 1.0]);
    final beforeBytes = source.fileSizeBytes;

    // Deterministic ratios per Step 6.4:
    // - light200Dpi: 32% saved (retain 68%)
    // - balanced140DpiPortal: 78% saved (retain 22%) & strictly < 2 MB
    // - max96Dpi: 89% saved (retain 11%)
    int desiredAfter;
    switch (request.tier) {
      case CompressionTier.light200Dpi:
        desiredAfter = (beforeBytes * 0.68).round();
      case CompressionTier.balanced140DpiPortal:
        desiredAfter = math.min((beforeBytes * 0.22).round(), 1850000);
      case CompressionTier.max96Dpi:
        desiredAfter = (beforeBytes * 0.11).round();
    }

    if (nextCompressedSizeOverrideBytes != null) {
      desiredAfter = nextCompressedSizeOverrideBytes!;
      nextCompressedSizeOverrideBytes = null;
    }

    final outputInfo = await _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: source.pageCount,
      widthPt: source.firstPageWidthPt,
      heightPt: source.firstPageHeightPt,
      targetSizeBytes: desiredAfter,
      isEncrypted: false,
    );

    return CompressPdfResult(
      outputPath: outputInfo.path,
      beforeBytes: beforeBytes,
      afterBytes: outputInfo.fileSizeBytes,
      pageCount: outputInfo.pageCount,
    );
  }

  @override
  Future<PdfDocumentInfo> mergePdfs(MergePdfsRequest request) async {
    _record('mergePdfs', request.toMap());
    if (request.inputPaths.length < 2) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgument,
        message: 'mergePdfs requires at least 2 input PDF paths.',
      );
    }

    var totalPages = 0;
    var totalBytes = 0;
    double? firstW;
    double? firstH;

    for (final path in request.inputPaths) {
      final meta = _resolveExistingPdf(path);
      if (meta.isEncrypted) {
        throw const NativePdfException(
          code: NativePdfException.passwordRequired,
          message: 'Cannot merge password-locked PDF without unlocking first.',
        );
      }
      totalPages += meta.pageCount;
      totalBytes += meta.fileSizeBytes;
      firstW ??= meta.firstPageWidthPt;
      firstH ??= meta.firstPageHeightPt;
    }

    _emitProgress(<double>[0.4, 1.0]);
    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: totalPages,
      widthPt: firstW ?? 595.28,
      heightPt: firstH ?? 841.89,
      targetSizeBytes: totalBytes,
      isEncrypted: false,
    );
  }

  @override
  Future<PdfDocumentInfo> organizePdf(OrganizePdfRequest request) async {
    _record('organizePdf', request.toMap());
    if (request.keptPages.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgument,
        message: 'organizePdf requires at least one kept page.',
      );
    }

    final source = _resolveExistingPdf(request.inputPath);
    if (source.isEncrypted) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'Cannot organize password-locked PDF without unlocking first.',
      );
    }

    for (final spec in request.keptPages) {
      if (spec.sourcePageIndex < 0 ||
          spec.sourcePageIndex >= source.pageCount) {
        throw NativePdfException(
          code: NativePdfException.invalidArgument,
          message:
              'Page index ${spec.sourcePageIndex} is outside 0..${source.pageCount - 1}.',
        );
      }
    }

    final firstRotation = request.keptPages.first.normalizedRotationDegrees;
    final swapAxes = firstRotation == 90 || firstRotation == 270;
    final widthPt =
        swapAxes ? source.firstPageHeightPt : source.firstPageWidthPt;
    final heightPt =
        swapAxes ? source.firstPageWidthPt : source.firstPageHeightPt;

    final perPageBytes =
        math.max(1024, (source.fileSizeBytes / source.pageCount).round());

    _emitProgress(<double>[0.5, 1.0]);
    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: request.keptPages.length,
      widthPt: widthPt,
      heightPt: heightPt,
      targetSizeBytes: perPageBytes * request.keptPages.length,
      isEncrypted: false,
    );
  }

  @override
  Future<PdfToImagesResult> pdfToImages(PdfToImagesRequest request) async {
    _record('pdfToImages', request.toMap());
    final source = _resolveExistingPdf(request.inputPath);
    if (source.isEncrypted) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'Unlock encrypted PDF before exporting pages to images.',
      );
    }

    final indices = (request.pageIndices == null || request.pageIndices!.isEmpty)
        ? List<int>.generate(source.pageCount, (index) => index)
        : request.pageIndices!;

    for (final index in indices) {
      if (index < 0 || index >= source.pageCount) {
        throw NativePdfException(
          code: NativePdfException.invalidArgument,
          message: 'Page index $index out of range.',
        );
      }
    }

    _emitProgress(<double>[0.35, 0.80, 1.0]);
    final payload = request.format == ExportImageFormat.png
        ? deterministic1x1PngBytes
        : deterministicMinimalJpgBytes;

    final paths = <String>[];
    for (final pageIndex in indices) {
      final outPath = _allocateFilePath(
        'page_${pageIndex + 1}_${request.dpi.dpiValue}dpi.${request.format.fileExtension}',
      );
      File(outPath).writeAsBytesSync(payload, flush: true);
      paths.add(outPath);
    }

    return PdfToImagesResult(imagePaths: paths);
  }

  @override
  Future<PdfDocumentInfo> burnInOverlays(BurnInOverlaysRequest request) async {
    _record('burnInOverlays', request.toMap());
    if (request.overlays.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgument,
        message: 'burnInOverlays requires at least one overlay stamp.',
      );
    }

    final source = _resolveExistingPdf(request.inputPath);
    if (source.isEncrypted) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'Unlock encrypted PDF before burning in signatures or seals.',
      );
    }

    var extraBytes = 0;
    for (final overlay in request.overlays) {
      if (overlay.pageIndex < 0 || overlay.pageIndex >= source.pageCount) {
        throw NativePdfException(
          code: NativePdfException.invalidArgument,
          message: 'Overlay pageIndex ${overlay.pageIndex} out of bounds.',
        );
      }
      extraBytes += overlay.pngBytes.length;
    }

    _emitProgress(<double>[0.5, 1.0]);
    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: source.pageCount,
      widthPt: source.firstPageWidthPt,
      heightPt: source.firstPageHeightPt,
      targetSizeBytes: source.fileSizeBytes + extraBytes,
      isEncrypted: false,
    );
  }

  @override
  Future<PdfDocumentInfo> lockPdfWithPassword(
    PasswordProtectRequest request,
  ) async {
    _record('lockPdfWithPassword', request.toMap());
    if (request.userPassword.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgument,
        message: 'User password must not be empty.',
      );
    }

    final source = _resolveExistingPdf(request.inputPath);
    if (source.isEncrypted) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'PDF is already encrypted.',
      );
    }

    _emitProgress(<double>[0.5, 1.0]);
    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: source.pageCount,
      widthPt: source.firstPageWidthPt,
      heightPt: source.firstPageHeightPt,
      targetSizeBytes: source.fileSizeBytes + 256,
      isEncrypted: true,
      userPassword: request.userPassword,
      ownerPassword: request.effectiveOwnerPassword,
    );
  }

  @override
  Future<PdfDocumentInfo> unlockPdfWithPassword(
    UnlockPdfRequest request,
  ) async {
    _record('unlockPdfWithPassword', request.toMap());
    if (request.password.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'Password is required to unlock this PDF.',
      );
    }

    final source = _resolveExistingPdf(request.inputPath);
    if (!source.matchesPassword(request.password)) {
      throw const NativePdfException(
        code: NativePdfException.invalidPassword,
        message: 'Incorrect PDF password.',
      );
    }

    _emitProgress(<double>[0.5, 1.0]);
    return _writeMockPdf(
      outputFileName: request.outputFileName,
      pageCount: source.pageCount,
      widthPt: source.firstPageWidthPt,
      heightPt: source.firstPageHeightPt,
      targetSizeBytes: math.max(512, source.fileSizeBytes - 256),
      isEncrypted: false,
    );
  }

  @override
  Future<int> saveImagesToGallery(List<String> imagePaths) async {
    _record('saveImagesToGallery', <String, Object?>{'imagePaths': imagePaths});
    if (imagePaths.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message: 'saveImagesToGallery requires at least one image path.',
      );
    }
    for (final path in imagePaths) {
      if (!File(path).existsSync()) {
        throw NativePdfException(
          code: NativePdfException.fileNotFound,
          message: 'Image file does not exist at path: $path',
        );
      }
    }
    _emitProgress(<double>[0.5, 1.0]);
    savedGalleryImagePaths.addAll(imagePaths);
    return imagePaths.length;
  }

  /// Releases the progress broadcast controller and optional temp files.
  Future<void> dispose({bool deleteTempFiles = false}) async {
    await _progressController.close();
    if (deleteTempFiles && _workingDirectory.existsSync()) {
      _workingDirectory.deleteSync(recursive: true);
    }
  }

  void _record(String operation, Map<String, Object?> arguments) {
    callLog.add(MockPdfCallRecord(operation: operation, arguments: arguments));
  }

  void _emitProgress(List<double> milestones) {
    if (_progressController.isClosed) return;
    for (final value in milestones) {
      _progressController.add(value.clamp(0.0, 1.0));
    }
  }

  void _verifyUnlockedOrAuthorized(_MockPdfMetadata meta, String? password) {
    if (!meta.isEncrypted) return;
    if (password == null || password.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.passwordRequired,
        message: 'This PDF is password-protected.',
      );
    }
    if (!meta.matchesPassword(password)) {
      throw const NativePdfException(
        code: NativePdfException.invalidPassword,
        message: 'Invalid PDF password.',
      );
    }
  }

  _MockPdfMetadata _resolveExistingPdf(String path) {
    final key = _normalizeKey(path);
    if (_corruptPaths.contains(key)) {
      throw const NativePdfException(
        code: NativePdfException.corruptPdf,
        message: 'The PDF file header or cross-reference table is corrupt.',
      );
    }

    final registered = _registry[key];
    if (registered != null) {
      return registered;
    }

    final file = File(path);
    if (!file.existsSync()) {
      throw NativePdfException(
        code: NativePdfException.fileNotFound,
        message: 'PDF file does not exist at path: $path',
      );
    }

    final bytes = file.readAsBytesSync();
    if (bytes.length < 5 ||
        ascii.decode(bytes.sublist(0, 5), allowInvalid: true) != '%PDF-') {
      throw const NativePdfException(
        code: NativePdfException.corruptPdf,
        message: 'File does not start with a valid %PDF- header.',
      );
    }

    // Parse embedded mock PDF metadata when a file was copied to a new path.
    final headerProbe = utf8.decode(
      bytes.sublist(0, math.min(bytes.length, 4096)),
      allowMalformed: true,
    );
    final countMatch = RegExp(r'/Count\s+(\d+)').firstMatch(headerProbe);
    final mediaBoxMatch = RegExp(
      r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
    ).firstMatch(headerProbe);
    final isEncrypted = headerProbe.contains('%MockEncryptedFlag true');
    final pwdMatch =
        RegExp(r'%MockCredentials\s+([^\r\n|]*)\|([^\r\n]*)').firstMatch(
      headerProbe,
    );

    final fallback = _MockPdfMetadata(
      path: file.path,
      pageCount: int.tryParse(countMatch?.group(1) ?? '') ?? 1,
      fileSizeBytes: bytes.length,
      isEncrypted: isEncrypted,
      firstPageWidthPt:
          double.tryParse(mediaBoxMatch?.group(1) ?? '') ?? 595.28,
      firstPageHeightPt:
          double.tryParse(mediaBoxMatch?.group(2) ?? '') ?? 841.89,
      userPassword: pwdMatch?.group(1),
      ownerPassword: pwdMatch?.group(2),
    );
    _registry[key] = fallback;
    return fallback;
  }

  Future<PdfDocumentInfo> _writeMockPdf({
    required String outputFileName,
    required int pageCount,
    required double widthPt,
    required double heightPt,
    required int targetSizeBytes,
    required bool isEncrypted,
    String? userPassword,
    String? ownerPassword,
  }) async {
    final cleanName = outputFileName.toLowerCase().endsWith('.pdf')
        ? outputFileName
        : '$outputFileName.pdf';
    final path = _allocateFilePath(cleanName);
    final payload = _buildMinimalValidPdfBytes(
      pageCount: pageCount,
      widthPt: widthPt,
      heightPt: heightPt,
      targetSizeBytes: targetSizeBytes,
      isEncrypted: isEncrypted,
      userPassword: userPassword,
      ownerPassword: ownerPassword,
    );
    File(path).writeAsBytesSync(payload, flush: true);

    final meta = _MockPdfMetadata(
      path: path,
      pageCount: pageCount,
      fileSizeBytes: payload.length,
      isEncrypted: isEncrypted,
      firstPageWidthPt: widthPt,
      firstPageHeightPt: heightPt,
      userPassword: userPassword,
      ownerPassword: ownerPassword,
    );
    _registry[_normalizeKey(path)] = meta;
    return meta.toDocumentInfo();
  }

  String _allocateFilePath(String fileName) {
    if (!_workingDirectory.existsSync()) {
      _workingDirectory.createSync(recursive: true);
    }
    _outputSequence += 1;
    final sanitized = p.basename(fileName);
    return p.join(_workingDirectory.path, '${_outputSequence}_$sanitized');
  }

  String _normalizeKey(String path) => p.normalize(path).toLowerCase();

  /// Builds a valid minimal `%PDF-1.4` document padded with PDF comment lines
  /// to match [targetSizeBytes] so size & compression assertions are exact.
  static Uint8List _buildMinimalValidPdfBytes({
    required int pageCount,
    required double widthPt,
    required double heightPt,
    required int targetSizeBytes,
    required bool isEncrypted,
    String? userPassword,
    String? ownerPassword,
  }) {
    final w = widthPt.toStringAsFixed(2);
    final h = heightPt.toStringAsFixed(2);
    final kidsBuffer = StringBuffer();
    for (var i = 0; i < pageCount; i++) {
      if (i > 0) kidsBuffer.write(' ');
      kidsBuffer.write('${3 + i} 0 R');
    }

    final sb = StringBuffer()
      ..writeln('%PDF-1.4')
      ..writeln('%\u00E2\u00E3\u00CF\u00D3')
      ..writeln('1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj')
      ..writeln(
        '2 0 obj << /Type /Pages /Count $pageCount /Kids [${kidsBuffer.toString()}] >> endobj',
      );

    for (var i = 0; i < pageCount; i++) {
      sb.writeln(
        '${3 + i} 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 $w $h] >> endobj',
      );
    }

    if (isEncrypted) {
      sb.writeln('%MockEncryptedFlag true');
      if (userPassword != null) {
        sb.writeln('%MockCredentials $userPassword|${ownerPassword ?? userPassword}');
      }
    }

    const trailer = 'trailer << /Root 1 0 R >>\n%%EOF\n';
    final headerBytes = utf8.encode(sb.toString());
    final trailerBytes = ascii.encode(trailer);
    final minimumTotal = headerBytes.length + trailerBytes.length;

    if (targetSizeBytes <= minimumTotal) {
      final combined = Uint8List(minimumTotal);
      combined.setRange(0, headerBytes.length, headerBytes);
      combined.setRange(headerBytes.length, minimumTotal, trailerBytes);
      return combined;
    }

    final totalLength = targetSizeBytes;
    final padLength = totalLength - minimumTotal;
    final out = Uint8List(totalLength);
    out.setRange(0, headerBytes.length, headerBytes);

    // Fill padding region with valid PDF comment lines ('%' ... '\n').
    var cursor = headerBytes.length;
    final padEnd = headerBytes.length + padLength;
    while (cursor < padEnd) {
      final remaining = padEnd - cursor;
      out[cursor] = 0x25; // '%'
      if (remaining == 1) {
        cursor += 1;
      } else {
        final lineLen = math.min(remaining, 64);
        for (var j = 1; j < lineLen - 1; j++) {
          out[cursor + j] = 0x30; // '0'
        }
        out[cursor + lineLen - 1] = 0x0A; // '\n'
        cursor += lineLen;
      }
    }

    out.setRange(padEnd, totalLength, trailerBytes);
    return out;
  }
}
