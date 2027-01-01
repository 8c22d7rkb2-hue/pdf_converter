import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../shared/export_celebration/export_celebration_screen.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../application/sign_hanko_controller.dart';
import '../data/saved_stamps_repository.dart';
import '../domain/pdf_page_coordinate_mapper.dart';
import '../domain/signature_stroke_model.dart';
import 'widgets/hanko_generator_sheet.dart';
import 'widgets/vector_signature_pad.dart';

/// Interactive Vector Signature & 3-Style Japanese Hanko (`電子印鑑`) PDF Burn-In Studio.
class SignAndHankoStudioScreen extends ConsumerStatefulWidget {
  const SignAndHankoStudioScreen({
    super.key,
    this.initialDocument,
    this.initialHankoDateOverride,
  });

  final PdfDocumentRecord? initialDocument;
  final DateTime? initialHankoDateOverride;

  @override
  ConsumerState<SignAndHankoStudioScreen> createState() =>
      _SignAndHankoStudioScreenState();
}

class _SignAndHankoStudioScreenState
    extends ConsumerState<SignAndHankoStudioScreen> {
  SignHankoController? _controller;
  VoidCallback? _removeListener;
  bool _initialized = false;

  double _gestureInitialScale = 1.0;
  double _gestureInitialRotation = 0.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ctrl = SignHankoController(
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

  Future<void> _openSavedStampsDrawer(SignHankoController ctrl) async {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final repo = ref.read(savedStampsRepositoryProvider);

    final chosen = await showModalBottomSheet<SavedStampAsset>(
      context: context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.savedStampsButton,
                    style: Theme.of(sheetCtx).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: FutureBuilder<List<SavedStampAsset>>(
                      future: repo.listStamps(),
                      builder: (context, snapshot) {
                        final items =
                            snapshot.data ?? const <SavedStampAsset>[];
                        if (items.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Text(
                              l10n.noSavedStampsEmpty,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: palette.textMuted),
                            ),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, idx) {
                            final item = items[idx];
                            return ListTile(
                              key: ValueKey<String>(
                                'saved_stamp_tile_${item.id}',
                              ),
                              tileColor: palette.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: palette.border),
                              ),
                              leading: SizedBox(
                                width: 44,
                                height: 44,
                                child: Image.file(
                                  File(item.pngPath),
                                  fit: BoxFit.contain,
                                ),
                              ),
                              title: Text(item.label),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, size: 19),
                                onPressed: () async {
                                  await repo.deleteStamp(item.id);
                                  setSheetState(() {});
                                },
                              ),
                              onTap: () => Navigator.of(sheetCtx).pop(item),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (chosen == null || !mounted) return;
    final bytes = File(chosen.pngPath).readAsBytesSync();
    final placed = ctrl.addOverlay(
      kind: chosen.kind,
      label: chosen.label,
      pngBytes: bytes,
      aspectRatio: chosen.aspectRatio,
    );
    if (!placed && mounted) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.hankoProRequired,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final ctrl = _controller;
    if (ctrl == null) return const SizedBox.shrink();
    final state = ctrl.currentState;
    final source = state.sourceDocument;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(
          l10n.signHankoScreenTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          if (source != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 132),
              child: TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () async {
                  final picked = await PdfSourceSelectorSheet.pickSingle(
                    context: context,
                    ref: ref,
                  );
                  if (picked != null) {
                    await ctrl.setSourceDocument(picked);
                  }
                },
                child: Text(
                  l10n.changePdfButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: source == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  PdfSourceSelectorCard(
                    onDocumentSelected: ctrl.setSourceDocument,
                  ),
                ],
              )
            : Column(
                children: <Widget>[
                  // Top Stamp Creation Bar (+ Draw Signature | + Hanko Seal | Saved Stamps)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        FilledButton.tonalIcon(
                          key: const ValueKey<String>(
                            'sign_studio_add_signature_button',
                          ),
                          onPressed: () async {
                            final created =
                                await VectorSignaturePadSheet.show(context);
                            if (created != null) {
                              ctrl.addOverlay(
                                kind: created.kind,
                                label: created.label,
                                pngBytes: created.pngBytes,
                                aspectRatio: created.aspectRatio,
                              );
                            }
                          },
                          icon: const Icon(Icons.draw_outlined, size: 17),
                          label: Text(l10n.addSignatureButton),
                        ),
                        FilledButton.tonalIcon(
                          key: const ValueKey<String>(
                            'sign_studio_add_hanko_button',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: palette.hankoVermilionSoft,
                            foregroundColor: palette.hankoVermilion,
                          ),
                          onPressed: () async {
                            final created = await HankoGeneratorSheet.show(
                              context,
                              initialDate: widget.initialHankoDateOverride,
                            );
                            if (created != null) {
                              ctrl.addOverlay(
                                kind: created.kind,
                                label: created.label,
                                pngBytes: created.pngBytes,
                                aspectRatio: created.aspectRatio,
                              );
                            }
                          },
                          icon: const Icon(Icons.verified_outlined, size: 17),
                          label: Text(l10n.addHankoButton),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey<String>(
                            'sign_studio_saved_stamps_button',
                          ),
                          onPressed: () => _openSavedStampsDrawer(ctrl),
                          icon: const Icon(Icons.bookmarks_outlined, size: 17),
                          label: Text(l10n.savedStampsButton),
                        ),
                      ],
                    ),
                  ),

                  if (state.quotaBlock != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Container(
                        key: const ValueKey<String>('sign_hanko_quota_banner'),
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                        decoration: BoxDecoration(
                          color: palette.crimsonSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              localizedQuotaBlockMessage(
                                l10n,
                                state.quotaBlock!,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall,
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

                  // Interactive Contained PDF Page Stage + Drag/Pinch Overlays
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final containerSize = Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          );
                          final containedRect =
                              PdfPageCoordinateMapper.computeContainedPageRect(
                            containerSize: containerSize,
                            pagePointSize: Size(
                              state.pageWidthPt,
                              state.pageHeightPt,
                            ),
                          );

                          return GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => ctrl.selectOverlay(null),
                            child: Stack(
                              key: const ValueKey<String>(
                                'sign_pdf_page_stage',
                              ),
                              children: <Widget>[
                                Positioned.fromRect(
                                  rect: containedRect,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: palette.border),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.12,
                                          ),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: PdfPageThumbnailTile(
                                      filePath: source.filePath,
                                      fileSizeBytes: source.fileSizeBytes,
                                      pageIndex: state.activePageIndex,
                                      widthPx: 1080,
                                    ),
                                  ),
                                ),
                                for (final overlay in state.activePageOverlays)
                                  _buildOverlayWidget(
                                    overlay: overlay,
                                    isSelected:
                                        overlay.id == state.selectedOverlayId,
                                    containedRect: containedRect,
                                    ctrl: ctrl,
                                    palette: palette,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Fine-Tune Manipulation Toolbar for Active Selected Overlay
                  if (state.selectedOverlay != null)
                    Container(
                      key: const ValueKey<String>('stamp_manipulation_toolbar'),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        border: Border(top: BorderSide(color: palette.border)),
                      ),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_scale_down',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(l10n.stampScaleSmaller),
                            onPressed: () => ctrl.scaleSelectedOverlay(0.88),
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_scale_up',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(l10n.stampScaleLarger),
                            onPressed: () => ctrl.scaleSelectedOverlay(1.14),
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_rotate_left',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(l10n.stampRotateLeft),
                            onPressed: () =>
                                ctrl.rotateSelectedOverlay(-15.0),
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_rotate_right',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(l10n.stampRotateRight),
                            onPressed: () => ctrl.rotateSelectedOverlay(15.0),
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_rotate_reset',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: const Text('0°'),
                            onPressed: ctrl.resetSelectedOverlayRotation,
                          ),
                          ActionChip(
                            key: const ValueKey<String>(
                              'stamp_toolbar_duplicate',
                            ),
                            visualDensity: VisualDensity.compact,
                            label: Text(l10n.stampDuplicate),
                            onPressed: ctrl.duplicateSelectedOverlay,
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'stamp_toolbar_delete',
                            ),
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.actionDelete,
                            icon: Icon(
                              Icons.delete_outline,
                              color: palette.crimson,
                              size: 20,
                            ),
                            onPressed: () =>
                                ctrl.deleteOverlay(state.selectedOverlay!.id),
                          ),
                        ],
                      ),
                    ),

                   // Multi-Page Strip with Stamp Count Badges
                   if (state.pageCount > 1)
                     SizedBox(
                       height: math.max(
                         48.0,
                         MediaQuery.textScalerOf(context).scale(32.0) + 18.0,
                       ),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.pageCount,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, pageIdx) {
                          final active = pageIdx == state.activePageIndex;
                          final stampCount = state.countOverlaysOnPage(pageIdx);
                          final label = stampCount > 0
                              ? l10n.pageChipWithStampsLabel(
                                  pageIdx + 1,
                                  stampCount,
                                )
                              : l10n.pageChipLabel(pageIdx + 1);
                          return ChoiceChip(
                            key: ValueKey<String>('sign_page_chip_$pageIdx'),
                            label: Text(
                              label,
                              style: (textTheme.labelSmall ?? const TextStyle())
                                  .tabular,
                            ),
                            selected: active,
                            onSelected: (_) => ctrl.setActivePageIndex(pageIdx),
                          );
                        },
                      ),
                    ),

                  // Sticky Burn-In CTA
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      border: Border(top: BorderSide(color: palette.border)),
                      boxShadow: palette.stickyDockShadow,
                    ),
                    child: FilledButton.icon(
                      key: const ValueKey<String>(
                        'sign_apply_burn_in_cta_button',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.ctaPrimary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed:
                          (state.overlays.isEmpty || state.isBurningIn)
                              ? null
                              : () async {
                                  final record = await ctrl.applyAndBurnIn();
                                  if (!context.mounted) return;
                                  if (record == null &&
                                      ctrl.currentState.quotaBlock != null) {
                                    await showProUpgradePromptSheet(
                                      context,
                                      reason: ctrl.currentState.quotaBlock!,
                                    );
                                    return;
                                  }
                                  if (record != null) {
                                    await Navigator.of(context).pushReplacement(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ExportCelebrationScreen(
                                          exportedDocument: record,
                                          operationBadgeLabel:
                                              l10n.signHankoScreenTitle,
                                        ),
                                      ),
                                    );
                                  }
                                },
                      icon: const Icon(Icons.verified_outlined, size: 19),
                      label: Text(
                        l10n.applyAndSavePdfCta(state.overlays.length),
                        style:
                            const TextStyle(fontWeight: FontWeight.w700).tabular,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildOverlayWidget({
    required PlacedOverlayItem overlay,
    required bool isSelected,
    required Rect containedRect,
    required SignHankoController ctrl,
    required StudioPalette palette,
  }) {
    final stageRect = PdfPageCoordinateMapper.normalizedToStageRect(
      normalizedLeft: overlay.normalizedLeft,
      normalizedTop: overlay.normalizedTop,
      normalizedWidth: overlay.normalizedWidth,
      normalizedHeight: overlay.normalizedHeight,
      containedPageRect: containedRect,
    );

    return Positioned.fromRect(
      rect: stageRect,
      child: GestureDetector(
        key: ValueKey<String>('placed_overlay_${overlay.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => ctrl.selectOverlay(overlay.id),
        onScaleStart: (_) {
          ctrl.selectOverlay(overlay.id);
          _gestureInitialScale = 1.0;
          _gestureInitialRotation = overlay.rotationDegrees;
        },
        onScaleUpdate: (details) {
          if (containedRect.width <= 0 || containedRect.height <= 0) return;

          final dxNorm = details.focalPointDelta.dx / containedRect.width;
          final dyNorm = details.focalPointDelta.dy / containedRect.height;
          if (dxNorm.abs() > 1e-5 || dyNorm.abs() > 1e-5) {
            ctrl.moveOverlayByNormalizedDelta(
              overlay.id,
              deltaNormX: dxNorm,
              deltaNormY: dyNorm,
            );
          }

          if (details.pointerCount >= 2) {
            final stepScale = details.scale / _gestureInitialScale;
            _gestureInitialScale = details.scale;
            if ((stepScale - 1.0).abs() > 0.01) {
              ctrl.scaleSelectedOverlay(stepScale);
            }
            final latest = ctrl.currentState.selectedOverlay ?? overlay;
            final nextDeg =
                _gestureInitialRotation + (details.rotation * 180.0 / math.pi);
            ctrl.updateOverlayNormalizedRect(
              overlay.id,
              normalizedLeft: latest.normalizedLeft,
              normalizedTop: latest.normalizedTop,
              rotationDegrees: nextDeg,
            );
          }
        },
        child: Transform.rotate(
          angle: overlay.rotationDegrees * math.pi / 180.0,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: Container(
                  decoration: isSelected
                      ? BoxDecoration(
                          border: Border.all(
                            color: palette.crimson,
                            width: 1.6,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        )
                      : null,
                  child: Image.memory(
                    overlay.pngBytes,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  right: -8,
                  bottom: -8,
                  child: GestureDetector(
                    key: ValueKey<String>(
                      'overlay_corner_handle_${overlay.id}',
                    ),
                    onPanUpdate: (d) {
                      final factor = 1.0 + (d.delta.dx + d.delta.dy) / 140.0;
                      ctrl.scaleSelectedOverlay(factor.clamp(0.85, 1.18));
                    },
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: palette.crimson,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: const Icon(
                        Icons.open_in_full,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
