import 'package:flutter/services.dart';

import 'native_pdf_models.dart';
import 'native_pdf_platform.dart';

/// Production [NativePdfPlatform] backed by Swift `PDFKit`/`VisionKit` on iOS
/// and Kotlin `PdfRenderer`/`PdfBox-Android`/ML Kit on Android.
class MethodChannelNativePdf extends NativePdfPlatform {
  MethodChannelNativePdf({
    MethodChannel? methodChannel,
    EventChannel? progressChannel,
  })  : _methodChannel =
            methodChannel ?? const MethodChannel(NativePdfChannels.method),
        _progressChannel =
            progressChannel ?? const EventChannel(NativePdfChannels.progress);

  final MethodChannel _methodChannel;
  final EventChannel _progressChannel;

  Stream<double>? _cachedProgressStream;

  @override
  Stream<double> get operationProgressStream {
    return _cachedProgressStream ??=
        _progressChannel.receiveBroadcastStream().map((event) {
      final raw = (event as num?)?.toDouble() ?? 0.0;
      if (raw.isNaN) return 0.0;
      return raw.clamp(0.0, 1.0);
    });
  }

  @override
  Future<List<String>> scanDocumentsWithCamera({int maxPages = 24}) async {
    if (maxPages < 1) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message: 'maxPages must be at least 1.',
      );
    }
    final result = await _invoke<List<Object?>>(
      'scanDocumentsWithCamera',
      <String, Object>{'maxPages': maxPages},
    );
    return (result ?? const <Object?>[])
        .map((item) => item.toString())
        .toList(growable: false);
  }

  @override
  Future<PdfDocumentInfo> inspectPdf(String path, {String? password}) async {
    if (path.trim().isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message: 'PDF path must not be empty.',
      );
    }
    final map = await _invokeMap(
      'inspectPdf',
      <String, Object?>{
        'path': path,
        'password': password,
      },
    );
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<Uint8List> renderPageThumbnail({
    required String path,
    required int pageIndex,
    int widthPx = 360,
    String? password,
  }) async {
    if (path.trim().isEmpty || pageIndex < 0 || widthPx <= 0) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message:
            'Valid path, non-negative pageIndex, and positive widthPx are required.',
      );
    }
    final raw = await _invoke<Object>(
      'renderPageThumbnail',
      <String, Object?>{
        'path': path,
        'pageIndex': pageIndex,
        'widthPx': widthPx,
        'password': password,
      },
    );
    final Uint8List? bytes = switch (raw) {
      final Uint8List typed => typed,
      final List<int> list => Uint8List.fromList(list),
      _ => null,
    };
    if (bytes == null || bytes.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.ioError,
        message: 'Native thumbnail renderer returned empty bytes.',
      );
    }
    return bytes;
  }

  @override
  Future<PdfDocumentInfo> imagesToPdf(ImagesToPdfRequest request) async {
    final map = await _invokeMap('imagesToPdf', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<CompressPdfResult> compressPdf(CompressPdfRequest request) async {
    final map = await _invokeMap('compressPdf', request.toMap());
    return CompressPdfResult.fromMap(map);
  }

  @override
  Future<PdfDocumentInfo> mergePdfs(MergePdfsRequest request) async {
    final map = await _invokeMap('mergePdfs', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<PdfDocumentInfo> organizePdf(OrganizePdfRequest request) async {
    final map = await _invokeMap('organizePdf', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<PdfToImagesResult> pdfToImages(PdfToImagesRequest request) async {
    final map = await _invokeMap('pdfToImages', request.toMap());
    return PdfToImagesResult.fromMap(map);
  }

  @override
  Future<PdfDocumentInfo> burnInOverlays(BurnInOverlaysRequest request) async {
    final map = await _invokeMap('burnInOverlays', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<PdfDocumentInfo> lockPdfWithPassword(
    PasswordProtectRequest request,
  ) async {
    final map = await _invokeMap('lockPdfWithPassword', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<PdfDocumentInfo> unlockPdfWithPassword(
    UnlockPdfRequest request,
  ) async {
    final map = await _invokeMap('unlockPdfWithPassword', request.toMap());
    return PdfDocumentInfo.fromMap(map);
  }

  @override
  Future<int> saveImagesToGallery(List<String> imagePaths) async {
    if (imagePaths.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message: 'saveImagesToGallery requires at least one image path.',
      );
    }
    final savedCount = await _invoke<int>(
      'saveImagesToGallery',
      <String, Object>{'imagePaths': imagePaths},
    );
    return savedCount ?? 0;
  }

  Future<Map<Object?, Object?>> _invokeMap(
    String method,
    Map<String, Object?> arguments,
  ) async {
    final response = await _invoke<Map<Object?, Object?>>(method, arguments);
    if (response == null) {
      throw NativePdfException(
        code: NativePdfException.ioError,
        message: 'Native method "$method" returned a null response.',
      );
    }
    return response;
  }

  Future<T?> _invoke<T>(String method, Map<String, Object?> arguments) async {
    try {
      return await _methodChannel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw NativePdfException(
        code: error.code.isEmpty ? NativePdfException.ioError : error.code,
        message: error.message ?? 'Native PDF operation "$method" failed.',
        details: error.details,
      );
    } on MissingPluginException catch (error) {
      throw NativePdfException(
        code: NativePdfException.ioError,
        message:
            'Native PDF channel handler is not registered for "$method": ${error.message}',
      );
    }
  }
}
