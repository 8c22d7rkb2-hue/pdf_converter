import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/services/external_intent_tracker.dart';

/// Batch result returned by [ScanImageAcquisitionService].
@immutable
class AcquiredScanBatch {
  const AcquiredScanBatch({
    required this.imagePaths,
    this.requiresManualCropReview = false,
    this.usedCameraFallback = false,
  });

  static const AcquiredScanBatch empty =
      AcquiredScanBatch(imagePaths: <String>[]);

  final List<String> imagePaths;
  final bool requiresManualCropReview;
  final bool usedCameraFallback;

  bool get isEmpty => imagePaths.isEmpty;
  bool get isNotEmpty => imagePaths.isNotEmpty;
}

typedef MultiImageGalleryDelegate = Future<List<String>> Function();
typedef SingleCameraFallbackDelegate = Future<String?> Function();
typedef ImageFileBrowserDelegate = Future<List<String>> Function();

/// Injectable image acquisition service wrapping native camera scanner,
/// photo/HEIC gallery, and file browser inside [ExternalIntentTracker].
class ScanImageAcquisitionService {
  ScanImageAcquisitionService({
    required this.nativePdf,
    required this.intentTracker,
    this.galleryDelegate,
    this.cameraFallbackDelegate,
    this.fileBrowserDelegate,
  });

  static const List<String> supportedImageExtensions = <String>[
    'jpg',
    'jpeg',
    'png',
    'heic',
    'heif',
    'webp',
  ];

  final NativePdfPlatform nativePdf;
  final ExternalIntentTracker intentTracker;
  final MultiImageGalleryDelegate? galleryDelegate;
  final SingleCameraFallbackDelegate? cameraFallbackDelegate;
  final ImageFileBrowserDelegate? fileBrowserDelegate;

  /// Selects multiple JPG/PNG/HEIC photos from the OS gallery.
  Future<AcquiredScanBatch> acquireFromGallery() {
    return intentTracker.runExternalFlow<AcquiredScanBatch>(
      ExternalIntentSource.imagePicker,
      () async {
        final paths = galleryDelegate != null
            ? await galleryDelegate!()
            : await _defaultPickMultiGallery();
        return AcquiredScanBatch(imagePaths: _filterNonEmptyPaths(paths));
      },
    );
  }

  /// Selects raw HEIC/JPG/PNG/WebP image files from the OS file browser.
  Future<AcquiredScanBatch> acquireFromFiles() {
    return intentTracker.runExternalFlow<AcquiredScanBatch>(
      ExternalIntentSource.filePicker,
      () async {
        final paths = fileBrowserDelegate != null
            ? await fileBrowserDelegate!()
            : await _defaultBrowseImageFiles();
        return AcquiredScanBatch(imagePaths: _filterNonEmptyPaths(paths));
      },
    );
  }

  /// Launches the native OS document scanner (`VisionKit` on iOS, ML Kit on
  /// Android), falling back gracefully to single-shot `ImagePicker.camera` +
  /// manual 4-corner crop review when `SCANNER_UNAVAILABLE` is reported.
  Future<AcquiredScanBatch> acquireFromSmartScanner({int maxPages = 24}) {
    return intentTracker.runExternalFlow<AcquiredScanBatch>(
      ExternalIntentSource.cameraScanner,
      () async {
        try {
          final scanned =
              await nativePdf.scanDocumentsWithCamera(maxPages: maxPages);
          return AcquiredScanBatch(imagePaths: _filterNonEmptyPaths(scanned));
        } on NativePdfException catch (error) {
          if (error.code == NativePdfException.cancelled) {
            return AcquiredScanBatch.empty;
          }
          if (error.code == NativePdfException.scannerUnavailable) {
            final fallbackPath = cameraFallbackDelegate != null
                ? await cameraFallbackDelegate!()
                : await _defaultCaptureSingleCameraPhoto();
            if (fallbackPath == null || fallbackPath.trim().isEmpty) {
              return AcquiredScanBatch.empty;
            }
            return AcquiredScanBatch(
              imagePaths: <String>[fallbackPath],
              requiresManualCropReview: true,
              usedCameraFallback: true,
            );
          }
          rethrow;
        }
      },
    );
  }

  static List<String> _filterNonEmptyPaths(List<String> raw) {
    return raw
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
  }

  static Future<List<String>> _defaultPickMultiGallery() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 95);
    return files.map((file) => file.path).toList(growable: false);
  }

  static Future<String?> _defaultCaptureSingleCameraPhoto() async {
    final picker = ImagePicker();
    final captured = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 94,
    );
    return captured?.path;
  }

  static Future<List<String>> _defaultBrowseImageFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: supportedImageExtensions,
    );
    if (result == null || result.files.isEmpty) {
      return const <String>[];
    }
    return result.files
        .map((item) => item.path)
        .whereType<String>()
        .toList(growable: false);
  }
}

/// Riverpod provider supplying [ScanImageAcquisitionService].
final scanImageAcquisitionServiceProvider =
    Provider<ScanImageAcquisitionService>((ref) {
  final nativePdf = ref.watch(nativePdfPlatformProvider);
  final tracker = ref.watch(externalIntentTrackerProvider);
  return ScanImageAcquisitionService(
    nativePdf: nativePdf,
    intentTracker: tracker,
  );
});
