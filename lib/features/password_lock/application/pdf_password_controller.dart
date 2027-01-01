import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';

/// Modes supported inside the Offline AES Password Studio.
enum PasswordStudioMode {
  lockPdf,
  unlockPdf,
}

/// Typed inline validation error codes for localized rendering.
enum PasswordValidationError {
  emptyPassword,
  passwordMismatch,
  invalidCurrentPassword,
}

/// Immutable state for [PdfPasswordController].
@immutable
class PdfPasswordState {
  const PdfPasswordState({
    required this.mode,
    required this.outputFileName,
    this.sourceDocument,
    this.isProcessing = false,
    this.progress = 0.0,
    this.validationError,
    this.errorMessage,
    this.quotaBlock,
  });

  final PasswordStudioMode mode;
  final PdfDocumentRecord? sourceDocument;
  final String outputFileName;
  final bool isProcessing;
  final double progress;
  final PasswordValidationError? validationError;
  final String? errorMessage;
  final QuotaBlockReason? quotaBlock;

  PdfPasswordState copyWith({
    PasswordStudioMode? mode,
    PdfDocumentRecord? sourceDocument,
    bool clearSource = false,
    String? outputFileName,
    bool? isProcessing,
    double? progress,
    PasswordValidationError? validationError,
    bool clearValidationError = false,
    String? errorMessage,
    bool clearError = false,
    QuotaBlockReason? quotaBlock,
    bool clearQuotaBlock = false,
  }) {
    return PdfPasswordState(
      mode: mode ?? this.mode,
      sourceDocument:
          clearSource ? null : (sourceDocument ?? this.sourceDocument),
      outputFileName: outputFileName ?? this.outputFileName,
      isProcessing: isProcessing ?? this.isProcessing,
      progress: progress ?? this.progress,
      validationError: clearValidationError
          ? null
          : (validationError ?? this.validationError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      quotaBlock: clearQuotaBlock ? null : (quotaBlock ?? this.quotaBlock),
    );
  }
}

/// Controller driving offline AES PDF encryption (`lockPdfWithPassword`) and
/// decryption (`unlockPdfWithPassword`).
class PdfPasswordController extends StateNotifier<PdfPasswordState> {
  PdfPasswordController({
    required this.nativePdf,
    required this.libraryRepository,
    required this.quotaPolicyReader,
    PdfDocumentRecord? initialDocument,
  }) : super(
          PdfPasswordState(
            mode: (initialDocument?.isEncrypted ?? false)
                ? PasswordStudioMode.unlockPdf
                : PasswordStudioMode.lockPdf,
            sourceDocument: initialDocument,
            outputFileName: initialDocument != null
                ? '${initialDocument.title}_${initialDocument.isEncrypted ? "unlocked" : "locked"}'
                : 'Protected_PDF',
          ),
        );

  final NativePdfPlatform nativePdf;
  final DocumentLibraryRepository libraryRepository;
  final StudioQuotaPolicy Function() quotaPolicyReader;

  PdfPasswordState get currentState => state;

  void setMode(PasswordStudioMode nextMode) {
    if (state.mode == nextMode) return;
    final src = state.sourceDocument;
    final keepSrc = src != null &&
        ((nextMode == PasswordStudioMode.unlockPdf && src.isEncrypted) ||
            (nextMode == PasswordStudioMode.lockPdf && !src.isEncrypted));

    state = state.copyWith(
      mode: nextMode,
      clearSource: !keepSrc,
      outputFileName: keepSrc
          ? '${src.title}_${nextMode == PasswordStudioMode.unlockPdf ? "unlocked" : "locked"}'
          : (nextMode == PasswordStudioMode.unlockPdf
              ? 'Unlocked_PDF'
              : 'Protected_PDF'),
      clearValidationError: true,
      clearError: true,
      clearQuotaBlock: true,
    );
  }

  void setSourceDocument(PdfDocumentRecord doc) {
    final autoMode = doc.isEncrypted
        ? PasswordStudioMode.unlockPdf
        : PasswordStudioMode.lockPdf;
    state = state.copyWith(
      mode: autoMode,
      sourceDocument: doc,
      outputFileName:
          '${doc.title}_${doc.isEncrypted ? "unlocked" : "locked"}',
      clearValidationError: true,
      clearError: true,
      clearQuotaBlock: true,
    );
  }

  void clearValidationErrors() {
    if (state.validationError != null || state.errorMessage != null) {
      state = state.copyWith(clearValidationError: true, clearError: true);
    }
  }

  Future<PdfDocumentRecord?> lockPdf({
    required String openPassword,
    required String confirmOpenPassword,
    String? ownerPassword,
  }) async {
    final source = state.sourceDocument;
    if (source == null || state.isProcessing) return null;

    final policy = quotaPolicyReader();
    if (!policy.canUseAesPasswordLock) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.passwordLockProRequired,
      );
      return null;
    }

    if (openPassword.isEmpty) {
      state = state.copyWith(
        validationError: PasswordValidationError.emptyPassword,
      );
      return null;
    }

    if (openPassword != confirmOpenPassword) {
      state = state.copyWith(
        validationError: PasswordValidationError.passwordMismatch,
      );
      return null;
    }

    state = state.copyWith(
      isProcessing: true,
      progress: 0.15,
      clearValidationError: true,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? progressSub;
    try {
      progressSub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isProcessing) {
          state = state.copyWith(progress: value.clamp(0.15, 1.0));
        }
      });

      final trimmedOwner = ownerPassword?.trim();
      final outInfo = await nativePdf.lockPdfWithPassword(
        PasswordProtectRequest(
          inputPath: source.filePath,
          userPassword: openPassword,
          ownerPassword:
              (trimmedOwner != null && trimmedOwner.isNotEmpty)
                  ? trimmedOwner
                  : null,
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: outInfo.path,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.passwordLocked,
        pageCount: outInfo.pageCount,
        fileSizeBytes: outInfo.fileSizeBytes,
        isEncrypted: true,
      );

      if (mounted) {
        state = state.copyWith(isProcessing: false, progress: 1.0);
      }
      return record;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isProcessing: false,
          progress: 0.0,
          errorMessage: error.toString(),
        );
      }
      return null;
    } finally {
      await progressSub?.cancel();
    }
  }

  Future<PdfDocumentRecord?> unlockPdf({
    required String currentPassword,
  }) async {
    final source = state.sourceDocument;
    if (source == null || state.isProcessing) return null;

    final policy = quotaPolicyReader();
    if (!policy.canUseAesPasswordLock) {
      state = state.copyWith(
        quotaBlock: QuotaBlockReason.passwordLockProRequired,
      );
      return null;
    }

    if (currentPassword.isEmpty) {
      state = state.copyWith(
        validationError: PasswordValidationError.emptyPassword,
      );
      return null;
    }

    state = state.copyWith(
      isProcessing: true,
      progress: 0.15,
      clearValidationError: true,
      clearError: true,
      clearQuotaBlock: true,
    );

    StreamSubscription<double>? progressSub;
    try {
      progressSub = nativePdf.operationProgressStream.listen((value) {
        if (mounted && state.isProcessing) {
          state = state.copyWith(progress: value.clamp(0.15, 1.0));
        }
      });

      final outInfo = await nativePdf.unlockPdfWithPassword(
        UnlockPdfRequest(
          inputPath: source.filePath,
          password: currentPassword,
          outputFileName: '${state.outputFileName}.pdf',
        ),
      );

      final record = await libraryRepository.registerGeneratedPdf(
        filePath: outInfo.path,
        title: state.outputFileName,
        sourceTool: DocumentSourceTool.passwordUnlocked,
        pageCount: outInfo.pageCount,
        fileSizeBytes: outInfo.fileSizeBytes,
        isEncrypted: false,
      );

      if (mounted) {
        state = state.copyWith(isProcessing: false, progress: 1.0);
      }
      return record;
    } on NativePdfException catch (error) {
      if (mounted) {
        if (error.code == NativePdfException.invalidPassword ||
            error.code == NativePdfException.passwordRequired) {
          state = state.copyWith(
            isProcessing: false,
            progress: 0.0,
            validationError: PasswordValidationError.invalidCurrentPassword,
          );
        } else {
          state = state.copyWith(
            isProcessing: false,
            progress: 0.0,
            errorMessage: error.message,
          );
        }
      }
      return null;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(
          isProcessing: false,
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
