import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../compressor/presentation/pdf_compressor_screen.dart';
import '../../library/data/document_library_repository.dart';
import '../../merge_split/presentation/merge_split_studio_screen.dart';
import '../../password_lock/presentation/pdf_password_studio_screen.dart';
import '../../pdf_to_images/presentation/pdf_to_images_screen.dart';
import '../../scan_to_pdf/application/scan_to_pdf_controller.dart';
import '../../scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../sign_hanko/presentation/sign_hanko_studio_screen.dart';
import '../../vault/presentation/vault_shell_screen.dart';

/// Central typed route dispatcher connecting Bento Home Hub, PDF Viewer Quick
/// Actions, and Export Celebration Quick-Chain workflows to every studio tool.
abstract final class ToolRouteDispatcher {
  static Future<void> openTool(
    BuildContext context,
    BentoToolKind kind, {
    PdfDocumentRecord? seedDocument,
    bool autoTriggerScannerOnOpen = true,
  }) async {
    var effectiveSeed = seedDocument;
    final toolRequiresUnlockedPdf = kind == BentoToolKind.compressPdf ||
        kind == BentoToolKind.mergeSplit ||
        kind == BentoToolKind.pdfToImage ||
        kind == BentoToolKind.hankoAndSign;

    if (effectiveSeed != null &&
        effectiveSeed.isEncrypted &&
        toolRequiresUnlockedPdf) {
      final container = ProviderScope.containerOf(context, listen: false);
      final unlocked =
          await PdfSourceSelectorSheet.ensureDocumentUnlockedForToolWithContainer(
        context: context,
        container: container,
        document: effectiveSeed,
      );
      if (unlocked == null || !context.mounted) {
        return;
      }
      effectiveSeed = unlocked;
    }

    final Widget destination = switch (kind) {
      BentoToolKind.cameraScan => ScanToPdfStudioScreen(
          initialMode: ScanLaunchMode.cameraScan,
          autoTriggerScannerOnOpen: autoTriggerScannerOnOpen,
        ),
      BentoToolKind.photoToPdf => const ScanToPdfStudioScreen(
          initialMode: ScanLaunchMode.photoGallery,
          autoTriggerScannerOnOpen: false,
        ),
      BentoToolKind.compressPdf => PdfCompressorScreen(
          initialDocument: effectiveSeed,
        ),
      BentoToolKind.mergeSplit => MergeSplitStudioScreen(
          initialDocument: effectiveSeed,
        ),
      BentoToolKind.pdfToImage => PdfToImagesScreen(
          initialDocument: effectiveSeed,
        ),
      BentoToolKind.hankoAndSign => SignAndHankoStudioScreen(
          initialDocument: effectiveSeed,
        ),
      BentoToolKind.passwordLock => PdfPasswordStudioScreen(
          initialDocument: effectiveSeed,
        ),
      BentoToolKind.privateVault => const PrivateVaultScreen(
          showStandaloneAppBar: true,
        ),
      BentoToolKind.browseFiles => const ScanToPdfStudioScreen(
          initialMode: ScanLaunchMode.photoGallery,
          autoTriggerScannerOnOpen: false,
        ),
    };

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }
}

/// Retained workspace summary card widget for backward compatibility with Phase 3 route tests.
class ToolStudioWorkspaceScreen extends StatelessWidget {
  const ToolStudioWorkspaceScreen({
    super.key,
    required this.kind,
    this.seedDocument,
  });

  final BentoToolKind kind;
  final PdfDocumentRecord? seedDocument;

  String _titleForKind(AppLocalizations l10n) {
    return switch (kind) {
      BentoToolKind.photoToPdf => l10n.toolPhotoToPdfTitle,
      BentoToolKind.cameraScan => l10n.toolCameraScanTitle,
      BentoToolKind.compressPdf => l10n.toolCompressPdfTitle,
      BentoToolKind.mergeSplit => l10n.toolMergeSplitTitle,
      BentoToolKind.pdfToImage => l10n.toolPdfToImageTitle,
      BentoToolKind.hankoAndSign => l10n.toolHankoSignTitle,
      BentoToolKind.passwordLock => l10n.toolPasswordLockTitle,
      BentoToolKind.privateVault => l10n.toolPrivateVaultTitle,
      BentoToolKind.browseFiles => l10n.scanIntakeFilesTitle,
    };
  }

  String _subtitleForKind(AppLocalizations l10n) {
    return switch (kind) {
      BentoToolKind.photoToPdf => l10n.toolPhotoToPdfSubtitle,
      BentoToolKind.cameraScan => l10n.toolCameraScanSubtitle,
      BentoToolKind.compressPdf => l10n.toolCompressPdfSubtitle,
      BentoToolKind.mergeSplit => l10n.toolMergeSplitSubtitle,
      BentoToolKind.pdfToImage => l10n.toolPdfToImageSubtitle,
      BentoToolKind.hankoAndSign => l10n.toolHankoSignSubtitle,
      BentoToolKind.passwordLock => l10n.toolPasswordLockSubtitle,
      BentoToolKind.privateVault => l10n.toolPrivateVaultSubtitle,
      BentoToolKind.browseFiles => l10n.scanIntakeFilesSubtitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final title = _titleForKind(l10n);

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  BentoToolIcon(kind: kind, size: 60),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _subtitleForKind(l10n),
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtleSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.border),
                    ),
                    child: Text(
                      seedDocument != null
                          ? l10n.toolWorkspaceTargetDocument(
                              seedDocument!.title,
                            )
                          : l10n.toolWorkspaceNoDocument,
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
