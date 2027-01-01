import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';

/// Immutable state for the 3-Tier Offline Smart PDF Compressor.
@immutable
class PdfCompressorState {
  const PdfCompressorState({
    required this.selectedTier,
    required this.outputFileName,
    this.sourceDocument,
    this.isCompressing = false,
    this.progress = 0.0,
    this.lastResult,
    this.compressedRecord,
    this.errorMessage,
    this.quotaBlock,
  });

  final PdfDocumentRecord? sourceDocument;
  final CompressionTier selectedTier;
  final String outputFileName;
  final bool isCompressing;
  final double progress;
  final CompressPdfResult? lastResult;
  final PdfDocumentRecord? compressedRecord;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  PdfCompressorState copyWith({
    PdfDocumentRecord? sourceDocument,
    CompressionTier? selectedTier,
    String? outputFileName,
    bool? isCompressing,
    double? progress,
    CompressPdfResult? lastResult,
    bool clearResult = false,
    PdfDocumentRecord? compressedRecord,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return PdfCompressorState(
      sourceDocument: sourceDocument ?? this.sourceDocument,
      selectedTier: selectedTier ?? this.selectedTier,
      outputFileName: outputFileName ?? this.outputFileName,
      isCompressing: isCompressing ?? this.isCompressing,
      progress: progress ?? this.progress,
      lastResult: clearResult ? null : (lastResult ?? this.lastResult),
      compressedRecord:
          clearResult ? null : (compressedRecord ?? this.compressedRecord),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// Controller driving the 3-Tier Offline Smart PDF Compressor.
class PdfCompressorController extends StateNotifier<PdfCompressorState> {
  PdfCompressorController({
    required this.nativePdf,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    PdfDocumentRecord? initialDocument,
  }) : super(
          PdfCompressorState(
            sourceDocument: initialDocument,
            selectedTier: quotaPolicyReader().isProUnlocked
                ? CompressionTier.balanced140DpiPortal
                : CompressionTier.light200Dpi,
            outputFileName: initialDocument != null
                ? '${initialDocument.title}_compressed'
                : 'Compressed_PDF',
          ),
        );

  final NativePdfPlatform nativePdf;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;

  PdfCompressorState get currentState => state;

  void setSourceDocument(PdfDocumentRecord doc) {
    state = state.copyWith(
      sourceDocument: doc,
      outputFileName: '${doc.title}_compressed',
      clearResult: true,
      clearError: true,
      clearQuotaBlock: true,
    );
  }

  /// Selects a compression tier; if a Free user taps the Pro-gated `< 2 MB`
  /// Portal tier, surfaces `QuotaBlockReason.proPortalTierRequired` cleanly.
  bool selectTier(CompressionTier tier) {
    final policy = quotaPolicyReader();
    if (tier == CompressionTier.balanced140DpiPortal &&
        !policy.canUseUnder2MbPortalCompression) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.proPortalTierRequired,
        clearError: true,
      );
      return false;
    }
    state = state.copyWith(
      selectedTier: tier,
      clearQuotaBlock: true,
      clearError: true,
    );
    return true;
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

  void clearQuotaBlock() {
    state = state.copyWith(clearQuotaBlock: true);
  }

  Future<PdfDocumentRecord?> compress() async {
    final source = state.sourceDocument;
    if (source == null || state.isCompressing) return null;

    final policy = quotaPolicyReader();
    if (state.selectedTier == CompressionTier.balanced140DpiPortal &&
        !policy.canUseUnder2MbPortalCompression) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.proPortalTierRequired,
      );
      return null;
    }

    if (!policy.canRunAdvancedToolExport) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.dailyAdvancedLimitReached,
      );
      return null;
    }

    state = state.copyWith(
      isCompressing: true,
      progress: 0.08,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? progressSub;
    try {
      progressSub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isCompressing) {
          state = state.copyWith(progress: value.clamp(0.08, 1.0));
        }
      });

      final result = await nativePdf.compressPdf(
        CompressPdfRequest(
          inputPath: source.filePath,
          tier: state.selectedTier,
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: result.outputPath,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.compressed,
        pageCount: result.pageCount,
        fileSizeBytes: result.afterBytes,
        isEncrypted: false,
      );

      await policy.recordAdvancedToolExport();

      if (mounted) {
        state = state.copyWith(
          isCompressing: false,
          progress: 1.0,
          lastResult: result,
          compressedRecord: record,
        );
      }
      return record;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isCompressing: false,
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
