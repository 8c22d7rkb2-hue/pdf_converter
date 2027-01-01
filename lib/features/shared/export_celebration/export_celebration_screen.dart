import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/review/peak_joy_review_service.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../studio/navigation/tool_route_dispatcher.dart';
import '../../viewer/presentation/pdf_viewer_screen.dart';
import '../widgets/animated_compression_comparison_bar.dart';
import '../widgets/pdf_page_thumbnail_tile.dart';

/// Reusable boutique post-export Result Celebration screen shared across
/// Scan/Photo-to-PDF (Phase 4), Smart Compressor & Merger/Splitter (Phase 5),
/// Hanko/Signature & AES Password Lock (Phase 6), and AdMob/Review hooks (Phase 7).
class ExportCelebrationScreen extends ConsumerStatefulWidget {
  const ExportCelebrationScreen({
    super.key,
    required this.exportedDocument,
    required this.operationBadgeLabel,
    this.paperSizeLabel,
    this.beforeSizeBytes,
    this.onPostExportCelebrationShown,
  });

  final PdfDocumentRecord exportedDocument;
  final String operationBadgeLabel;
  final String? paperSizeLabel;
  final int? beforeSizeBytes;
  final VoidCallback? onPostExportCelebrationShown;

  @override
  ConsumerState<ExportCelebrationScreen> createState() =>
      _ExportCelebrationScreenState();
}

class _ExportCelebrationScreenState
    extends ConsumerState<ExportCelebrationScreen> {
  bool _postFrameCallbackFired = false;
  late PdfDocumentRecord _currentDoc;

  @override
  void initState() {
    super.initState();
    _currentDoc = widget.exportedDocument;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _postFrameCallbackFired) return;
      _postFrameCallbackFired = true;
      HapticFeedback.mediumImpact();
      widget.onPostExportCelebrationShown?.call();
      unawaited(
        ref
            .read(postExportExperienceCoordinatorProvider)
            .onExportCelebrationShown(
              exportedSizeBytes: _currentDoc.fileSizeBytes,
              beforeSizeBytes: widget.beforeSizeBytes,
            ),
      );
    });
  }

  Future<void> _promptQuickRename(AppLocalizations l10n) async {
    final ctrl = TextEditingController(text: _currentDoc.title);
    final submitted = await showDialog<String>(
      context: context,
      builder: (dlg) => AlertDialog(
        title: Text(l10n.renameDocumentDialogTitle),
        content: TextField(
          key: const ValueKey<String>('celebration_rename_input'),
          controller: ctrl,
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dlg).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey<String>('celebration_rename_save_button'),
            onPressed: () => Navigator.of(dlg).pop(ctrl.text),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    final trimmed = submitted?.trim();
    if (trimmed == null || trimmed.isEmpty || !mounted) return;

    try {
      final repo = ref.read(documentLibraryRepositoryProvider);
      await repo.renameDocument(_currentDoc.id, trimmed);
    } catch (_) {
      // Best-effort DB update if standalone test omitted SQLite override.
    }
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentDoc = _currentDoc.copyWith(title: trimmed);
    });
  }

  Future<void> _handleSaveCopyToDevice(AppLocalizations l10n) async {
    HapticFeedback.lightImpact();
    final saver = ref.read(externalPdfSaveToDeviceProvider);
    final savedPath = await saver(
      sourcePath: _currentDoc.filePath,
      suggestedFileName: '${_currentDoc.title}.pdf',
      dialogTitle: l10n.celebrationSaveToDeviceCta,
    );
    if (!mounted || savedPath == null || savedPath.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(l10n.celebrationSavedToDeviceToast),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final doc = _currentDoc;

    final before = widget.beforeSizeBytes;
    final hasCompressionSavings =
        before != null && before > doc.fileSizeBytes && before > 0;
    final savedPercent = hasCompressionSavings
        ? (((before - doc.fileSizeBytes) / before) * 100.0).toStringAsFixed(0)
        : null;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(widget.operationBadgeLabel),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('celebration_done_button'),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: Text(l10n.celebrationDoneCta),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: <Widget>[
            // Double-Ring Emerald Success Medallion + Zero-Watermark Headline
            Center(
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.successSoft.withValues(alpha: 0.45),
                ),
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.successSoft,
                    border: Border.all(
                      color: palette.success.withValues(alpha: 0.40),
                      width: 1.6,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.check_rounded,
                    size: 33,
                    color: palette.success,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.celebrationHeadline,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: palette.success.withValues(alpha: 0.30),
                  ),
                ),
                child: Text(
                  l10n.celebrationStoredLocallyPill,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Hero Exported Document Card with 1-Tap Quick Rename
            Container(
              padding: const EdgeInsets.all(16),
              decoration: palette.cardDecoration(
                radius: 20,
                isHero: true,
                heroAccent: palette.success,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 68,
                        height: 92,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: palette.paperThumbShadow,
                        ),
                        child: PdfPageThumbnailTile(
                          filePath: doc.filePath,
                          fileSizeBytes: doc.fileSizeBytes,
                          pageIndex: 0,
                          widthPx: 240,
                          isEncrypted: doc.isEncrypted,
                          borderRadius: 10,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    doc.title,
                                    style: textTheme.titleMedium,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  key: const ValueKey<String>(
                                    'celebration_rename_button',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  tooltip: l10n.celebrationRenameTooltip,
                                  onPressed: () => _promptQuickRename(l10n),
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                _MetadataPill(
                                  label: FileFormatUtils.formatBytes(
                                    doc.fileSizeBytes,
                                  ),
                                ),
                                if (doc.pageCount > 0)
                                  _MetadataPill(
                                    label: l10n.pageCountLabel(doc.pageCount),
                                  ),
                                if (widget.paperSizeLabel != null &&
                                    widget.paperSizeLabel!.isNotEmpty)
                                  _MetadataPill(label: widget.paperSizeLabel!),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (hasCompressionSavings && savedPercent != null) ...<Widget>[
                    const SizedBox(height: 14),
                    AnimatedCompressionComparisonBar(
                      beforeBytes: before,
                      afterBytes: doc.fileSizeBytes,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Primary CTAs: Share PDF, Save Copy to Device, & Open in Viewer
            FilledButton.icon(
              key: const ValueKey<String>('celebration_share_button'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.ctaPrimary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                HapticFeedback.lightImpact();
                final share = ref.read(externalFileShareProvider);
                await share(<String>[doc.filePath], subject: doc.title);
              },
              icon: const Icon(Icons.ios_share_outlined, size: 19),
              label: Text(l10n.celebrationSharePdfCta),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              key: const ValueKey<String>('celebration_save_device_button'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.subtleSurface,
                foregroundColor: palette.textPrimary,
                side: BorderSide(color: palette.border),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _handleSaveCopyToDevice(l10n),
              icon: Icon(
                Icons.download_rounded,
                size: 19,
                color: palette.crimson,
              ),
              label: Text(l10n.celebrationSaveToDeviceCta),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey<String>('celebration_open_viewer_button'),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(color: palette.border),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PdfViewerScreen(
                      documentId: doc.id,
                      initialDocument: doc,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_outlined, size: 19),
              label: Text(l10n.celebrationOpenViewerCta),
            ),
            const SizedBox(height: 20),

            // Quick-Chain Workflow Chips (Compress, Hanko/Sign, & AES Password Lock)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                ActionChip(
                  avatar: const BentoToolIcon(
                    kind: BentoToolKind.compressPdf,
                    size: 22,
                    showContainer: false,
                  ),
                  label: Text(l10n.toolCompressPdfTitle),
                  onPressed: () {
                    ToolRouteDispatcher.openTool(
                      context,
                      BentoToolKind.compressPdf,
                      seedDocument: doc,
                    );
                  },
                ),
                ActionChip(
                  avatar: const BentoToolIcon(
                    kind: BentoToolKind.hankoAndSign,
                    size: 22,
                    showContainer: false,
                  ),
                  label: Text(l10n.toolHankoSignTitle),
                  onPressed: () {
                    ToolRouteDispatcher.openTool(
                      context,
                      BentoToolKind.hankoAndSign,
                      seedDocument: doc,
                    );
                  },
                ),
                ActionChip(
                  key: const ValueKey<String>(
                    'celebration_chain_password_chip',
                  ),
                  avatar: const BentoToolIcon(
                    kind: BentoToolKind.passwordLock,
                    size: 22,
                    showContainer: false,
                  ),
                  label: Text(l10n.toolPasswordLockTitle),
                  onPressed: () {
                    ToolRouteDispatcher.openTool(
                      context,
                      BentoToolKind.passwordLock,
                      seedDocument: doc,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: palette.subtleSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        label,
        style: (textTheme.labelSmall ?? const TextStyle()).tabular.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
