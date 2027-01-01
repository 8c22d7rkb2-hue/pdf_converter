import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../library/data/document_library_repository.dart';

/// Single ordered PDF file entry queued for multi-PDF merge.
@immutable
class MergeInputPdfItem {
  const MergeInputPdfItem({
    required this.id,
    required this.document,
  });

  final String id;
  final PdfDocumentRecord document;

  int get pageCount => document.pageCount;
  int get fileSizeBytes => document.fileSizeBytes;
}

/// Immutable state for [MergePdfsController].
@immutable
class MergePdfsState {
  const MergePdfsState({
    required this.items,
    required this.outputFileName,
    this.isMerging = false,
    this.progress = 0.0,
    this.errorMessage,
    this.quotaBlock,
  });

  final List<MergeInputPdfItem> items;
  final String outputFileName;
  final bool isMerging;
  final double progress;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  bool get canMerge => items.length >= 2 && !isMerging;

  int get totalPages =>
      items.fold<int>(0, (acc, entry) => acc + entry.pageCount);

  MergePdfsState copyWith({
    List<MergeInputPdfItem>? items,
    String? outputFileName,
    bool? isMerging,
    double? progress,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return MergePdfsState(
      items: items ?? this.items,
      outputFileName: outputFileName ?? this.outputFileName,
      isMerging: isMerging ?? this.isMerging,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// Controller driving Tab A (Multi-PDF Drag-Reorder Merger).
class MergePdfsController extends StateNotifier<MergePdfsState> {
  MergePdfsController({
    required this.nativePdf,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    List<PdfDocumentRecord> initialDocuments = const <PdfDocumentRecord>[],
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(
          MergePdfsState(
            items: const <MergeInputPdfItem>[],
            outputFileName: FileFormatUtils.generateTimestampedStem(
              'Merged',
              (clock ?? DateTime.now)(),
            ),
          ),
        ) {
    if (initialDocuments.isNotEmpty) {
      addDocuments(initialDocuments);
    }
  }

  final NativePdfPlatform nativePdf;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;
  final DateTime Function() _clock;
  int _seq = 0;

  MergePdfsState get currentState => state;

  void addDocuments(List<PdfDocumentRecord> docs) {
    if (docs.isEmpty) return;
    final added = <MergeInputPdfItem>[];
    for (final doc in docs) {
      _seq += 1;
      added.add(
        MergeInputPdfItem(
          id: 'mrg_${_clock().microsecondsSinceEpoch}_$_seq',
          document: doc,
        ),
      );
    }
    state = state.copyWith(
      items: <MergeInputPdfItem>[...state.items, ...added],
      clearError: true,
    );
  }

  /// Reorders item from [oldIndex] to [newIndex] (supports both direct target
  /// indices and `ReorderableListView` raw `newIndex > oldIndex` conventions).
  void reorderItems(
    int oldIndex,
    int newIndex, {
    bool isReorderableListRawIndex = false,
  }) {
    final len = state.items.length;
    if (oldIndex < 0 || oldIndex >= len) return;
    var adjusted = newIndex;
    if (isReorderableListRawIndex && adjusted > oldIndex) {
      adjusted -= 1;
    }
    adjusted = adjusted.clamp(0, len - 1);
    if (adjusted == oldIndex) return;

    final list = List<MergeInputPdfItem>.of(state.items);
    final moved = list.removeAt(oldIndex);
    list.insert(adjusted, moved);
    state = state.copyWith(items: list);
  }

  void moveUp(int index) {
    if (index > 0) {
      reorderItems(index, index - 1);
    }
  }

  void moveDown(int index) {
    if (index < state.items.length - 1) {
      reorderItems(index, index + 1);
    }
  }

  void removeItem(String itemId) {
    state = state.copyWith(
      items:
          state.items.where((entry) => entry.id != itemId).toList(growable: false),
    );
  }

  void setOutputFileName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final stem = trimmed.toLowerCase().endsWith('.pdf')
        ? trimmed.substring(0, trimmed.length - 4)
        : trimmed;
    if (stem.isNotEmpty) {
      state = state.copyWith(outputFileName: stem);
    }
  }

  Future<PdfDocumentRecord?> merge() async {
    if (state.items.length < 2 || state.isMerging) return null;

    final policy = quotaPolicyReader();
    if (!policy.canRunAdvancedToolExport) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.dailyAdvancedLimitReached,
      );
      return null;
    }

    state = state.copyWith(
      isMerging: true,
      progress: 0.1,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? sub;
    try {
      sub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isMerging) {
          state = state.copyWith(progress: value.clamp(0.1, 1.0));
        }
      });

      final mergedInfo = await nativePdf.mergePdfs(
        MergePdfsRequest(
          inputPaths: state.items
              .map((entry) => entry.document.filePath)
              .toList(growable: false),
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: mergedInfo.path,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.merged,
        pageCount: mergedInfo.pageCount,
        fileSizeBytes: mergedInfo.fileSizeBytes,
        isEncrypted: false,
      );

      await policy.recordAdvancedToolExport();

      if (mounted) {
        state = state.copyWith(
          isMerging: false,
          progress: 1.0,
        );
      }
      return record;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isMerging: false,
          progress: 0.0,
          errorMessage: error.toString(),
        );
      }
      return null;
    } finally {
      await sub?.cancel();
    }
  }
}
