import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'method_channel_native_pdf.dart';
import 'native_pdf_models.dart';

/// Canonical native bridge channel identifiers from `SPEC_LOCK.md`.
abstract final class NativePdfChannels {
  static const String method = 'com.scanbinder.pdfconverter/native_pdf';
  static const String progress =
      'com.scanbinder.pdfconverter/native_pdf_progress';
  static const String openWith = 'com.scanbinder.pdfconverter/open_with';
  static const String homeWidget = 'com.scanbinder.pdfconverter/home_widget';
}

/// Platform-agnostic interface for all 100%-offline native PDF & scanner engines.
abstract class NativePdfPlatform {
  const NativePdfPlatform();

  /// Launches the native OS document camera scanner (`VNDocumentCameraViewController`
  /// on iOS, ML Kit Document Scanner on Android) and returns local image paths.
  Future<List<String>> scanDocumentsWithCamera({int maxPages = 24});

  /// Inspects page count, file size, encryption status, and first-page point box.
  Future<PdfDocumentInfo> inspectPdf(String path, {String? password});

  /// Renders a crisp PNG thumbnail for [pageIndex] (0-based) scaled to [widthPx].
  Future<Uint8List> renderPageThumbnail({
    required String path,
    required int pageIndex,
    int widthPx = 360,
    String? password,
  });

  /// Converts batch images/scans (with filter, crop quad, rotation & margins) to PDF.
  Future<PdfDocumentInfo> imagesToPdf(ImagesToPdfRequest request);

  /// Compresses an existing PDF offline using one of the 3 DPI/quality tiers.
  Future<CompressPdfResult> compressPdf(CompressPdfRequest request);

  /// Merges multiple ordered PDFs into a single combined PDF document.
  Future<PdfDocumentInfo> mergePdfs(MergePdfsRequest request);

  /// Reorders, extracts/splits, deletes, or rotates pages of an existing PDF.
  Future<PdfDocumentInfo> organizePdf(OrganizePdfRequest request);

  /// Renders PDF pages at 150 or 300 DPI into JPG or PNG files on disk.
  Future<PdfToImagesResult> pdfToImages(PdfToImagesRequest request);

  /// Permanently burns vector ink signatures & Japanese Hanko PNG stamps into pages.
  Future<PdfDocumentInfo> burnInOverlays(BurnInOverlaysRequest request);

  /// Encrypts a PDF offline with AES user/owner passwords.
  Future<PdfDocumentInfo> lockPdfWithPassword(PasswordProtectRequest request);

  /// Decrypts a password-locked PDF using the supplied password.
  Future<PdfDocumentInfo> unlockPdfWithPassword(UnlockPdfRequest request);

  /// Saves rendered JPG/PNG image files directly to the OS Photos/Gallery library
  /// and returns the number of saved images.
  Future<int> saveImagesToGallery(List<String> imagePaths);

  /// Emits normalized `[0.0..1.0]` progress updates during multi-page operations.
  Stream<double> get operationProgressStream;
}

/// Riverpod provider supplying the active [NativePdfPlatform].
///
/// Defaults to [MethodChannelNativePdf] in production and can be overridden with
/// `MockNativePdfPlatform` in unit and widget tests.
final nativePdfPlatformProvider = Provider<NativePdfPlatform>((ref) {
  return MethodChannelNativePdf();
});
