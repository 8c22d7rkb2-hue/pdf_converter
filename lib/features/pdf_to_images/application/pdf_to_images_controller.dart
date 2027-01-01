import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';
import '../../merge_split/domain/page_range_parser.dart';
import '../services/zip_export_service.dart';

/// Immutable state for [PdfToImagesController].
@immutable
class PdfToImagesState {
  const PdfToImagesState({
    required this.format,
    required this.dpi,
    required this.selectedPageIndices,
    this.sourceDocument,
    this.exportAllPages = true,
    this.rangeErrorCode,
    this.isConverting = false,
    this.progress = 0.0,
    this.exportedImagePaths = const <String>[],
    this.totalExportedBytes = 0,
    this.savedGalleryCount,
    this.lastCreatedZipPath,
    this.errorMessage,
    this.quotaBlock,
  });

  final PdfDocumentRecord? sourceDocument;
  final ExportImageFormat format;
  final ExportImageDpi dpi;
  final bool exportAllPages;
  final Set<int> selectedPageIndices;
  final PageRangeErrorCode? rangeErrorCode;
  final bool isConverting;
  final double progress;
  final List<String> exportedImagePaths;
  final int totalExportedBytes;
  final int? savedGalleryCount;
  final String? lastCreatedZipPath;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  bool get hasExportedImages => exportedImagePaths.isNotEmpty;

  PdfToImagesState copyWith({
    PdfDocumentRecord? sourceDocument,
    ExportImageFormat? format,
    ExportImageDpi? dpi,
    bool? exportAllPages,
    Set<int>? selectedPageIndices,
    PageRangeErrorCode? rangeErrorCode,
    bool clearRangeError = false,
    bool? isConverting,
    double? progress,
    List<String>? exportedImagePaths,
    int? totalExportedBytes,
    int? savedGalleryCount,
    bool clearSavedGalleryCount = false,
    String? lastCreatedZipPath,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return PdfToImagesState(
      sourceDocument: sourceDocument ?? this.sourceDocument,
      format: format ?? this.format,
      dpi: dpi ?? this.dpi,
      exportAllPages: exportAllPages ?? this.exportAllPages,
      selectedPageIndices: selectedPageIndices ?? this.selectedPageIndices,
      rangeErrorCode:
          clearRangeError ? null : (rangeErrorCode ?? this.rangeErrorCode),
      isConverting: isConverting ?? this.isConverting,
      progress: progress ?? this.progress,
      exportedImagePaths: exportedImagePaths ?? this.exportedImagePaths,
      totalExportedBytes: totalExportedBytes ?? this.totalExportedBytes,
      savedGalleryCount: clearSavedGalleryCount
          ? null
          : (savedGalleryCount ?? this.savedGalleryCount),
      lastCreatedZipPath: lastCreatedZipPath ?? this.lastCreatedZipPath,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// Controller driving Feature 4 (150 / 300 DPI PDF-to-Images + `.ZIP` & Photos).
class PdfToImagesController extends StateNotifier<PdfToImagesState> {
  PdfToImagesController({
    required this.nativePdf,
    required this.zipExportService,
    required this.quotaPolicyReader,
    PdfDocumentRecord? initialDocument,
  }) : super(
          PdfToImagesState(
            sourceDocument: initialDocument,
            format: ExportImageFormat.jpg,
            dpi: ExportImageDpi.dpi150,
            selectedPageIndices: const <int>{},
          ),
        );

  final NativePdfPlatform nativePdf;
  final ZipExportService zipExportService;
  final StudioQuotaPolicy Function() quotaPolicyReader;

  PdfToImagesState get currentState => state;

  void setSourceDocument(PdfDocumentRecord doc) {
    state = state.copyWith(
      sourceDocument: doc,
      exportAllPages: true,
      selectedPageIndices: const <int>{},
      exportedImagePaths: const <String>[],
      totalExportedBytes: 0,
      clearSavedGalleryCount: true,
      clearRangeError: true,
      clearError: true,
      clearQuotaBlock: true,
    );
  }

  void setFormat(ExportImageFormat format) {
    state = state.copyWith(format: format);
  }

  void setDpi(ExportImageDpi dpi) {
    state = state.copyWith(dpi: dpi);
  }

  void setExportAllPages(bool all) {
    state = state.copyWith(exportAllPages: all, clearRangeError: true);
  }

  void togglePageIndex(int pageIndex) {
    final next = Set<int>.of(state.selectedPageIndices);
    if (next.contains(pageIndex)) {
      next.remove(pageIndex);
    } else {
      next.add(pageIndex);
    }
    state = state.copyWith(
      exportAllPages: next.isEmpty,
      selectedPageIndices: next,
    );
  }

  bool applyPageRange(String expression) {
    final doc = state.sourceDocument;
    if (doc == null) return false;
    final parsed = PageRangeParser.parse(
      expression,
      maxPageCount: doc.pageCount > 0 ? doc.pageCount : 1,
    );
    if (!parsed.isValid) {
      state = state.copyWith(rangeErrorCode: parsed.error);
      return false;
    }
    state = state.copyWith(
      exportAllPages: false,
      selectedPageIndices: parsed.pageIndicesZeroBased.toSet(),
      clearRangeError: true,
    );
    return true;
  }

  Future<List<String>> convertToImages() async {
    final doc = state.sourceDocument;
    if (doc == null || state.isConverting) return const <String>[];

    final policy = quotaPolicyReader();
    if (!policy.canRunAdvancedToolExport) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.dailyAdvancedLimitReached,
      );
      return const <String>[];
    }

    state = state.copyWith(
      isConverting: true,
      progress: 0.1,
      clearSavedGalleryCount: true,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? sub;
    try {
      sub = nativePdf.operationProgressStream.listen((val) {
        if (mounted && state.isConverting) {
          state = state.copyWith(progress: val.clamp(0.1, 1.0));
        }
      });

      final sortedSubset = state.exportAllPages ||
              state.selectedPageIndices.isEmpty
          ? null
          : (state.selectedPageIndices.toList()..sort());

      final result = await nativePdf.pdfToImages(
        PdfToImagesRequest(
          inputPath: doc.filePath,
          dpi: state.dpi,
          format: state.format,
          pageIndices: sortedSubset,
        ),
      );

      var totalBytes = 0;
      for (final imgPath in result.imagePaths) {
        final f = File(imgPath);
        if (f.existsSync()) {
          totalBytes += f.lengthSync();
        }
      }

      await policy.recordAdvancedToolExport();

      if (mounted) {
        state = state.copyWith(
          isConverting: false,
          progress: 1.0,
          exportedImagePaths: result.imagePaths,
          totalExportedBytes: totalBytes,
        );
      }
      return result.imagePaths;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isConverting: false,
          progress: 0.0,
          errorMessage: error.toString(),
        );
      }
      return const <String>[];
    } finally {
      await sub?.cancel();
    }
  }

  Future<int> saveExportedToGallery() async {
    if (!state.hasExportedImages) return 0;
    try {
      final count = await nativePdf.saveImagesToGallery(
        state.exportedImagePaths,
      );
      if (mounted) {
        state = state.copyWith(savedGalleryCount: count, clearError: true);
      }
      return count;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(errorMessage: error.toString());
      }
      return 0;
    }
  }

  Future<String?> buildZipArchive() async {
    final doc = state.sourceDocument;
    if (doc == null || !state.hasExportedImages) return null;
    try {
      final zipPath = await zipExportService.createImagesZip(
        imagePaths: state.exportedImagePaths,
        baseName: doc.title,
      );
      if (mounted) {
        state = state.copyWith(lastCreatedZipPath: zipPath, clearError: true);
      }
      return zipPath;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(errorMessage: error.toString());
      }
      return null;
    }
  }
}
