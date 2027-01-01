import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../library/data/document_library_repository.dart';
import '../domain/quad_geometry.dart';
import '../services/scan_image_acquisition_service.dart';

/// Launch flavor when opening `ScanToPdfStudioScreen` from Bento Home Hub.
enum ScanLaunchMode {
  cameraScan,
  photoGallery,
}

/// Optional user-configured default paper format persisted in SharedPreferences.
/// When `null`, `defaultPaperSizeForLocale(locale)` (`US Letter` for `en`, `A4`
/// for `ja`/`de`/`ar`) is applied automatically.
final userPaperSizeOverrideProvider =
    StateProvider<PdfPaperSize?>((ref) => null);

const String kPrefsPaperSizeOverrideKey = 'studio_default_paper_override';

PdfPaperSize? parsePaperSizeOverrideFromPrefs(SharedPreferences prefs) {
  final raw = prefs.getString(kPrefsPaperSizeOverrideKey)?.trim();
  if (raw == null || raw.isEmpty) return null;
  for (final candidate in PdfPaperSize.values) {
    if (candidate.wireKey == raw || candidate.name == raw) {
      return candidate;
    }
  }
  return null;
}

Future<void> hydrateUserPaperSizeOverrideIfUnset(WidgetRef ref) async {
  if (ref.read(userPaperSizeOverrideProvider) != null) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    final restored = parsePaperSizeOverrideFromPrefs(prefs);
    if (restored != null && ref.read(userPaperSizeOverrideProvider) == null) {
      ref.read(userPaperSizeOverrideProvider.notifier).state = restored;
    }
  } catch (_) {
    // Headless widget tests without SharedPreferences keep default null.
  }
}

Future<void> persistUserPaperSizeOverride(
  WidgetRef ref,
  PdfPaperSize? overrideSize,
) async {
  ref.read(userPaperSizeOverrideProvider.notifier).state = overrideSize;
  try {
    final prefs = await SharedPreferences.getInstance();
    if (overrideSize == null) {
      await prefs.remove(kPrefsPaperSizeOverrideKey);
    } else {
      await prefs.setString(kPrefsPaperSizeOverrideKey, overrideSize.wireKey);
    }
  } catch (_) {
    // SharedPreferences persistence is best-effort in headless widget tests.
  }
}

/// Single queued image/scan page inside the Photo & Scan-to-PDF Studio.
@immutable
class ScanStudioPageItem {
  const ScanStudioPageItem({
    required this.id,
    required this.sourcePath,
    this.filter = ScanFilterMode.original,
    this.rotationQuarterTurns = 0,
    this.cropQuad = const NormalizedQuad.full(),
  });

  final String id;
  final String sourcePath;
  final ScanFilterMode filter;
  final int rotationQuarterTurns;
  final NormalizedQuad cropQuad;

  int get normalizedQuarterTurns => ((rotationQuarterTurns % 4) + 4) % 4;

  SourceImagePageSpec toNativeSpec() {
    return SourceImagePageSpec(
      sourcePath: sourcePath,
      filter: filter,
      rotationQuarterTurns: normalizedQuarterTurns,
      cropQuadNormalized: cropQuad.toNormalizedPoints(),
    );
  }

  ScanStudioPageItem copyWith({
    String? sourcePath,
    ScanFilterMode? filter,
    int? rotationQuarterTurns,
    NormalizedQuad? cropQuad,
  }) {
    return ScanStudioPageItem(
      id: id,
      sourcePath: sourcePath ?? this.sourcePath,
      filter: filter ?? this.filter,
      rotationQuarterTurns:
          rotationQuarterTurns ?? this.rotationQuarterTurns,
      cropQuad: cropQuad ?? this.cropQuad,
    );
  }
}

/// Immutable state for `ScanToPdfController`.
@immutable
class ScanToPdfState {
  const ScanToPdfState({
    required this.launchMode,
    required this.pages,
    required this.paperSize,
    required this.marginPreset,
    required this.defaultNewPageFilter,
    required this.outputFileName,
    this.isExporting = false,
    this.exportProgress = 0.0,
    this.errorMessage,
    this.hitFreePageCap = false,
    this.pendingManualCropPageId,
  });

  final ScanLaunchMode launchMode;
  final List<ScanStudioPageItem> pages;
  final PdfPaperSize paperSize;
  final PageMarginPreset marginPreset;
  final ScanFilterMode defaultNewPageFilter;
  final String outputFileName;
  final bool isExporting;
  final double exportProgress;
  final String? errorMessage;
  final bool hitFreePageCap;
  final String? pendingManualCropPageId;

  bool get hasPages => pages.isNotEmpty;
  int get pageCount => pages.length;

  ScanToPdfState copyWith({
    List<ScanStudioPageItem>? pages,
    PdfPaperSize? paperSize,
    PageMarginPreset? marginPreset,
    ScanFilterMode? defaultNewPageFilter,
    String? outputFileName,
    bool? isExporting,
    double? exportProgress,
    String? errorMessage,
    bool clearError = false,
    bool? hitFreePageCap,
    String? pendingManualCropPageId,
    bool clearPendingManualCrop = false,
  }) {
    return ScanToPdfState(
      launchMode: launchMode,
      pages: pages ?? this.pages,
      paperSize: paperSize ?? this.paperSize,
      marginPreset: marginPreset ?? this.marginPreset,
      defaultNewPageFilter: defaultNewPageFilter ?? this.defaultNewPageFilter,
      outputFileName: outputFileName ?? this.outputFileName,
      isExporting: isExporting ?? this.isExporting,
      exportProgress: exportProgress ?? this.exportProgress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hitFreePageCap: hitFreePageCap ?? this.hitFreePageCap,
      pendingManualCropPageId: clearPendingManualCrop
          ? null
          : (pendingManualCropPageId ?? this.pendingManualCropPageId),
    );
  }
}

/// Controller driving the Photo/HEIC & Smart Camera Scan-to-PDF Studio.
class ScanToPdfController extends StateNotifier<ScanToPdfState> {
  ScanToPdfController({
    required this.nativePdf,
    required this.acquisitionService,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    required Locale initialLocale,
    PdfPaperSize? userPaperSizeOverride,
    ScanLaunchMode launchMode = ScanLaunchMode.photoGallery,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(
          ScanToPdfState(
            launchMode: launchMode,
            pages: const <ScanStudioPageItem>[],
            paperSize: userPaperSizeOverride ??
                defaultPaperSizeForLocale(initialLocale),
            marginPreset: PageMarginPreset.compact,
            defaultNewPageFilter: launchMode == ScanLaunchMode.cameraScan
                ? ScanFilterMode.magicContrast
                : ScanFilterMode.original,
            outputFileName: FileFormatUtils.generateTimestampedStem(
              launchMode == ScanLaunchMode.cameraScan ? 'Scan' : 'Photos',
              (clock ?? DateTime.now)(),
            ),
          ),
        );

  final NativePdfPlatform nativePdf;
  final ScanImageAcquisitionService acquisitionService;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;
  final DateTime Function() _clock;

  int _pageSeq = 0;

  ScanToPdfState get currentState => state;

  String _nextPageId() {
    _pageSeq += 1;
    return 'scan_pg_${_clock().microsecondsSinceEpoch}_$_pageSeq';
  }

  Future<void> addPagesFromGallery() async {
    try {
      final batch = await acquisitionService.acquireFromGallery();
      addAcquiredBatch(batch);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> addPagesFromFiles() async {
    try {
      final batch = await acquisitionService.acquireFromFiles();
      addAcquiredBatch(batch);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> addPagesFromCameraScanner() async {
    try {
      final policy = quotaPolicyReader();
      final remaining = policy.remainingScanPagesAllowed(state.pages.length);
      if (remaining <= 0) {
        state = state.copyWith(hitFreePageCap: true, clearError: true);
        return;
      }
      final batch = await acquisitionService.acquireFromSmartScanner(
        maxPages: remaining.clamp(1, 24),
      );
      addAcquiredBatch(batch);
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  /// Appends acquired image paths while enforcing the non-watermarked Free 5-page
  /// per-document quota (or 500 pages when Pro is unlocked).
  void addAcquiredBatch(AcquiredScanBatch batch) {
    if (batch.isEmpty) return;

    final policy = quotaPolicyReader();
    final maxAllowed = policy.maxPagesPerScanDoc;
    final availableSlots = maxAllowed - state.pages.length;

    if (availableSlots <= 0) {
      state = state.copyWith(hitFreePageCap: true, clearError: true);
      return;
    }

    final cappedFlag = batch.imagePaths.length > availableSlots;
    final acceptedPaths = batch.imagePaths.take(availableSlots);

    final addedItems = <ScanStudioPageItem>[
      for (final path in acceptedPaths)
        ScanStudioPageItem(
          id: _nextPageId(),
          sourcePath: path,
          filter: state.defaultNewPageFilter,
        ),
    ];

    final manualCropTargetId =
        (batch.requiresManualCropReview && addedItems.isNotEmpty)
            ? addedItems.first.id
            : null;

    state = state.copyWith(
      pages: <ScanStudioPageItem>[...state.pages, ...addedItems],
      hitFreePageCap: state.hitFreePageCap || cappedFlag,
      pendingManualCropPageId: manualCropTargetId,
      clearError: true,
    );
  }

  void addDirectImagePaths(
    List<String> imagePaths, {
    bool requiresManualCropReview = false,
  }) {
    addAcquiredBatch(
      AcquiredScanBatch(
        imagePaths: imagePaths,
        requiresManualCropReview: requiresManualCropReview,
      ),
    );
  }

  void consumeManualCropPrompt() {
    if (state.pendingManualCropPageId != null) {
      state = state.copyWith(clearPendingManualCrop: true);
    }
  }

  void dismissFreeCapNotice() {
    if (state.hitFreePageCap) {
      state = state.copyWith(hitFreePageCap: false);
    }
  }

  /// Moves the page at [oldIndex] to target position [newIndex].
  void reorderPages(int oldIndex, int newIndex) {
    final count = state.pages.length;
    if (oldIndex < 0 || oldIndex >= count) return;
    final clampedTarget = newIndex.clamp(0, count - 1);
    if (oldIndex == clampedTarget) return;

    final updated = List<ScanStudioPageItem>.of(state.pages);
    final moved = updated.removeAt(oldIndex);
    updated.insert(clampedTarget, moved);
    state = state.copyWith(pages: updated);
  }

  void rotatePage(String pageId) {
    final updated = state.pages.map((item) {
      if (item.id != pageId) return item;
      return item.copyWith(
        rotationQuarterTurns: (item.normalizedQuarterTurns + 1) % 4,
      );
    }).toList(growable: false);
    state = state.copyWith(pages: updated);
  }

  void updatePageCropAndFilter(
    String pageId, {
    NormalizedQuad? quad,
    ScanFilterMode? filter,
    int? rotationQuarterTurns,
    bool applyFilterToAll = false,
  }) {
    final updated = state.pages.map((item) {
      if (item.id == pageId) {
        return item.copyWith(
          cropQuad: quad ?? item.cropQuad,
          filter: filter ?? item.filter,
          rotationQuarterTurns:
              rotationQuarterTurns ?? item.rotationQuarterTurns,
        );
      }
      if (applyFilterToAll && filter != null) {
        return item.copyWith(filter: filter);
      }
      return item;
    }).toList(growable: false);

    state = state.copyWith(
      pages: updated,
      defaultNewPageFilter: (applyFilterToAll && filter != null)
          ? filter
          : state.defaultNewPageFilter,
    );
  }

  void applyFilterToAllPages(ScanFilterMode filter) {
    final updated = state.pages
        .map((item) => item.copyWith(filter: filter))
        .toList(growable: false);
    state = state.copyWith(
      pages: updated,
      defaultNewPageFilter: filter,
    );
  }

  void removePage(String pageId) {
    final updated =
        state.pages.where((item) => item.id != pageId).toList(growable: false);
    final policy = quotaPolicyReader();
    final stillAtCap =
        state.hitFreePageCap && updated.length >= policy.maxPagesPerScanDoc;
    state = state.copyWith(
      pages: updated,
      hitFreePageCap: stillAtCap,
    );
  }

  void clearAll() {
    state = state.copyWith(
      pages: const <ScanStudioPageItem>[],
      hitFreePageCap: false,
      clearError: true,
      clearPendingManualCrop: true,
    );
  }

  void setPaperSize(PdfPaperSize size) {
    state = state.copyWith(paperSize: size);
  }

  void setMarginPreset(PageMarginPreset preset) {
    state = state.copyWith(marginPreset: preset);
  }

  void setOutputFileName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final clean = trimmed.toLowerCase().endsWith('.pdf')
        ? trimmed.substring(0, trimmed.length - 4)
        : trimmed;
    if (clean.isNotEmpty) {
      state = state.copyWith(outputFileName: clean);
    }
  }

  /// Generates a clean, zero-watermark offline PDF via [NativePdfPlatform.imagesToPdf]
  /// and persists the exported record in [DocumentLibraryRepository].
  Future<PdfDocumentRecord?> exportToPdf() async {
    if (state.pages.isEmpty || state.isExporting) {
      return null;
    }

    state = state.copyWith(
      isExporting: true,
      exportProgress: 0.05,
      clearError: true,
    );

    StreamSubscription<double>? progressSub;
    try {
      progressSub = nativePdf.operationProgressStream.listen((progress) {
        if (mounted && state.isExporting) {
          state = state.copyWith(exportProgress: progress.clamp(0.05, 1.0));
        }
      });

      final request = ImagesToPdfRequest(
        pages:
            state.pages.map((p) => p.toNativeSpec()).toList(growable: false),
        paperSize: state.paperSize,
        marginPreset: state.marginPreset,
        outputFileName: '${state.outputFileName}.pdf',
      );

      final nativeDoc = await nativePdf.imagesToPdf(request);
      final sourceTool = state.launchMode == ScanLaunchMode.cameraScan
          ? DocumentSourceTool.cameraScan
          : DocumentSourceTool.photoToPdf;

      final savedRecord = await libraryRepository.registerGeneratedPdf(
        filePath: nativeDoc.path,
        title: state.outputFileName,
        sourceTool: sourceTool,
        pageCount: nativeDoc.pageCount,
        fileSizeBytes: nativeDoc.fileSizeBytes,
        isEncrypted: false,
      );

      if (mounted) {
        state = state.copyWith(
          isExporting: false,
          exportProgress: 1.0,
        );
      }
      return savedRecord;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isExporting: false,
          exportProgress: 0.0,
          errorMessage: error.toString(),
        );
      }
      return null;
    } finally {
      await progressSub?.cancel();
    }
  }
}
