import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/localization/locale_paper_defaults.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../scan_to_pdf/application/scan_to_pdf_controller.dart';
import '../../shared/widgets/legal_attribution_footer.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../../studio/navigation/tool_route_dispatcher.dart';
import '../../viewer/presentation/pdf_viewer_screen.dart';

/// Tab 0 — Asymmetric Swiss/Japanese Bento Home Hub.
class BentoHomeHubScreen extends ConsumerWidget {
  const BentoHomeHubScreen({
    super.key,
    required this.onNavigateToLibraryTab,
  });

  final VoidCallback onNavigateToLibraryTab;

  String _paperLabel(AppLocalizations l10n, PdfPaperSize paper) {
    return switch (paper) {
      PdfPaperSize.a4 => l10n.paperA4,
      PdfPaperSize.usLetter => l10n.paperUsLetter,
      PdfPaperSize.fitImage => l10n.paperFitImage,
    };
  }

  Future<void> _importAndOpenPdf(BuildContext context, WidgetRef ref) async {
    final picker = ref.read(externalPdfPickerProvider);
    final picked = await picker();
    if (picked == null || !context.mounted) return;

    final repo = ref.read(documentLibraryRepositoryProvider);
    final imported = await repo.importExternalPdfFile(
      sourcePath: picked.path,
      preferredTitle: picked.displayName,
      sourceTool: DocumentSourceTool.imported,
    );
    if (!context.mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(
          documentId: imported.id,
          initialDocument: imported,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final activeLocale = Localizations.localeOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paperOverride = ref.watch(userPaperSizeOverrideProvider);
    final effectivePaper =
        paperOverride ?? defaultPaperSizeForLocale(activeLocale);
    final paperLabel = _paperLabel(l10n, effectivePaper);
    final recentAsync = ref.watch(recentDocumentsProvider);

    return ListView(
      scrollCacheExtent: const ScrollCacheExtent.pixels(900),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: <Widget>[
        // Sculpted Swiss/Japanese Studio Hero Header Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: palette.cardDecoration(
            radius: 20,
            isHero: true,
            heroAccent: palette.crimson,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: palette.paperThumbShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        key: const ValueKey<String>('home_brand_app_logo'),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.appTitle, style: textTheme.headlineSmall),
                        const SizedBox(height: 2),
                        Text(l10n.studioSubtitle, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    key: const ValueKey<String>('home_quick_theme_toggle'),
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: palette.subtleSurface,
                      side: BorderSide(color: palette.border),
                    ),
                    tooltip:
                        isDark ? l10n.themeLightLabel : l10n.themeDarkLabel,
                    onPressed: () {
                      ref.read(appThemeModeProvider.notifier).setThemeMode(
                            isDark ? ThemeMode.light : ThemeMode.dark,
                          );
                    },
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 18,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const ValueKey<String>('home_import_pdf_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.crimsonSoft,
                      foregroundColor: palette.crimson,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color: palette.crimson.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    onPressed: () => _importAndOpenPdf(context, ref),
                    icon: Icon(
                      Icons.file_open_outlined,
                      size: 15,
                      color: palette.crimson,
                    ),
                    label: Text(
                      l10n.importPdfButton,
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.crimson,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _HubBadgePill(
                    dotColor: palette.success,
                    backgroundColor: palette.successSoft,
                    borderColor: palette.success.withValues(alpha: 0.30),
                    label: l10n.offlinePrivacyBadge,
                  ),
                  _HubBadgePill(
                    dotColor: palette.indigoAccent,
                    backgroundColor: palette.subtleSurface,
                    borderColor: palette.border,
                    label: l10n.defaultPaperBadge(paperLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Section Header: Core Tools
        Row(
          children: <Widget>[
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: palette.crimson,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.sectionCoreTools, style: textTheme.titleMedium),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Adaptive Swiss/Japanese Bento Grid:
        // - Standard phones & text scale -> 2-column Asymmetric Bento Grid
        // - Compact phones with Large Accessibility Text (e.g. 320px @ 1.45x) ->
        //   automatic 1-column reflow so long German/Polish/Dutch compound words
        //   never chop mid-word or overflow.
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final singleCol = (constraints.maxWidth / textScale) < 285.0;

            final camCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_cameraScan'),
              kind: BentoToolKind.cameraScan,
              title: l10n.toolCameraScanTitle,
              subtitle: l10n.toolCameraScanSubtitle,
              heroAccent: palette.indigoAccent,
              isHero: true,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.cameraScan,
              ),
            );
            final photoCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_photoToPdf'),
              kind: BentoToolKind.photoToPdf,
              title: l10n.toolPhotoToPdfTitle,
              subtitle: l10n.toolPhotoToPdfSubtitle,
              badge: paperLabel,
              heroAccent: palette.crimson,
              isHero: true,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.photoToPdf,
              ),
            );
            final compressCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_compressPdf'),
              kind: BentoToolKind.compressPdf,
              title: l10n.toolCompressPdfTitle,
              subtitle: l10n.toolCompressPdfSubtitle,
              badge: '< 2 MB',
              badgeAccent: palette.success,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.compressPdf,
              ),
            );
            final mergeCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_mergeSplit'),
              kind: BentoToolKind.mergeSplit,
              title: l10n.toolMergeSplitTitle,
              subtitle: l10n.toolMergeSplitSubtitle,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.mergeSplit,
              ),
            );
            final hankoCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_hankoAndSign'),
              kind: BentoToolKind.hankoAndSign,
              title: l10n.toolHankoSignTitle,
              subtitle: l10n.toolHankoSignSubtitle,
              vermilionHighlight: true,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.hankoAndSign,
              ),
            );
            final pdfToImgCard = _BentoHubCard(
              key: const ValueKey<String>('bento_card_pdfToImage'),
              kind: BentoToolKind.pdfToImage,
              title: l10n.toolPdfToImageTitle,
              subtitle: l10n.toolPdfToImageSubtitle,
              badge: '300 DPI',
              badgeAccent: palette.indigoAccent,
              expandedMaxLines: singleCol,
              onTap: () => ToolRouteDispatcher.openTool(
                context,
                BentoToolKind.pdfToImage,
              ),
            );

            if (singleCol) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  camCard,
                  const SizedBox(height: 10),
                  photoCard,
                  const SizedBox(height: 10),
                  compressCard,
                  const SizedBox(height: 10),
                  mergeCard,
                  const SizedBox(height: 10),
                  hankoCard,
                  const SizedBox(height: 10),
                  pdfToImgCard,
                ],
              );
            }

            return Column(
              children: <Widget>[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: camCard),
                      const SizedBox(width: 12),
                      Expanded(child: photoCard),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: compressCard),
                      const SizedBox(width: 12),
                      Expanded(child: mergeCard),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: hankoCard),
                      const SizedBox(width: 12),
                      Expanded(child: pdfToImgCard),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),

        // Row 4: Full-Width Slim Bento Banner — AES Password Lock
        _SlimBentoBannerCard(
          key: const ValueKey<String>('bento_card_passwordLock'),
          kind: BentoToolKind.passwordLock,
          title: l10n.toolPasswordLockTitle,
          subtitle: l10n.toolPasswordLockSubtitle,
          badge: 'AES',
          onTap: () => ToolRouteDispatcher.openTool(
            context,
            BentoToolKind.passwordLock,
          ),
        ),
        const SizedBox(height: 16),

        // Recent Documents Section (Strictly non-vaulted: is_vaulted = 0)
        Row(
          children: <Widget>[
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: palette.indigoAccent,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.recentDocumentsTitle,
                style: textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              onPressed: onNavigateToLibraryTab,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
              label: Text(l10n.viewAllLibraryButton),
            ),
          ],
        ),
        const SizedBox(height: 6),
        recentAsync.when(
          data: (docs) {
            if (docs.isEmpty) {
              return _EmptyRecentCard(
                title: l10n.emptyRecentTitle,
                subtitle: l10n.emptyRecentSubtitle,
                ctaLabel: l10n.importPdfButton,
                onImport: () => _importAndOpenPdf(context, ref),
              );
            }
            return Column(
              children: <Widget>[
                for (var i = 0; i < docs.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(height: 10),
                  _RecentDocumentTile(
                    document: docs[i],
                    l10n: l10n,
                    onTap: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => PdfViewerScreen(
                            documentId: docs[i].id,
                            initialDocument: docs[i],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),

        // Japanese Electronic Seal (電子印鑑) Visual Notice Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.hankoVermilionSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.hankoVermilion.withValues(alpha: 0.28),
            ),
            boxShadow: palette.cardShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.hankoVermilion,
                    width: 1.7,
                  ),
                ),
                child: const Text(
                  '印',
                  style: TextStyle(
                    fontFamily: AppTypography.kanjiSealFontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.hankoVermilion,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.hankoLegalNotice,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Legal Attribution Footer (strictly platform-isolated via AppLegalConfig)
        const LegalAttributionFooter(),
      ],
    );
  }
}

class _HubBadgePill extends StatelessWidget {
  const _HubBadgePill({
    required this.dotColor,
    required this.backgroundColor,
    required this.borderColor,
    required this.label,
  });

  final Color dotColor;
  final Color backgroundColor;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final style =
        (Theme.of(context).textTheme.labelSmall ?? const TextStyle(fontSize: 11))
            .tabular
            .copyWith(color: palette.textPrimary, fontWeight: FontWeight.w600);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Flexible(child: Text(label, style: style)),
        ],
      ),
    );
  }
}

class _BentoHubCard extends StatelessWidget {
  const _BentoHubCard({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.badgeAccent,
    this.heroAccent,
    this.isHero = false,
    this.vermilionHighlight = false,
    this.expandedMaxLines = false,
  });

  final BentoToolKind kind;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;
  final Color? badgeAccent;
  final Color? heroAccent;
  final bool isHero;
  final bool vermilionHighlight;
  final bool expandedMaxLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final effectiveBorder = vermilionHighlight
        ? AppColors.hankoVermilion.withValues(alpha: 0.36)
        : (isHero && heroAccent != null)
            ? heroAccent!.withValues(alpha: palette.isDark ? 0.36 : 0.22)
            : palette.border;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: EdgeInsets.all(isHero ? 14 : 13),
          decoration: palette.cardDecoration(
            radius: 20,
            borderColor: effectiveBorder,
            isHero: isHero || vermilionHighlight,
            heroAccent: vermilionHighlight
                ? AppColors.hankoVermilion
                : heroAccent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  BentoToolIcon(
                    kind: kind,
                    size: isHero ? 44 : 40,
                    semanticLabel: title,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: badge != null
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3.5,
                              ),
                              decoration: BoxDecoration(
                                color: badgeAccent != null
                                    ? badgeAccent!.withValues(
                                        alpha: palette.isDark ? 0.18 : 0.11,
                                      )
                                    : palette.subtleSurface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: badgeAccent != null
                                      ? badgeAccent!.withValues(alpha: 0.30)
                                      : palette.border,
                                ),
                              ),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  badge!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: (textTheme.labelSmall ??
                                          const TextStyle())
                                      .tabular
                                      .copyWith(
                                        color:
                                            badgeAccent ?? palette.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            )
                          : Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.subtleSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 10,
                                color: palette.textMuted,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: isHero ? 10 : 9),
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: expandedMaxLines ? 3 : 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall,
                maxLines: expandedMaxLines ? 3 : 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlimBentoBannerCard extends StatelessWidget {
  const _SlimBentoBannerCard({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  final BentoToolKind kind;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: palette.cardDecoration(radius: 20),
          child: Row(
            children: <Widget>[
              BentoToolIcon(kind: kind, size: 44, semanticLabel: title),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.crimsonSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: palette.crimson.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  badge,
                  style: (textTheme.labelSmall ?? const TextStyle())
                      .tabular
                      .copyWith(
                        color: palette.crimson,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: palette.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecentCard extends StatelessWidget {
  const _EmptyRecentCard({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onImport,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: palette.cardDecoration(radius: 18),
      child: Column(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.crimsonSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: palette.crimson.withValues(alpha: 0.24),
              ),
            ),
            child: Icon(
              Icons.picture_as_pdf_outlined,
              size: 25,
              color: palette.crimson,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.subtleSurface,
              foregroundColor: palette.textPrimary,
            ),
            onPressed: onImport,
            icon: Icon(Icons.add, size: 17, color: palette.crimson),
            label: Text(ctaLabel),
          ),
        ],
      ),
    );
  }
}

class _RecentDocumentTile extends StatelessWidget {
  const _RecentDocumentTile({
    required this.document,
    required this.l10n,
    required this.onTap,
  });

  final PdfDocumentRecord document;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final sizeText = FileFormatUtils.formatBytes(document.fileSizeBytes);
    final dateText = FileFormatUtils.formatShortDate(document.lastOpenedAt);
    final pagesText = document.isEncrypted && document.pageCount == 0
        ? l10n.encryptedBadgeLabel
        : l10n.pageCountLabel(document.pageCount);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('recent_doc_${document.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: palette.cardDecoration(radius: 16),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: palette.paperThumbShadow,
                ),
                child: PdfPageThumbnailTile(
                  filePath: document.filePath,
                  fileSizeBytes: document.fileSizeBytes,
                  pageIndex: 0,
                  widthPx: 180,
                  isEncrypted: document.isEncrypted,
                  borderRadius: 8,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      document.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$sizeText • $pagesText • $dateText',
                      style: (textTheme.bodySmall ?? const TextStyle()).tabular,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.subtleSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: palette.textMuted,
                  size: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
