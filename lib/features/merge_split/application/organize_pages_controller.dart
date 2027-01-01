import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';
import '../domain/page_range_parser.dart';

/// Single editable page slot in Tab B (Split, Reorder, Delete & 90° Rotate).
@immutable
class EditablePageSlot {
  const EditablePageSlot({
    required this.slotId,
    required this.sourcePageIndex,
    this.rotationDegrees = 0,
    this.isSelected = false,
  });

  final String slotId;
  final int sourcePageIndex;
  final int rotationDegrees;
  final bool isSelected;

  int get normalizedRotation => ((rotationDegrees % 360) + 360) % 360;

  PageManipulationSpec toNativeSpec() => PageManipulationSpec(
        sourcePageIndex: sourcePageIndex,
        rotationDegrees: normalizedRotation,
      );

  EditablePageSlot copyWith({
    int? rotationDegrees,
    bool? isSelected,
  }) {
    return EditablePageSlot(
      slotId: slotId,
      sourcePageIndex: sourcePageIndex,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

/// Immutable state for [OrganizePagesController].
@immutable
class OrganizePagesState {
  const OrganizePagesState({
    required this.slots,
    required this.outputFileName,
    this.sourceDocument,
    this.rangeErrorCode,
    this.isExporting = false,
    this.progress = 0.0,
    this.errorMessage,
    this.quotaBlock,
  });

  final PdfDocumentRecord? sourceDocument;
  final List<EditablePageSlot> slots;
  final String outputFileName;
  final PageRangeErrorCode? rangeErrorCode;
  final bool isExporting;
  final double progress;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  bool get hasSource => sourceDocument != null && slots.isNotEmpty;
  int get selectedCount => slots.where((s) => s.isSelected).length;

  OrganizePagesState copyWith({
    PdfDocumentRecord? sourceDocument,
    List<EditablePageSlot>? slots,
    String? outputFileName,
    PageRangeErrorCode? rangeErrorCode,
    bool clearRangeError = false,
    bool? isExporting,
    double? progress,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return OrganizePagesState(
      sourceDocument: sourceDocument ?? this.sourceDocument,
      slots: slots ?? this.slots,
      outputFileName: outputFileName ?? this.outputFileName,
      rangeErrorCode:
          clearRangeError ? null : (rangeErrorCode ?? this.rangeErrorCode),
      isExporting: isExporting ?? this.isExporting,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// Controller driving Tab B (Visual Splitter, Extractor, Deleter & 90° Rotator).
class OrganizePagesController extends StateNotifier<OrganizePagesState> {
  OrganizePagesController({
    required this.nativePdf,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    PdfDocumentRecord? initialDocument,
  }) : super(
          const OrganizePagesState(
            slots: <EditablePageSlot>[],
            outputFileName: 'Organized_PDF',
          ),
        ) {
    if (initialDocument != null) {
      loadDocument(initialDocument);
    }
  }

  final NativePdfPlatform nativePdf;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;

  OrganizePagesState get currentState => state;

  void loadDocument(PdfDocumentRecord doc) {
    final total = doc.pageCount > 0 ? doc.pageCount : 1;
    final built = List<EditablePageSlot>.generate(
      total,
      (idx) => EditablePageSlot(
        slotId: 'slot_${doc.id}_$idx',
        sourcePageIndex: idx,
      ),
      growable: false,
    );
    state = state.copyWith(
      sourceDocument: doc,
      slots: built,
      outputFileName: '${doc.title}_organized',
      clearRangeError: true,
      clearError: true,
      clearQuotaBlock: true,
    );
  }

  void resetOriginal() {
    final src = state.sourceDocument;
    if (src != null) {
      loadDocument(src);
    }
  }

  void reorderSlots(int oldIndex, int newIndex) {
    final len = state.slots.length;
    if (oldIndex < 0 || oldIndex >= len) return;
    final target = newIndex.clamp(0, len - 1);
    if (oldIndex == target) return;

    final list = List<EditablePageSlot>.of(state.slots);
    final item = list.removeAt(oldIndex);
    list.insert(target, item);
    state = state.copyWith(slots: list, clearRangeError: true);
  }

  void rotateSlot90(String slotId) {
    state = state.copyWith(
      slots: state.slots.map((slot) {
        if (slot.slotId != slotId) return slot;
        return slot.copyWith(
          rotationDegrees: (slot.normalizedRotation + 90) % 360,
        );
      }).toList(growable: false),
    );
  }

  void deleteSlot(String slotId) {
    if (state.slots.length <= 1) return;
    state = state.copyWith(
      slots: state.slots
          .where((slot) => slot.slotId != slotId)
          .toList(growable: false),
      clearRangeError: true,
    );
  }

  void toggleSlotSelected(String slotId) {
    state = state.copyWith(
      slots: state.slots.map((slot) {
        if (slot.slotId != slotId) return slot;
        return slot.copyWith(isSelected: !slot.isSelected);
      }).toList(growable: false),
    );
  }

  void selectAll() {
    state = state.copyWith(
      slots: state.slots
          .map((s) => s.copyWith(isSelected: true))
          .toList(growable: false),
      clearRangeError: true,
    );
  }

  void rotateSelected90() {
    state = state.copyWith(
      slots: state.slots.map((slot) {
        if (!slot.isSelected) return slot;
        return slot.copyWith(
          rotationDegrees: (slot.normalizedRotation + 90) % 360,
        );
      }).toList(growable: false),
    );
  }

  void deleteSelected() {
    final unselected =
        state.slots.where((s) => !s.isSelected).toList(growable: false);
    if (unselected.isEmpty) {
      // Never delete the final remaining page; keep the first page unselected.
      final keptFirst = state.slots.first.copyWith(isSelected: false);
      state = state.copyWith(slots: <EditablePageSlot>[keptFirst]);
      return;
    }
    state = state.copyWith(slots: unselected);
  }

  bool selectRange(String expression) {
    final parsed = PageRangeParser.parse(
      expression,
      maxPageCount: state.slots.length,
    );
    if (!parsed.isValid) {
      state = state.copyWith(rangeErrorCode: parsed.error);
      return false;
    }
    final targetSet = parsed.pageIndicesZeroBased.toSet();
    final updated = <EditablePageSlot>[];
    for (var i = 0; i < state.slots.length; i++) {
      updated.add(state.slots[i].copyWith(isSelected: targetSet.contains(i)));
    }
    state = state.copyWith(slots: updated, clearRangeError: true);
    return true;
  }

  /// Extracts/keeps ONLY the current 1-based positions matched by [expression]
  /// in the user-specified order while preserving per-page rotation.
  bool extractKeepOnlyRange(String expression) {
    final parsed = PageRangeParser.parse(
      expression,
      maxPageCount: state.slots.length,
    );
    if (!parsed.isValid) {
      state = state.copyWith(rangeErrorCode: parsed.error);
      return false;
    }
    final extracted = parsed.pageIndicesZeroBased
        .map((pos) => state.slots[pos].copyWith(isSelected: false))
        .toList(growable: false);
    state = state.copyWith(
      slots: extracted,
      clearRangeError: true,
    );
    return true;
  }

  Future<PdfDocumentRecord?> exportOrganizedPdf() async {
    final src = state.sourceDocument;
    if (src == null || state.slots.isEmpty || state.isExporting) return null;

    final policy = quotaPolicyReader();
    if (!policy.canRunAdvancedToolExport) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.dailyAdvancedLimitReached,
      );
      return null;
    }

    state = state.copyWith(
      isExporting: true,
      progress: 0.1,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? sub;
    try {
      sub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isExporting) {
          state = state.copyWith(progress: value.clamp(0.1, 1.0));
        }
      });

      final organizedInfo = await nativePdf.organizePdf(
        OrganizePdfRequest(
          inputPath: src.filePath,
          keptPages:
              state.slots.map((s) => s.toNativeSpec()).toList(growable: false),
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: organizedInfo.path,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.organized,
        pageCount: organizedInfo.pageCount,
        fileSizeBytes: organizedInfo.fileSizeBytes,
        isEncrypted: false,
      );

      await policy.recordAdvancedToolExport();

      if (mounted) {
        state = state.copyWith(isExporting: false, progress: 1.0);
      }
      return record;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isExporting: false,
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
