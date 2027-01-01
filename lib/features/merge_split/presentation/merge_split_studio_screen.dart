import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../shared/export_celebration/export_celebration_screen.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../application/merge_pdfs_controller.dart';
import '../application/organize_pages_controller.dart';

enum MergeSplitTabMode {
  mergePdfs,
  splitOrganize,
}

/// Unified Visual PDF Merger, Splitter & 90° Page Organizer Studio.
class MergeSplitStudioScreen extends ConsumerStatefulWidget {
  const MergeSplitStudioScreen({
    super.key,
    this.initialDocument,
    this.initialTabMode,
  });

  final PdfDocumentRecord? initialDocument;
  final MergeSplitTabMode? initialTabMode;

  @override
  ConsumerState<MergeSplitStudioScreen> createState() =>
      _MergeSplitStudioScreenState();
}

class _MergeSplitStudioScreenState
    extends ConsumerState<MergeSplitStudioScreen> {
  final TextEditingController _rangeController = TextEditingController();

  late MergeSplitTabMode _activeTab;
  MergePdfsController? _mergeController;
  OrganizePagesController? _organizeController;
  VoidCallback? _removeMergeListener;
  VoidCallback? _removeOrganizeListener;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabMode ??
        (widget.initialDocument != null
            ? MergeSplitTabMode.splitOrganize
            : MergeSplitTabMode.mergePdfs);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final nativePdf = ref.read(nativePdfPlatformProvider);
    final repo = ref.read(documentLibraryRepositoryProvider);
    StudioQuotaPolicy readQuota() => ref.read(studioQuotaPolicyProvider);

    final mergeCtrl = MergePdfsController(
      nativePdf: nativePdf,
      libraryRepository: repo,
      quotaPolicyReader: readQuota,
      initialDocuments: widget.initialDocument != null
          ? <PdfDocumentRecord>[widget.initialDocument!]
          : const <PdfDocumentRecord>[],
    );
    final orgCtrl = OrganizePagesController(
      nativePdf: nativePdf,
      libraryRepository: repo,
      quotaPolicyReader: readQuota,
      initialDocument: widget.initialDocument,
    );

    _mergeController = mergeCtrl;
    _organizeController = orgCtrl;
    _removeMergeListener = mergeCtrl.addListener((_) {
      if (mounted) setState(() {});
    }, fireImmediately: false);
    _removeOrganizeListener = orgCtrl.addListener((_) {
      if (mounted) setState(() {});
    }, fireImmediately: false);
  }

  @override
  void dispose() {
    _rangeController.dispose();
    _removeMergeListener?.call();
    _removeOrganizeListener?.call();
    _mergeController?.dispose();
    _organizeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final mergeCtrl = _mergeController;
    final orgCtrl = _organizeController;
    if (mergeCtrl == null || orgCtrl == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(l10n.mergeSplitScreenTitle),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top Sculpted Segmented Switcher: Merge PDFs | Split & Organize
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.isDark ? palette.canvas : palette.subtleSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.border),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _SegmentedModePill(
                          key: const ValueKey<String>('tab_switch_merge'),
                          label: l10n.tabMergePdfs,
                          selected: _activeTab == MergeSplitTabMode.mergePdfs,
                          onTap: () => setState(
                            () => _activeTab = MergeSplitTabMode.mergePdfs,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _SegmentedModePill(
                          key: const ValueKey<String>('tab_switch_organize'),
                          label: l10n.tabSplitOrganize,
                          selected:
                              _activeTab == MergeSplitTabMode.splitOrganize,
                          onTap: () => setState(
                            () => _activeTab = MergeSplitTabMode.splitOrganize,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: _activeTab == MergeSplitTabMode.mergePdfs
                  ? _buildMergeTab(context, mergeCtrl, l10n, palette)
                  : _buildOrganizeTab(context, orgCtrl, l10n, palette),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMergeTab(
    BuildContext context,
    MergePdfsController ctrl,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    final state = ctrl.currentState;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        if (state.quotaBlock != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              localizedQuotaBlockMessage(l10n, state.quotaBlock!),
              style: textTheme.bodySmall?.copyWith(color: palette.crimson),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                l10n.mergeSummaryPill(state.items.length, state.totalPages),
                style: (textTheme.labelMedium ?? const TextStyle()).tabular,
              ),
              FilledButton.tonalIcon(
                key: const ValueKey<String>('merge_add_pdfs_button'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: state.isMerging
                    ? null
                    : () async {
                        final picked = await PdfSourceSelectorSheet.pickMultiple(
                          context: context,
                          ref: ref,
                        );
                        ctrl.addDocuments(picked);
                      },
                icon: const Icon(Icons.add, size: 17),
                label: Text(l10n.mergeAddPdfsButton),
              ),
            ],
          ),
        ),
        Expanded(
          child: state.items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.mergeNeedAtLeastTwoHint,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: state.items.length,
                  onReorderItem: (oldIndex, newIndex) => ctrl.reorderItems(
                    oldIndex,
                    newIndex,
                    isReorderableListRawIndex: false,
                  ),
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return Container(
                      key: ValueKey<String>('merge_item_${item.id}'),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(11),
                      decoration: palette.cardDecoration(radius: 16),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 40,
                            height: 54,
                            child: PdfPageThumbnailTile(
                              filePath: item.document.filePath,
                              fileSizeBytes: item.fileSizeBytes,
                              widthPx: 140,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.document.title,
                                  style: textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${FileFormatUtils.formatBytes(item.fileSizeBytes)} • '
                                  '${l10n.pageCountLabel(item.pageCount)}',
                                  style: (textTheme.bodySmall ??
                                          const TextStyle())
                                      .tabular,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: ValueKey<String>('merge_move_up_$index'),
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.keyboard_arrow_up, size: 20),
                            onPressed:
                                index > 0 ? () => ctrl.moveUp(index) : null,
                          ),
                          IconButton(
                            key: ValueKey<String>('merge_move_down_$index'),
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon:
                                const Icon(Icons.keyboard_arrow_down, size: 20),
                            onPressed: index < state.items.length - 1
                                ? () => ctrl.moveDown(index)
                                : null,
                          ),
                          IconButton(
                            key: ValueKey<String>('merge_remove_$index'),
                            constraints: const BoxConstraints.tightFor(
                              width: 32,
                              height: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () => ctrl.removeItem(item.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(top: BorderSide(color: palette.border)),
            boxShadow: palette.stickyDockShadow,
          ),
          child: FilledButton.icon(
            key: const ValueKey<String>('merge_execute_cta_button'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: state.canMerge
                ? () async {
                    final exported = await ctrl.merge();
                    if (!context.mounted || exported == null) return;
                    await Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ExportCelebrationScreen(
                          exportedDocument: exported,
                          operationBadgeLabel: l10n.tabMergePdfs,
                        ),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.call_merge, size: 19),
            label: Text(l10n.mergeCtaButton),
          ),
        ),
      ],
    );
  }

  Widget _buildOrganizeTab(
    BuildContext context,
    OrganizePagesController ctrl,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    final state = ctrl.currentState;
    final textTheme = Theme.of(context).textTheme;

    if (!state.hasSource) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          PdfSourceSelectorCard(
            onDocumentSelected: ctrl.loadDocument,
          ),
        ],
      );
    }

    final src = state.sourceDocument!;
    final slots = state.slots;
    final rows = <Widget>[];
    for (var i = 0; i < slots.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 10));
      final leftIdx = i;
      final rightIdx = (i + 1 < slots.length) ? i + 1 : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _buildOrganizeSlotTile(
                  context,
                  src,
                  slots[leftIdx],
                  leftIdx,
                  slots.length,
                  ctrl,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: rightIdx != null
                    ? _buildOrganizeSlotTile(
                        context,
                        src,
                        slots[rightIdx],
                        rightIdx,
                        slots.length,
                        ctrl,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            children: <Widget>[
              // Range Expression Bar
              Container(
                padding: const EdgeInsets.all(13),
                decoration: palette.cardDecoration(radius: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      key: const ValueKey<String>('organize_range_input'),
                      controller: _rangeController,
                      decoration: InputDecoration(
                        hintText: l10n.rangeInputHint,
                        errorText: state.rangeErrorCode != null
                            ? l10n.rangeErrorInvalid
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        ActionChip(
                          key: const ValueKey<String>('range_select_chip'),
                          label: Text(l10n.rangeSelectAction),
                          onPressed: () =>
                              ctrl.selectRange(_rangeController.text),
                        ),
                        ActionChip(
                          key: const ValueKey<String>('range_extract_chip'),
                          label: Text(l10n.rangeExtractKeepAction),
                          onPressed: () => ctrl
                              .extractKeepOnlyRange(_rangeController.text),
                        ),
                        ActionChip(
                          label: Text(l10n.organizeSelectAll),
                          onPressed: ctrl.selectAll,
                        ),
                        if (state.selectedCount > 0) ...<Widget>[
                          ActionChip(
                            label: Text(l10n.organizeRotateSelected),
                            onPressed: ctrl.rotateSelected90,
                          ),
                          ActionChip(
                            label: Text(l10n.organizeDeleteSelected),
                            onPressed: ctrl.deleteSelected,
                          ),
                        ],
                        ActionChip(
                          label: Text(l10n.organizeResetOriginal),
                          onPressed: ctrl.resetOriginal,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (state.quotaBlock != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    localizedQuotaBlockMessage(l10n, state.quotaBlock!),
                    style: textTheme.bodySmall?.copyWith(color: palette.crimson),
                  ),
                ),

              // 2-Column Interactive Page Grid
              Column(children: rows),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(top: BorderSide(color: palette.border)),
            boxShadow: palette.stickyDockShadow,
          ),
          child: FilledButton.icon(
            key: const ValueKey<String>('organize_export_cta_button'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: state.isExporting
                ? null
                : () async {
                    final exported = await ctrl.exportOrganizedPdf();
                    if (!context.mounted || exported == null) return;
                    await Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ExportCelebrationScreen(
                          exportedDocument: exported,
                          operationBadgeLabel: l10n.tabSplitOrganize,
                        ),
                      ),
                    );
                  },
            icon: const Icon(Icons.auto_awesome_motion_outlined, size: 19),
            label: Text(
              l10n.organizeExportCta(slots.length),
              style: const TextStyle(fontWeight: FontWeight.w700).tabular,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrganizeSlotTile(
    BuildContext context,
    PdfDocumentRecord src,
    EditablePageSlot slot,
    int index,
    int totalCount,
    OrganizePagesController ctrl,
  ) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final quarterTurns = (slot.normalizedRotation ~/ 90) % 4;

    final card = Container(
      key: ValueKey<String>('organize_slot_card_$index'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: slot.isSelected ? palette.crimsonSoft : palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: slot.isSelected ? palette.crimson : palette.border,
          width: slot.isSelected ? 1.8 : 1.0,
        ),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              InkWell(
                key: ValueKey<String>('organize_select_$index'),
                onTap: () => ctrl.toggleSlotSelected(slot.slotId),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: palette.subtleSurface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    (index + 1).toString().padLeft(2, '0'),
                    style: (textTheme.labelSmall ?? const TextStyle())
                        .tabular
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                key: ValueKey<String>('organize_rotate_$index'),
                onTap: () => ctrl.rotateSlot90(slot.slotId),
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.rotate_right, size: 17),
                ),
              ),
              if (totalCount > 1)
                InkWell(
                  key: ValueKey<String>('organize_delete_$index'),
                  onTap: () => ctrl.deleteSlot(slot.slotId),
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: Icon(Icons.close, size: 17),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => ctrl.toggleSlotSelected(slot.slotId),
            child: SizedBox(
              height: 108,
              child: RotatedBox(
                quarterTurns: quarterTurns,
                child: PdfPageThumbnailTile(
                  filePath: src.filePath,
                  fileSizeBytes: src.fileSizeBytes,
                  pageIndex: slot.sourcePageIndex,
                  widthPx: 240,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != index,
      onAcceptWithDetails: (d) => ctrl.reorderSlots(d.data, index),
      builder: (context, _, _) => LongPressDraggable<int>(
        data: index,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 145, child: card),
        ),
        child: card,
      ),
    );
  }
}

class _SegmentedModePill extends StatelessWidget {
  const _SegmentedModePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? (palette.isDark ? palette.crimsonSoft : palette.surface)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? Border.all(
                  color: palette.isDark
                      ? palette.crimson.withValues(alpha: 0.55)
                      : palette.border,
                )
              : null,
          boxShadow: selected ? palette.cardShadow : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelLarge?.copyWith(
            color: selected
                ? (palette.isDark ? palette.textPrimary : palette.crimson)
                : palette.textMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
