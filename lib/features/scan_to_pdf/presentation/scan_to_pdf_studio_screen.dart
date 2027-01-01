import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../monetization/presentation/pro_paywall_screen.dart';
import '../../shared/export_celebration/export_celebration_screen.dart';
import '../application/scan_to_pdf_controller.dart';
import '../domain/document_filter_matrices.dart';
import '../services/scan_image_acquisition_service.dart';
import 'widgets/four_corner_crop_editor.dart';

/// Photo / HEIC & Smart Camera Scan-to-PDF Studio (Phase 4).
class ScanToPdfStudioScreen extends ConsumerStatefulWidget {
  const ScanToPdfStudioScreen({
    super.key,
    this.initialMode = ScanLaunchMode.photoGallery,
    this.autoTriggerScannerOnOpen = false,
    this.initialImagePaths = const <String>[],
    this.onUpgradeRequested,
  });

  final ScanLaunchMode initialMode;
  final bool autoTriggerScannerOnOpen;
  final List<String> initialImagePaths;
  final VoidCallback? onUpgradeRequested;

  @override
  ConsumerState<ScanToPdfStudioScreen> createState() =>
      _ScanToPdfStudioScreenState();
}

class _ScanToPdfStudioScreenState
    extends ConsumerState<ScanToPdfStudioScreen> {
  ScanToPdfController? _controller;
  VoidCallback? _removeStateListener;
  bool _initialized = false;
  bool _handlingManualCrop = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final activeLocale = Localizations.localeOf(context);
    final paperOverride = ref.read(userPaperSizeOverrideProvider);

    final ctrl = ScanToPdfController(
      nativePdf: ref.read(nativePdfPlatformProvider),
      acquisitionService: ref.read(scanImageAcquisitionServiceProvider),
      libraryRepository: ref.read(documentLibraryRepositoryProvider),
      quotaPolicyReader: () => ref.read(studioQuotaPolicyProvider),
      initialLocale: activeLocale,
      userPaperSizeOverride: paperOverride,
      launchMode: widget.initialMode,
    );
    _controller = ctrl;
    _removeStateListener = ctrl.addListener(
      _onControllerStateChanged,
      fireImmediately: false,
    );

    if (widget.initialImagePaths.isNotEmpty) {
      ctrl.addDirectImagePaths(widget.initialImagePaths);
    } else if (widget.initialMode == ScanLaunchMode.cameraScan &&
        widget.autoTriggerScannerOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller?.addPagesFromCameraScanner();
        }
      });
    }
  }

  @override
  void dispose() {
    _removeStateListener?.call();
    _removeStateListener = null;
    _controller?.dispose();
    super.dispose();
  }

  void _onControllerStateChanged(ScanToPdfState nextState) {
    if (!mounted) return;
    setState(() {});

    final pendingId = nextState.pendingManualCropPageId;
    if (pendingId != null && !_handlingManualCrop) {
      _handlingManualCrop = true;
      _controller?.consumeManualCropPrompt();
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          if (!mounted) return;
          final target = _controller?.currentState.pages
              .where((p) => p.id == pendingId)
              .firstOrNull;
          if (target != null) {
            await _openCropEditorForPage(target);
          }
        } finally {
          _handlingManualCrop = false;
        }
      });
    }
  }

  Future<void> _openCropEditorForPage(ScanStudioPageItem item) async {
    final result = await Navigator.of(context).push<CropEditorResult>(
      MaterialPageRoute<CropEditorResult>(
        builder: (_) => FourCornerCropEditorScreen(
          sourcePath: item.sourcePath,
          initialQuad: item.cropQuad,
          initialRotationQuarterTurns: item.normalizedQuarterTurns,
          initialFilter: item.filter,
        ),
      ),
    );

    if (result != null && mounted) {
      _controller?.updatePageCropAndFilter(
        item.id,
        quad: result.cropQuad,
        rotationQuarterTurns: result.rotationQuarterTurns,
        filter: result.filter,
        applyFilterToAll: result.applyFilterToAll,
      );
    }
  }

  Future<void> _showEditFilenameDialog(
    ScanToPdfState state,
    AppLocalizations l10n,
  ) async {
    final textCtrl = TextEditingController(text: state.outputFileName);
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.outputFileNameLabel),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(textCtrl.text),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    if (updated != null && updated.trim().isNotEmpty) {
      _controller?.setOutputFileName(updated);
    }
  }

  Future<void> _handleExportPdf(
    ScanToPdfState state,
    AppLocalizations l10n,
  ) async {
    final exported = await _controller?.exportToPdf();
    if (!mounted || exported == null) return;

    final badgeLabel = widget.initialMode == ScanLaunchMode.cameraScan
        ? l10n.toolCameraScanTitle
        : l10n.toolPhotoToPdfTitle;
    final paperLabel = _paperSizeLabel(l10n, state.paperSize);

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ExportCelebrationScreen(
          exportedDocument: exported,
          operationBadgeLabel: badgeLabel,
          paperSizeLabel: paperLabel,
        ),
      ),
    );
  }

  String _paperSizeLabel(AppLocalizations l10n, PdfPaperSize paper) {
    return switch (paper) {
      PdfPaperSize.a4 => l10n.paperA4,
      PdfPaperSize.usLetter => l10n.paperUsLetter,
      PdfPaperSize.fitImage => l10n.paperFitImage,
    };
  }

  String _marginLabel(AppLocalizations l10n, PageMarginPreset margin) {
    return switch (margin) {
      PageMarginPreset.none => l10n.marginNone,
      PageMarginPreset.compact => l10n.marginCompact,
      PageMarginPreset.standard => l10n.marginStandard,
    };
  }

  String _filterLabel(AppLocalizations l10n, ScanFilterMode filter) {
    return switch (filter) {
      ScanFilterMode.original => l10n.filterOriginal,
      ScanFilterMode.crispBw => l10n.filterCrispBw,
      ScanFilterMode.magicContrast => l10n.filterMagicContrast,
      ScanFilterMode.grayscale => l10n.filterGrayscale,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final ctrl = _controller;
    if (ctrl == null) {
      return const SizedBox.shrink();
    }
    final state = ctrl.currentState;
    final title = widget.initialMode == ScanLaunchMode.cameraScan
        ? l10n.toolCameraScanTitle
        : l10n.toolPhotoToPdfTitle;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          if (state.hasPages)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 132),
              child: TextButton(
                key: const ValueKey<String>('scan_clear_all_button'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: state.isExporting ? null : ctrl.clearAll,
                child: Text(
                  l10n.clearAllPagesButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Free 5-Page Zero-Watermark Quota Banner (when hit)
            if (state.hitFreePageCap)
              Container(
                key: const ValueKey<String>('free_page_limit_banner'),
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: palette.crimson,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.freePageLimitBanner(
                              StudioQuotaPolicy.freeMaxPagesPerScanDoc,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        key: const ValueKey<String>(
                          'scan_free_cap_upgrade_button',
                        ),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          if (widget.onUpgradeRequested != null) {
                            widget.onUpgradeRequested!();
                          } else {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                fullscreenDialog: true,
                                builder: (_) => const ProPaywallScreen(),
                              ),
                            );
                          }
                        },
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

            if (state.errorMessage != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.crimsonSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  state.errorMessage!,
                  style: textTheme.bodySmall?.copyWith(color: palette.crimson),
                ),
              ),

            // Main Body: 3-Option Intake Empty State OR Reorderable 2-Col Page Grid
            Expanded(
              child: state.hasPages
                  ? _buildPopulatedStudioList(context, state, ctrl, l10n)
                  : _buildEmptyIntakeList(context, ctrl, l10n),
            ),

            // Sticky Precision Export Dock (when >= 1 page queued)
            if (state.hasPages)
              _buildStickyExportDock(context, state, ctrl, l10n, palette),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyIntakeList(
    BuildContext context,
    ScanToPdfController ctrl,
    AppLocalizations l10n,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: <Widget>[
        _IntakeActionCard(
          key: const ValueKey<String>('intake_camera_scan'),
          kind: BentoToolKind.cameraScan,
          title: l10n.scanIntakeCameraTitle,
          subtitle: l10n.scanIntakeCameraSubtitle,
          onTap: ctrl.addPagesFromCameraScanner,
        ),
        const SizedBox(height: 12),
        _IntakeActionCard(
          key: const ValueKey<String>('intake_photo_gallery'),
          kind: BentoToolKind.photoToPdf,
          title: l10n.scanIntakeGalleryTitle,
          subtitle: l10n.scanIntakeGallerySubtitle,
          onTap: ctrl.addPagesFromGallery,
        ),
        const SizedBox(height: 12),
        _IntakeActionCard(
          key: const ValueKey<String>('intake_browse_files'),
          kind: BentoToolKind.browseFiles,
          title: l10n.scanIntakeFilesTitle,
          subtitle: l10n.scanIntakeFilesSubtitle,
          onTap: ctrl.addPagesFromFiles,
        ),
      ],
    );
  }

  Widget _buildPopulatedStudioList(
    BuildContext context,
    ScanToPdfState state,
    ScanToPdfController ctrl,
    AppLocalizations l10n,
  ) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final pages = state.pages;

    final gridRows = <Widget>[];
    for (var i = 0; i < pages.length; i += 2) {
      if (i > 0) {
        gridRows.add(const SizedBox(height: 12));
      }
      final leftIndex = i;
      final rightIndex = (i + 1 < pages.length) ? i + 1 : null;

      gridRows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _buildDraggablePageTile(
                  context: context,
                  item: pages[leftIndex],
                  index: leftIndex,
                  totalCount: pages.length,
                  ctrl: ctrl,
                  l10n: l10n,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: rightIndex != null
                    ? _buildDraggablePageTile(
                        context: context,
                        item: pages[rightIndex],
                        index: rightIndex,
                        totalCount: pages.length,
                        ctrl: ctrl,
                        l10n: l10n,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      children: <Widget>[
        // Intake Add-More Strip
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            ActionChip(
              key: const ValueKey<String>('add_more_gallery_chip'),
              avatar: const Icon(Icons.photo_library_outlined, size: 16),
              label: Text(l10n.addMorePagesButton),
              onPressed: state.isExporting ? null : ctrl.addPagesFromGallery,
            ),
            ActionChip(
              key: const ValueKey<String>('add_more_camera_chip'),
              avatar: const Icon(Icons.document_scanner_outlined, size: 16),
              label: Text(l10n.toolCameraScanTitle),
              onPressed:
                  state.isExporting ? null : ctrl.addPagesFromCameraScanner,
            ),
            ActionChip(
              key: const ValueKey<String>('add_more_files_chip'),
              avatar: const Icon(Icons.folder_open_outlined, size: 16),
              label: Text(l10n.scanIntakeFilesTitle),
              onPressed: state.isExporting ? null : ctrl.addPagesFromFiles,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2-Column Drag-and-Drop Reorderable Page Grid
        Column(children: gridRows),
        const SizedBox(height: 16),

        // Precision Output Configuration Card (Filename, Batch Filter, Paper, Margins)
        Container(
          padding: const EdgeInsets.all(15),
          decoration: palette.cardDecoration(radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Editable Filename Row
              InkWell(
                key: const ValueKey<String>('scan_filename_button'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => _showEditFilenameDialog(state, l10n),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.description_outlined,
                        size: 18,
                        color: palette.crimson,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${state.outputFileName}.pdf',
                          style: textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: palette.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: 10),

              // Global Filter Quick-Apply Strip
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final mode in ScanFilterMode.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: ValueKey<String>(
                            'batch_filter_${mode.wireKey}',
                          ),
                          label: Text(_filterLabel(l10n, mode)),
                          selected: state.defaultNewPageFilter == mode &&
                              state.pages.every((p) => p.filter == mode),
                          onSelected: state.isExporting
                              ? null
                              : (_) => ctrl.applyFilterToAllPages(mode),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Paper Size Selector (A4 / US Letter / Fit Image)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final size in PdfPaperSize.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: ValueKey<String>(
                            'paper_choice_${size.wireKey}',
                          ),
                          label: Text(_paperSizeLabel(l10n, size)),
                          selected: state.paperSize == size,
                          onSelected: state.isExporting
                              ? null
                              : (_) => ctrl.setPaperSize(size),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Margin Preset Selector (None / Compact / Standard)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    for (final margin in PageMarginPreset.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: ValueKey<String>(
                            'margin_choice_${margin.wireKey}',
                          ),
                          label: Text(_marginLabel(l10n, margin)),
                          selected: state.marginPreset == margin,
                          onSelected: state.isExporting
                              ? null
                              : (_) => ctrl.setMarginPreset(margin),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDraggablePageTile({
    required BuildContext context,
    required ScanStudioPageItem item,
    required int index,
    required int totalCount,
    required ScanToPdfController ctrl,
    required AppLocalizations l10n,
  }) {
    final card = _ScanPageBentoCard(
      key: ValueKey<String>('scan_page_card_${item.id}'),
      item: item,
      index: index,
      totalCount: totalCount,
      l10n: l10n,
      onOpenCropEditor: () => _openCropEditorForPage(item),
      onRotate: () => ctrl.rotatePage(item.id),
      onDelete: () => ctrl.removePage(item.id),
      onMoveEarlier:
          index > 0 ? () => ctrl.reorderPages(index, index - 1) : null,
      onMoveLater: index < totalCount - 1
          ? () => ctrl.reorderPages(index, index + 1)
          : null,
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) {
        ctrl.reorderPages(details.data, index);
      },
      builder: (context, candidateData, _) {
        final isDropTarget = candidateData.isNotEmpty;
        return LongPressDraggable<int>(
          data: index,
          feedback: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: 150,
              child: Opacity(opacity: 0.88, child: card),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: card),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: isDropTarget
                  ? Border.all(
                      color: context.studioPalette.crimson,
                      width: 2,
                    )
                  : null,
            ),
            child: card,
          ),
        );
      },
    );
  }

  Widget _buildStickyExportDock(
    BuildContext context,
    ScanToPdfState state,
    ScanToPdfController ctrl,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
        boxShadow: palette.stickyDockShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (state.isExporting) ...<Widget>[
            LinearProgressIndicator(
              value: state.exportProgress.clamp(0.05, 1.0),
              backgroundColor: palette.subtleSurface,
              color: palette.crimson,
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            key: const ValueKey<String>('scan_export_pdf_button'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed:
                state.isExporting ? null : () => _handleExportPdf(state, l10n),
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            label: Text(
              state.isExporting
                  ? l10n.exportingPdfProgress
                  : l10n.createPdfCtaPages(state.pageCount),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ).tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntakeActionCard extends StatelessWidget {
  const _IntakeActionCard({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final BentoToolKind kind;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: palette.cardDecoration(radius: 20),
          child: Row(
            children: <Widget>[
              BentoToolIcon(kind: kind, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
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

class _ScanPageBentoCard extends StatelessWidget {
  const _ScanPageBentoCard({
    super.key,
    required this.item,
    required this.index,
    required this.totalCount,
    required this.l10n,
    required this.onOpenCropEditor,
    required this.onRotate,
    required this.onDelete,
    this.onMoveEarlier,
    this.onMoveLater,
  });

  final ScanStudioPageItem item;
  final int index;
  final int totalCount;
  final AppLocalizations l10n;
  final VoidCallback onOpenCropEditor;
  final VoidCallback onRotate;
  final VoidCallback onDelete;
  final VoidCallback? onMoveEarlier;
  final VoidCallback? onMoveLater;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final paddedNumber = (index + 1).toString().padLeft(2, '0');
    final isCropped = !item.cropQuad.isFullFrame;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: palette.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Top Header: Tabular Page Number + Reorder & Delete Icons
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.crimsonSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  paddedNumber,
                  key: ValueKey<String>('page_badge_${item.id}'),
                  style: (textTheme.labelSmall ?? const TextStyle())
                      .tabular
                      .copyWith(
                        color: palette.crimson,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Spacer(),
              if (onMoveEarlier != null)
                InkWell(
                  key: ValueKey<String>('page_move_earlier_$index'),
                  onTap: onMoveEarlier,
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      size: 13,
                      color: palette.textMuted,
                    ),
                  ),
                ),
              if (onMoveLater != null)
                InkWell(
                  key: ValueKey<String>('page_move_later_$index'),
                  onTap: onMoveLater,
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 13,
                      color: palette.textMuted,
                    ),
                  ),
                ),
              InkWell(
                key: ValueKey<String>('page_delete_$index'),
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: palette.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Live Filtered & Rotated Thumbnail Preview
          GestureDetector(
            onTap: onOpenCropEditor,
            child: SizedBox(
              height: 118,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      color: palette.subtleSurface,
                      child: ColorFiltered(
                        colorFilter: DocumentFilterMatrices.forMode(item.filter),
                        child: RotatedBox(
                          quarterTurns: item.normalizedQuarterTurns,
                          child: Image.file(
                            File(item.sourcePath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Center(
                              child: Icon(
                                Icons.image_outlined,
                                color: palette.textMuted,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isCropped)
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.70),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          l10n.cropBadgeAdjusted,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Micro-Action Footer: Crop & Rotate 90°
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  key: ValueKey<String>('page_crop_$index'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: onOpenCropEditor,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: palette.subtleSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: palette.border),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.crop,
                          size: 14,
                          color: palette.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.pageCropFilterAction,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                key: ValueKey<String>('page_rotate_$index'),
                borderRadius: BorderRadius.circular(8),
                onTap: onRotate,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: palette.subtleSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: palette.border),
                  ),
                  child: Icon(
                    Icons.rotate_right,
                    size: 16,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
