import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';
import '../domain/signature_stroke_model.dart';

/// Single placed vector signature or Japanese Hanko stamp stored in normalized
/// `[0.0 .. 1.0]` PDF page coordinates.
@immutable
class PlacedOverlayItem {
  const PlacedOverlayItem({
    required this.id,
    required this.kind,
    required this.label,
    required this.pageIndex,
    required this.normalizedLeft,
    required this.normalizedTop,
    required this.normalizedWidth,
    required this.normalizedHeight,
    required this.pngBytes,
    required this.aspectRatio,
    this.rotationDegrees = 0.0,
  });

  final String id;
  final SavedStampKind kind;
  final String label;
  final int pageIndex;
  final double normalizedLeft;
  final double normalizedTop;
  final double normalizedWidth;
  final double normalizedHeight;
  final Uint8List pngBytes;
  final double aspectRatio;
  final double rotationDegrees;

  PdfOverlayStampSpec toNativeOverlaySpec() => PdfOverlayStampSpec(
        pageIndex: pageIndex,
        normalizedLeft: normalizedLeft.clamp(0.0, 1.0 - normalizedWidth),
        normalizedTop: normalizedTop.clamp(0.0, 1.0 - normalizedHeight),
        normalizedWidth: normalizedWidth.clamp(0.03, 1.0),
        normalizedHeight: normalizedHeight.clamp(0.03, 1.0),
        pngBytes: pngBytes,
        rotationDegrees: rotationDegrees,
      );

  PlacedOverlayItem copyWith({
    int? pageIndex,
    double? normalizedLeft,
    double? normalizedTop,
    double? normalizedWidth,
    double? normalizedHeight,
    double? rotationDegrees,
  }) {
    final w = (normalizedWidth ?? this.normalizedWidth).clamp(0.04, 0.92);
    final h = (normalizedHeight ?? this.normalizedHeight).clamp(0.03, 0.92);
    final l = (normalizedLeft ?? this.normalizedLeft).clamp(0.0, 1.0 - w);
    final t = (normalizedTop ?? this.normalizedTop).clamp(0.0, 1.0 - h);

    return PlacedOverlayItem(
      id: id,
      kind: kind,
      label: label,
      pageIndex: pageIndex ?? this.pageIndex,
      normalizedLeft: l,
      normalizedTop: t,
      normalizedWidth: w,
      normalizedHeight: h,
      pngBytes: pngBytes,
      aspectRatio: aspectRatio,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
    );
  }
}

/// Immutable state for [SignHankoController].
@immutable
class SignHankoState {
  const SignHankoState({
    required this.overlays,
    required this.outputFileName,
    this.sourceDocument,
    this.activePageIndex = 0,
    this.pageWidthPt = 595.28,
    this.pageHeightPt = 841.89,
    this.selectedOverlayId,
    this.isBurningIn = false,
    this.progress = 0.0,
    this.errorMessage,
    this.quotaBlock,
  });

  final PdfDocumentRecord? sourceDocument;
  final int activePageIndex;
  final double pageWidthPt;
  final double pageHeightPt;
  final List<PlacedOverlayItem> overlays;
  final String? selectedOverlayId;
  final String outputFileName;
  final bool isBurningIn;
  final double progress;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  int get pageCount => sourceDocument == null
      ? 0
      : (sourceDocument!.pageCount > 0 ? sourceDocument!.pageCount : 1);

  List<PlacedOverlayItem> get activePageOverlays =>
      overlays.where((o) => o.pageIndex == activePageIndex).toList();

  PlacedOverlayItem? get selectedOverlay {
    final id = selectedOverlayId;
    if (id == null) return null;
    for (final item in overlays) {
      if (item.id == id) return item;
    }
    return null;
  }

  int countOverlaysOnPage(int index) =>
      overlays.where((o) => o.pageIndex == index).length;

  SignHankoState copyWith({
    PdfDocumentRecord? sourceDocument,
    int? activePageIndex,
    double? pageWidthPt,
    double? pageHeightPt,
    List<PlacedOverlayItem>? overlays,
    String? selectedOverlayId,
    bool clearSelection = false,
    String? outputFileName,
    bool? isBurningIn,
    double? progress,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return SignHankoState(
      sourceDocument: sourceDocument ?? this.sourceDocument,
      activePageIndex: activePageIndex ?? this.activePageIndex,
      pageWidthPt: pageWidthPt ?? this.pageWidthPt,
      pageHeightPt: pageHeightPt ?? this.pageHeightPt,
      overlays: overlays ?? this.overlays,
      selectedOverlayId: clearSelection
          ? null
          : (selectedOverlayId ?? this.selectedOverlayId),
      outputFileName: outputFileName ?? this.outputFileName,
      isBurningIn: isBurningIn ?? this.isBurningIn,
      progress: progress ?? this.progress,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// State controller managing multi-page Signature & Hanko overlay placement,
/// scaling, rotation, and vector-preserving native PDF burn-in.
class SignHankoController extends StateNotifier<SignHankoState> {
  SignHankoController({
    required this.nativePdf,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    PdfDocumentRecord? initialDocument,
  }) : super(
          SignHankoState(
            sourceDocument: initialDocument,
            overlays: const <PlacedOverlayItem>[],
            outputFileName: initialDocument != null
                ? '${initialDocument.title}_signed'
                : 'Signed_Document',
          ),
        ) {
    if (initialDocument != null) {
      _refreshDocumentGeometry(initialDocument);
    }
  }

  final NativePdfPlatform nativePdf;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;

  int _overlaySeq = 0;

  SignHankoState get currentState => state;

  Future<void> setSourceDocument(PdfDocumentRecord doc) async {
    state = state.copyWith(
      sourceDocument: doc,
      activePageIndex: 0,
      overlays: const <PlacedOverlayItem>[],
      clearSelection: true,
      outputFileName: '${doc.title}_signed',
      clearError: true,
      clearQuotaBlock: true,
    );
    await _refreshDocumentGeometry(doc);
  }

  Future<void> _refreshDocumentGeometry(PdfDocumentRecord doc) async {
    try {
      final info = await nativePdf.inspectPdf(doc.filePath);
      if (mounted && state.sourceDocument?.id == doc.id) {
        state = state.copyWith(
          pageWidthPt:
              info.firstPageWidthPt > 0 ? info.firstPageWidthPt : 595.28,
          pageHeightPt:
              info.firstPageHeightPt > 0 ? info.firstPageHeightPt : 841.89,
        );
      }
    } catch (_) {
      // Keep default A4 aspect ratio if inspection fails.
    }
  }

  void setActivePageIndex(int pageIndex) {
    if (pageIndex < 0 || pageIndex >= state.pageCount) return;
    state = state.copyWith(
      activePageIndex: pageIndex,
      clearSelection: true,
    );
  }

  void selectOverlay(String? overlayId) {
    if (overlayId == null) {
      state = state.copyWith(clearSelection: true);
    } else {
      state = state.copyWith(selectedOverlayId: overlayId);
    }
  }

  /// Places a newly drawn or saved stamp onto the active page.
  bool addOverlay({
    required SavedStampKind kind,
    required String label,
    required Uint8List pngBytes,
    required double aspectRatio,
  }) {
    final policy = quotaPolicyReader();
    if (kind == SavedStampKind.hanko && !policy.canUseHankoSuite) {
      state = state.copyWith(quotaBlock: QuotaBlockReason.hankoProRequired);
      return false;
    }

    _overlaySeq += 1;
    final id = 'ov_$_overlaySeq';
    final safeAspect = aspectRatio.clamp(0.2, 6.0);
    final pageAspect =
        (state.pageHeightPt <= 0) ? 0.707 : state.pageWidthPt / state.pageHeightPt;

    final baseNormW = kind == SavedStampKind.hanko ? 0.17 : 0.30;
    final rawNormH = (baseNormW * pageAspect) / safeAspect;
    final normW = baseNormW.clamp(0.06, 0.75);
    final normH = rawNormH.clamp(0.05, 0.75);

    final samePageCount = state.countOverlaysOnPage(state.activePageIndex);
    final cascade = (samePageCount % 5) * 0.035;
    final left = (0.58 - normW / 2 + cascade).clamp(0.04, 1.0 - normW);
    final top = (0.72 - normH / 2 + cascade).clamp(0.04, 1.0 - normH);

    final added = PlacedOverlayItem(
      id: id,
      kind: kind,
      label: label,
      pageIndex: state.activePageIndex,
      normalizedLeft: left,
      normalizedTop: top,
      normalizedWidth: normW,
      normalizedHeight: normH,
      pngBytes: pngBytes,
      aspectRatio: safeAspect,
    );

    state = state.copyWith(
      overlays: <PlacedOverlayItem>[...state.overlays, added],
      selectedOverlayId: id,
      clearQuotaBlock: true,
      clearError: true,
    );
    return true;
  }

  void updateOverlayNormalizedRect(
    String id, {
    required double normalizedLeft,
    required double normalizedTop,
    double? normalizedWidth,
    double? normalizedHeight,
    double? rotationDegrees,
  }) {
    final updated = state.overlays.map((item) {
      if (item.id != id) return item;
      return item.copyWith(
        normalizedLeft: normalizedLeft,
        normalizedTop: normalizedTop,
        normalizedWidth: normalizedWidth,
        normalizedHeight: normalizedHeight,
        rotationDegrees: rotationDegrees,
      );
    }).toList(growable: false);

    state = state.copyWith(overlays: updated, selectedOverlayId: id);
  }

  void moveOverlayByNormalizedDelta(
    String id, {
    required double deltaNormX,
    required double deltaNormY,
  }) {
    final target = state.overlays.where((o) => o.id == id).firstOrNull;
    if (target == null) return;
    updateOverlayNormalizedRect(
      id,
      normalizedLeft: target.normalizedLeft + deltaNormX,
      normalizedTop: target.normalizedTop + deltaNormY,
    );
  }

  void scaleSelectedOverlay(double scaleFactor) {
    final current = state.selectedOverlay;
    if (current == null) return;

    final nextW = (current.normalizedWidth * scaleFactor).clamp(0.05, 0.90);
    final appliedFactor = nextW / current.normalizedWidth;
    final nextH = (current.normalizedHeight * appliedFactor).clamp(0.04, 0.90);

    final centerX = current.normalizedLeft + current.normalizedWidth / 2;
    final centerY = current.normalizedTop + current.normalizedHeight / 2;

    updateOverlayNormalizedRect(
      current.id,
      normalizedLeft: centerX - nextW / 2,
      normalizedTop: centerY - nextH / 2,
      normalizedWidth: nextW,
      normalizedHeight: nextH,
    );
  }

  void rotateSelectedOverlay(double deltaDegrees) {
    final current = state.selectedOverlay;
    if (current == null) return;
    final nextDeg = (current.rotationDegrees + deltaDegrees) % 360.0;
    updateOverlayNormalizedRect(
      current.id,
      normalizedLeft: current.normalizedLeft,
      normalizedTop: current.normalizedTop,
      rotationDegrees: nextDeg,
    );
  }

  void resetSelectedOverlayRotation() {
    final current = state.selectedOverlay;
    if (current == null) return;
    updateOverlayNormalizedRect(
      current.id,
      normalizedLeft: current.normalizedLeft,
      normalizedTop: current.normalizedTop,
      rotationDegrees: 0.0,
    );
  }

  void duplicateSelectedOverlay() {
    final current = state.selectedOverlay;
    if (current == null) return;
    _overlaySeq += 1;
    final copyId = 'ov_$_overlaySeq';
    final dup = PlacedOverlayItem(
      id: copyId,
      kind: current.kind,
      label: current.label,
      pageIndex: current.pageIndex,
      normalizedLeft:
          (current.normalizedLeft + 0.04).clamp(0.0, 1.0 - current.normalizedWidth),
      normalizedTop:
          (current.normalizedTop + 0.04).clamp(0.0, 1.0 - current.normalizedHeight),
      normalizedWidth: current.normalizedWidth,
      normalizedHeight: current.normalizedHeight,
      pngBytes: current.pngBytes,
      aspectRatio: current.aspectRatio,
      rotationDegrees: current.rotationDegrees,
    );
    state = state.copyWith(
      overlays: <PlacedOverlayItem>[...state.overlays, dup],
      selectedOverlayId: copyId,
    );
  }

  void deleteOverlay(String id) {
    final remaining =
        state.overlays.where((o) => o.id != id).toList(growable: false);
    state = state.copyWith(
      overlays: remaining,
      clearSelection: state.selectedOverlayId == id,
    );
  }

  Future<PdfDocumentRecord?> applyAndBurnIn() async {
    final source = state.sourceDocument;
    if (source == null || state.overlays.isEmpty || state.isBurningIn) {
      return null;
    }

    final policy = quotaPolicyReader();
    final containsHanko =
        state.overlays.any((o) => o.kind == SavedStampKind.hanko);
    if (containsHanko && !policy.canUseHankoSuite) {
      state = state.copyWith(quotaBlock: QuotaBlockReason.hankoProRequired);
      return null;
    }

    if (!policy.canRunAdvancedToolExport) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.dailyAdvancedLimitReached,
      );
      return null;
    }

    state = state.copyWith(
      isBurningIn: true,
      progress: 0.1,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? progressSub;
    try {
      progressSub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isBurningIn) {
          state = state.copyWith(progress: value.clamp(0.1, 1.0));
        }
      });

      final specs = state.overlays
          .map((item) => item.toNativeOverlaySpec())
          .toList(growable: false);

      final outInfo = await nativePdf.burnInOverlays(
        BurnInOverlaysRequest(
          inputPath: source.filePath,
          overlays: specs,
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: outInfo.path,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.signedHanko,
        pageCount: outInfo.pageCount,
        fileSizeBytes: outInfo.fileSizeBytes,
        isEncrypted: false,
      );

      await policy.recordAdvancedToolExport();

      if (mounted) {
        state = state.copyWith(isBurningIn: false, progress: 1.0);
      }
      return record;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isBurningIn: false,
          progress: 0.0,
          errorMessage: error.toString(),
        );
      }
      return null;
    } finally {
      await progressSub?.cancel();
    }
  }
}
