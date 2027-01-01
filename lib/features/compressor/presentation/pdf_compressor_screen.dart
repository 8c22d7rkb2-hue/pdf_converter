import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../shared/export_celebration/export_celebration_screen.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../shared/widgets/animated_compression_comparison_bar.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../../viewer/presentation/pdf_viewer_screen.dart';
import '../application/pdf_compressor_controller.dart';

/// 3-Tier Offline Smart PDF Compressor Studio Screen.
class PdfCompressorScreen extends ConsumerStatefulWidget {
  const PdfCompressorScreen({
    super.key,
    this.initialDocument,
  });

  final PdfDocumentRecord? initialDocument;

  @override
  ConsumerState<PdfCompressorScreen> createState() =>
      _PdfCompressorScreenState();
}

class _PdfCompressorScreenState extends ConsumerState<PdfCompressorScreen> {
  PdfCompressorController? _controller;
  VoidCallback? _removeListener;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ctrl = PdfCompressorController(
      nativePdf: ref.read(nativePdfPlatformProvider),
      libraryRepository: ref.read(documentLibraryRepositoryProvider),
      quotaPolicyReader: () => ref.read(studioQuotaPolicyProvider),
      initialDocument: widget.initialDocument,
    );
    _controller = ctrl;
    _removeListener = ctrl.addListener((_) {
      if (mounted) setState(() {});
    }, fireImmediately: false);
  }

  @override
  void dispose() {
    _removeListener?.call();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final quota = ref.watch(studioQuotaPolicyProvider);
    final ctrl = _controller;
    if (ctrl == null) return const SizedBox.shrink();
    final state = ctrl.currentState;
    final source = state.sourceDocument;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(l10n.compressorScreenTitle),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: <Widget>[
                  if (!quota.isProUnlocked)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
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
                          l10n.quotaRemainingAdvancedBanner(
                            quota.remainingFreeAdvancedExportsToday,
                            StudioQuotaPolicy.freeAdvancedExportsPerDay,
                          ),
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .tabular
                              .copyWith(color: palette.textPrimary),
                        ),
                      ),
                    ),

                  if (state.quotaBlock != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        key: const ValueKey<String>('compressor_quota_banner'),
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                        decoration: BoxDecoration(
                          color: palette.crimsonSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: palette.crimson.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.workspace_premium_outlined,
                                  size: 18,
                                  color: palette.crimson,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    localizedQuotaBlockMessage(
                                      l10n,
                                      state.quotaBlock!,
                                    ),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => showProUpgradePromptSheet(
                                  context,
                                  reason: state.quotaBlock!,
                                ),
                                child: Text(
                                  l10n.upgradeToProShort,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (source == null)
                    PdfSourceSelectorCard(
                      onDocumentSelected: ctrl.setSourceDocument,
                    )
                  else ...<Widget>[
                    // Selected Source Document Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: palette.cardDecoration(radius: 18),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 64,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: palette.paperThumbShadow,
                            ),
                            child: PdfPageThumbnailTile(
                              filePath: source.filePath,
                              fileSizeBytes: source.fileSizeBytes,
                              widthPx: 180,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  source.title,
                                  style: textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${FileFormatUtils.formatBytes(source.fileSizeBytes)} • '
                                  '${l10n.pageCountLabel(source.pageCount)}',
                                  style: (textTheme.bodySmall ??
                                          const TextStyle())
                                      .tabular,
                                ),
                              ],
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 118),
                            child: TextButton(
                              key: const ValueKey<String>(
                                'compressor_change_pdf_button',
                              ),
                              onPressed: state.isCompressing
                                  ? null
                                  : () async {
                                      final next =
                                          await PdfSourceSelectorSheet.pickSingle(
                                        context: context,
                                        ref: ref,
                                      );
                                      if (next != null) {
                                        ctrl.setSourceDocument(next);
                                      }
                                    },
                              child: Text(
                                l10n.changePdfButton,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3 Compression Tiers
                    _CompressionTierCard(
                      key: const ValueKey<String>('tier_card_light200Dpi'),
                      title: l10n.compressionLightTitle,
                      subtitle: l10n.compressionLightSubtitle,
                      selected:
                          state.selectedTier == CompressionTier.light200Dpi,
                      showProBadge: false,
                      onTap: () => ctrl.selectTier(CompressionTier.light200Dpi),
                    ),
                    const SizedBox(height: 10),
                    _CompressionTierCard(
                      key: const ValueKey<String>(
                        'tier_card_balanced140DpiPortal',
                      ),
                      title: l10n.compressionBalancedTitle,
                      subtitle: l10n.compressionBalancedSubtitle,
                      selected: state.selectedTier ==
                          CompressionTier.balanced140DpiPortal,
                      showProBadge: !quota.canUseUnder2MbPortalCompression,
                      proBadgeText: l10n.proBadgeShort,
                      onTap: () {
                        final allowed = ctrl.selectTier(
                          CompressionTier.balanced140DpiPortal,
                        );
                        if (!allowed) {
                          showProUpgradePromptSheet(
                            context,
                            reason: QuotaBlockReason.proPortalTierRequired,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    _CompressionTierCard(
                      key: const ValueKey<String>('tier_card_max96Dpi'),
                      title: l10n.compressionMaxTitle,
                      subtitle: l10n.compressionMaxSubtitle,
                      selected: state.selectedTier == CompressionTier.max96Dpi,
                      showProBadge: false,
                      onTap: () => ctrl.selectTier(CompressionTier.max96Dpi),
                    ),

                    // Post-Compression Animated Before -> After Comparison & Actions
                    if (state.lastResult != null &&
                        state.compressedRecord != null) ...<Widget>[
                      const SizedBox(height: 18),
                      AnimatedCompressionComparisonBar(
                        beforeBytes: state.lastResult!.beforeBytes,
                        afterBytes: state.lastResult!.afterBytes,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.icon(
                            key: const ValueKey<String>(
                              'compressor_share_result_button',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: palette.ctaPrimary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              final share = ref.read(externalFileShareProvider);
                              await share(
                                <String>[state.compressedRecord!.filePath],
                                subject: state.compressedRecord!.title,
                              );
                            },
                            icon: const Icon(
                              Icons.ios_share_outlined,
                              size: 17,
                            ),
                            label: Text(l10n.celebrationSharePdfCta),
                          ),
                          OutlinedButton.icon(
                            key: const ValueKey<String>(
                              'compressor_open_viewer_button',
                            ),
                            onPressed: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => PdfViewerScreen(
                                    documentId: state.compressedRecord!.id,
                                    initialDocument: state.compressedRecord,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 17,
                            ),
                            label: Text(l10n.celebrationOpenViewerCta),
                          ),
                          OutlinedButton.icon(
                            key: const ValueKey<String>(
                              'compressor_open_celebration_button',
                            ),
                            onPressed: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => ExportCelebrationScreen(
                                    exportedDocument: state.compressedRecord!,
                                    operationBadgeLabel:
                                        l10n.compressorScreenTitle,
                                    beforeSizeBytes:
                                        state.lastResult!.beforeBytes,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 17,
                            ),
                            label: Text(l10n.openCelebrationCardButton),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // Sticky Bottom Compress CTA
            if (source != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                  boxShadow: palette.stickyDockShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (state.isCompressing) ...<Widget>[
                      LinearProgressIndicator(
                        value: state.progress.clamp(0.08, 1.0),
                        backgroundColor: palette.subtleSurface,
                        color: palette.crimson,
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton.icon(
                      key: const ValueKey<String>('compressor_run_cta_button'),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.ctaPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: state.isCompressing
                          ? null
                          : () async {
                              await ctrl.compress();
                            },
                      icon: const Icon(Icons.compress, size: 19),
                      label: Text(
                        state.isCompressing
                            ? l10n.compressingProgressLabel
                            : l10n.compressorCtaButton,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompressionTierCard extends StatelessWidget {
  const _CompressionTierCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.showProBadge,
    required this.onTap,
    this.proBadgeText = 'PRO',
  });

  final String title;
  final String subtitle;
  final bool selected;
  final bool showProBadge;
  final String proBadgeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? palette.crimsonSoft : palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.crimson : palette.border,
            width: selected ? 1.8 : 1.0,
          ),
          boxShadow: palette.cardShadow,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected ? palette.crimson : palette.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          title,
                          style: textTheme.titleSmall,
                        ),
                      ),
                      if (showProBadge) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: palette.crimson,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            proBadgeText,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
