import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/file_format_utils.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../core/widgets_bridge/home_widget_sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../../studio/navigation/tool_route_dispatcher.dart';
import '../../viewer/presentation/pdf_viewer_screen.dart';
import '../data/document_library_repository.dart';

/// Tab 1 — SQLite Document & Folder Library screen with long-press / 1-tap
/// Batch Multi-Select Mode (Share, Move to Folder, Move to Vault, Delete).
class DocumentLibraryScreen extends ConsumerStatefulWidget {
  const DocumentLibraryScreen({super.key});

  @override
  ConsumerState<DocumentLibraryScreen> createState() =>
      _DocumentLibraryScreenState();
}

class _DocumentLibraryScreenState extends ConsumerState<DocumentLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = <String>{};

  String _searchQuery = '';
  bool _favoritesOnly = false;
  String? _selectedFolderId;
  LibrarySortOrder _sortOrder = LibrarySortOrder.recent;
  bool _manualSelectMode = false;

  bool get _isSelectionMode => _manualSelectMode || _selectedIds.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _manualSelectMode = false;
    });
  }

  void _toggleDocSelection(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) {
          _manualSelectMode = false;
        }
      } else {
        _selectedIds.add(id);
      }
    });
  }

  String _sourceBadgeLabel(AppLocalizations l10n, DocumentSourceTool tool) {
    return switch (tool) {
      DocumentSourceTool.imported => l10n.sourceImported,
      DocumentSourceTool.cameraScan => l10n.sourceCameraScan,
      DocumentSourceTool.photoToPdf => l10n.sourcePhotoToPdf,
      DocumentSourceTool.compressed => l10n.sourceCompressed,
      DocumentSourceTool.merged => l10n.sourceMerged,
      DocumentSourceTool.organized => l10n.sourceOrganized,
      DocumentSourceTool.signedHanko => l10n.sourceSignedHanko,
      DocumentSourceTool.passwordLocked => l10n.sourcePasswordLocked,
      DocumentSourceTool.passwordUnlocked => l10n.sourcePasswordUnlocked,
    };
  }

  String _sortLabel(AppLocalizations l10n, LibrarySortOrder sort) {
    return switch (sort) {
      LibrarySortOrder.recent => l10n.sortRecentLabel,
      LibrarySortOrder.titleAsc => l10n.sortNameAscLabel,
      LibrarySortOrder.sizeDesc => l10n.sortSizeDescLabel,
    };
  }

  Future<void> _handleImportPdf() async {
    final picker = ref.read(externalPdfPickerProvider);
    final picked = await picker();
    if (picked == null || !mounted) return;

    final repo = ref.read(documentLibraryRepositoryProvider);
    final imported = await repo.importExternalPdfFile(
      sourcePath: picked.path,
      preferredTitle: picked.displayName,
      folderId: _selectedFolderId,
    );
    if (!mounted) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(
          documentId: imported.id,
          initialDocument: imported,
        ),
      ),
    );
  }

  Future<void> _showCreateFolderDialog(AppLocalizations l10n) async {
    final ctrl = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.newFolderDialogTitle),
        content: TextField(
          key: const ValueKey<String>('new_folder_name_input'),
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.folderNameHint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey<String>('new_folder_confirm_button'),
            onPressed: () => Navigator.of(dialogCtx).pop(ctrl.text),
            child: Text(l10n.actionCreate),
          ),
        ],
      ),
    );

    if (submitted != null && submitted.trim().isNotEmpty) {
      final repo = ref.read(documentLibraryRepositoryProvider);
      await repo.createFolder(submitted);
    }
  }

  Future<void> _showFolderActionsSheet(
    DocumentFolder folder,
    AppLocalizations l10n,
  ) async {
    final repo = ref.read(documentLibraryRepositoryProvider);

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.renameFolderDialogTitle),
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                final ctrl = TextEditingController(text: folder.name);
                final newName = await showDialog<String>(
                  context: context,
                  builder: (dlg) => AlertDialog(
                    title: Text(l10n.renameFolderDialogTitle),
                    content: TextField(controller: ctrl, autofocus: true),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(dlg).pop(),
                        child: Text(l10n.actionCancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dlg).pop(ctrl.text),
                        child: Text(l10n.actionSave),
                      ),
                    ],
                  ),
                );
                if (newName != null && newName.trim().isNotEmpty) {
                  await repo.renameFolder(folder.id, newName);
                }
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: context.studioPalette.crimson,
              ),
              title: Text(l10n.deleteFolderDialogTitle),
              subtitle: Text(l10n.deleteFolderDialogBody),
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                if (_selectedFolderId == folder.id) {
                  setState(() => _selectedFolderId = null);
                }
                await repo.deleteFolder(folder.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRenameDocumentDialog(
    PdfDocumentRecord doc,
    AppLocalizations l10n,
  ) async {
    final ctrl = TextEditingController(text: doc.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (dlg) => AlertDialog(
        title: Text(l10n.renameDocumentDialogTitle),
        content: TextField(controller: ctrl, autofocus: true),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dlg).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dlg).pop(ctrl.text),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    if (newTitle != null && newTitle.trim().isNotEmpty) {
      final repo = ref.read(documentLibraryRepositoryProvider);
      await repo.renameDocument(doc.id, newTitle);
    }
  }

  Future<void> _showMoveToFolderDialog(
    List<String> docIds,
    String? currentSingleFolderId,
    List<DocumentFolder> folders,
    AppLocalizations l10n, {
    bool exitSelectionOnComplete = false,
  }) async {
    final repo = ref.read(documentLibraryRepositoryProvider);
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.folder_off_outlined),
              title: Text(l10n.noFolderUnassigned),
              selected:
                  docIds.length == 1 && currentSingleFolderId == null,
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                for (final id in docIds) {
                  await repo.moveDocumentToFolder(id, null);
                }
                if (exitSelectionOnComplete && mounted) {
                  _clearSelection();
                }
              },
            ),
            for (final folder in folders)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(folder.name),
                selected:
                    docIds.length == 1 && currentSingleFolderId == folder.id,
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  for (final id in docIds) {
                    await repo.moveDocumentToFolder(id, folder.id);
                  }
                  if (exitSelectionOnComplete && mounted) {
                    _clearSelection();
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBatchShare(List<PdfDocumentRecord> visibleDocs) async {
    final selectedDocs = visibleDocs
        .where((d) => _selectedIds.contains(d.id))
        .toList(growable: false);
    if (selectedDocs.isEmpty) return;
    HapticFeedback.lightImpact();
    final share = ref.read(externalFileShareProvider);
    await share(
      selectedDocs.map((d) => d.filePath).toList(growable: false),
      subject: selectedDocs.length == 1 ? selectedDocs.first.title : null,
    );
    if (mounted) _clearSelection();
  }

  Future<void> _handleBatchVault() async {
    final ids = _selectedIds.toList(growable: false);
    if (ids.isEmpty) return;
    final quota = ref.read(studioQuotaPolicyProvider);
    if (!quota.canUsePrivateVault) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.privateVaultProRequired,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final repo = ref.read(documentLibraryRepositoryProvider);
    for (final id in ids) {
      await repo.setDocumentVaulted(id, isVaulted: true);
    }
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (mounted) _clearSelection();
  }

  Future<void> _handleBatchDelete(AppLocalizations l10n) async {
    final ids = _selectedIds.toList(growable: false);
    if (ids.isEmpty) return;
    final palette = context.studioPalette;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dlg) => AlertDialog(
        title: Text(l10n.batchDeleteConfirmTitle(ids.length)),
        content: Text(l10n.batchDeleteConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dlg).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey<String>('library_batch_delete_confirm_button'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaPrimary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dlg).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    HapticFeedback.mediumImpact();
    final repo = ref.read(documentLibraryRepositoryProvider);
    for (final id in ids) {
      await repo.deleteDocument(id);
    }
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (mounted) _clearSelection();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    ref.watch(libraryRevisionStreamProvider);
    final repo = ref.watch(documentLibraryRepositoryProvider);
    final foldersAsync = ref.watch(libraryFoldersProvider);
    final folders = foldersAsync.valueOrNull ?? const <DocumentFolder>[];

    final hasActiveFilter = _searchQuery.trim().isNotEmpty ||
        _favoritesOnly ||
        _selectedFolderId != null;

    return FutureBuilder<List<PdfDocumentRecord>>(
      future: repo.listLibraryDocuments(
        searchQuery: _searchQuery,
        folderId: _selectedFolderId,
        favoritesOnly: _favoritesOnly,
        sort: _sortOrder,
      ),
      builder: (context, snapshot) {
        final docs = snapshot.data ?? const <PdfDocumentRecord>[];
        final showMultiSelectButton = docs.isNotEmpty || _isSelectionMode;

        return Column(
          children: <Widget>[
            // Top Header + Batch Toggle + Import Button + Live Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        l10n.navLibrary,
                        style: textTheme.headlineMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (showMultiSelectButton) ...<Widget>[
                            IconButton(
                              key: const ValueKey<String>(
                                'library_toggle_select_mode_button',
                              ),
                              visualDensity: VisualDensity.compact,
                              tooltip: _isSelectionMode
                                  ? l10n.libraryClearSelectionTooltip
                                  : l10n.librarySelectAllTooltip,
                              style: IconButton.styleFrom(
                                backgroundColor: _isSelectionMode
                                    ? palette.crimsonSoft
                                    : palette.surface,
                                side: BorderSide(
                                  color: _isSelectionMode
                                      ? palette.crimson.withValues(alpha: 0.35)
                                      : palette.border,
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                if (_isSelectionMode) {
                                  _clearSelection();
                                } else {
                                  setState(() => _manualSelectMode = true);
                                }
                              },
                              icon: Icon(
                                _isSelectionMode
                                    ? Icons.close_rounded
                                    : Icons.checklist_rtl_rounded,
                                size: 19,
                                color: _isSelectionMode
                                    ? palette.crimson
                                    : palette.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: FilledButton.icon(
                              key: const ValueKey<String>(
                                'library_import_pdf_button',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.ctaPrimary,
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: _handleImportPdf,
                              icon: const Icon(Icons.add, size: 17),
                              label: Text(
                                l10n.importPdfButton,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Live Search Bar with soft card elevation
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: palette.cardShadow,
                    ),
                    child: TextField(
                      key: const ValueKey<String>('library_search_field'),
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: l10n.librarySearchHint,
                        prefixIcon: Icon(
                          Icons.search,
                          size: 20,
                          color: palette.textMuted,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                key: const ValueKey<String>(
                                  'library_search_clear',
                                ),
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: palette.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: palette.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: palette.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Folder & Favorites Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        ChoiceChip(
                          key: const ValueKey<String>('filter_chip_all'),
                          label: Text(l10n.filterAllLabel),
                          selected:
                              !_favoritesOnly && _selectedFolderId == null,
                          onSelected: (_) {
                            setState(() {
                              _favoritesOnly = false;
                              _selectedFolderId = null;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          key: const ValueKey<String>('filter_chip_favorites'),
                          label: Text(l10n.filterFavoritesLabel),
                          selected: _favoritesOnly,
                          onSelected: (selected) {
                            setState(() {
                              _favoritesOnly = selected;
                            });
                          },
                        ),
                        for (final folder in folders) ...<Widget>[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onLongPress: () => _showFolderActionsSheet(
                              folder,
                              l10n,
                            ),
                            child: ChoiceChip(
                              key: ValueKey<String>('folder_chip_${folder.id}'),
                              label: Text(folder.name),
                              selected: _selectedFolderId == folder.id,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedFolderId =
                                      selected ? folder.id : null;
                                });
                              },
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        ActionChip(
                          key: const ValueKey<String>('create_folder_chip'),
                          label: Text(l10n.newFolderButton),
                          onPressed: () => _showCreateFolderDialog(l10n),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Sort Order Selector Strip
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        for (final sort in LibrarySortOrder.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: ValueKey<String>('sort_chip_${sort.name}'),
                              label: Text(_sortLabel(l10n, sort)),
                              selected: _sortOrder == sort,
                              onSelected: (_) =>
                                  setState(() => _sortOrder = sort),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Filtered Non-Vaulted Documents List + Batch Action Dock
            Expanded(
              child: Builder(
                builder: (context) {
                  if (docs.isEmpty) {
                    if (hasActiveFilter) {
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 340),
                            padding: const EdgeInsets.all(22),
                            decoration: palette.cardDecoration(radius: 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: 48,
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: palette.subtleSurface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search_off_rounded,
                                    size: 23,
                                    color: palette.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.emptyLibraryFilteredTitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: palette.textMuted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    // Welcoming First-Run Empty Library Studio Card
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          key: const ValueKey<String>(
                            'library_first_run_empty_card',
                          ),
                          constraints: const BoxConstraints(maxWidth: 390),
                          padding: const EdgeInsets.all(22),
                          decoration: palette.cardDecoration(
                            radius: 22,
                            isHero: true,
                            heroAccent: palette.crimson,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const BentoToolIcon(
                                kind: BentoToolKind.photoToPdf,
                                size: 54,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                l10n.emptyRecentTitle,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.emptyRecentSubtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textMuted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                key: const ValueKey<String>(
                                  'library_empty_import_cta_button',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: palette.ctaPrimary,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 46),
                                ),
                                onPressed: _handleImportPdf,
                                icon: const Icon(
                                  Icons.file_open_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.importPdfButton),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                key: const ValueKey<String>(
                                  'library_empty_scan_cta_button',
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 44),
                                ),
                                onPressed: () => ToolRouteDispatcher.openTool(
                                  context,
                                  BentoToolKind.cameraScan,
                                ),
                                icon: Icon(
                                  Icons.document_scanner_outlined,
                                  size: 18,
                                  color: palette.indigoAccent,
                                ),
                                label: Text(l10n.toolCameraScanTitle),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

              final selectedCount =
                  docs.where((d) => _selectedIds.contains(d.id)).length;

              return Column(
                children: <Widget>[
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final isSelected = _selectedIds.contains(doc.id);
                        final sizeText =
                            FileFormatUtils.formatBytes(doc.fileSizeBytes);
                        final pagesText = doc.isEncrypted && doc.pageCount == 0
                            ? l10n.encryptedBadgeLabel
                            : l10n.pageCountLabel(doc.pageCount);

                        return InkWell(
                          key: ValueKey<String>('library_doc_${doc.id}'),
                          borderRadius: BorderRadius.circular(16),
                          onLongPress: () {
                            HapticFeedback.mediumImpact();
                            setState(() {
                              _manualSelectMode = true;
                              _selectedIds.add(doc.id);
                            });
                          },
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleDocSelection(doc.id);
                              return;
                            }
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => PdfViewerScreen(
                                  documentId: doc.id,
                                  initialDocument: doc,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: palette.cardDecoration(
                              radius: 16,
                              borderColor: isSelected
                                  ? palette.crimson.withValues(alpha: 0.65)
                                  : palette.border,
                              isHero: isSelected,
                              heroAccent: isSelected ? palette.crimson : null,
                            ),
                            child: Row(
                              children: <Widget>[
                                if (_isSelectionMode) ...<Widget>[
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    key: ValueKey<String>(
                                      'batch_check_${doc.id}',
                                    ),
                                    size: 22,
                                    color: isSelected
                                        ? palette.crimson
                                        : palette.textMuted,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Container(
                                  width: 46,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: palette.paperThumbShadow,
                                  ),
                                  child: PdfPageThumbnailTile(
                                    filePath: doc.filePath,
                                    fileSizeBytes: doc.fileSizeBytes,
                                    pageIndex: 0,
                                    widthPx: 180,
                                    isEncrypted: doc.isEncrypted,
                                    borderRadius: 8,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        doc.title,
                                        style: textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 5),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: <Widget>[
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: palette.subtleSurface,
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Text(
                                              _sourceBadgeLabel(
                                                l10n,
                                                doc.sourceTool,
                                              ),
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: palette.textPrimary,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            '$sizeText • $pagesText',
                                            style: (textTheme.bodySmall ??
                                                    const TextStyle())
                                                .tabular,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (!_isSelectionMode) ...<Widget>[
                                  IconButton(
                                    key:
                                        ValueKey<String>('fav_toggle_${doc.id}'),
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      doc.isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 20,
                                      color: doc.isFavorite
                                          ? palette.crimson
                                          : palette.textMuted,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      repo.toggleFavorite(doc.id);
                                    },
                                  ),
                                  PopupMenuButton<String>(
                                    key:
                                        ValueKey<String>('doc_menu_${doc.id}'),
                                    onSelected: (action) async {
                                      switch (action) {
                                        case 'open':
                                          await Navigator.of(context)
                                              .push<void>(
                                            MaterialPageRoute<void>(
                                              builder: (_) => PdfViewerScreen(
                                                documentId: doc.id,
                                                initialDocument: doc,
                                              ),
                                            ),
                                          );
                                        case 'share':
                                          final share = ref.read(
                                            externalFileShareProvider,
                                          );
                                          await share(
                                            <String>[doc.filePath],
                                            subject: doc.title,
                                          );
                                        case 'rename':
                                          await _showRenameDocumentDialog(
                                            doc,
                                            l10n,
                                          );
                                        case 'folder':
                                          await _showMoveToFolderDialog(
                                            <String>[doc.id],
                                            doc.folderId,
                                            folders,
                                            l10n,
                                          );
                                        case 'vault':
                                          final quota = ref.read(
                                            studioQuotaPolicyProvider,
                                          );
                                          if (!quota.canUsePrivateVault) {
                                            await showProUpgradePromptSheet(
                                              context,
                                              reason: QuotaBlockReason
                                                  .privateVaultProRequired,
                                            );
                                            return;
                                          }
                                          await repo.setDocumentVaulted(
                                            doc.id,
                                            isVaulted: true,
                                          );
                                          await ref
                                              .read(
                                                homeWidgetSyncServiceProvider,
                                              )
                                              .syncLastPublicPdf();
                                        case 'delete':
                                          await repo.deleteDocument(doc.id);
                                          await ref
                                              .read(
                                                homeWidgetSyncServiceProvider,
                                              )
                                              .syncLastPublicPdf();
                                      }
                                    },
                                    itemBuilder: (_) =>
                                        <PopupMenuEntry<String>>[
                                      PopupMenuItem<String>(
                                        value: 'open',
                                        child: Text(l10n.actionOpen),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'share',
                                        child: Text(l10n.actionShare),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'rename',
                                        child: Text(l10n.actionRename),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'folder',
                                        child: Text(l10n.actionMoveToFolder),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'vault',
                                        child: Text(l10n.actionMoveToVault),
                                      ),
                                      const PopupMenuDivider(),
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Text(
                                          l10n.actionDelete,
                                          style: TextStyle(
                                            color: palette.crimson,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Batch Multi-Select Action Dock
                  if (_isSelectionMode)
                    Container(
                      key: const ValueKey<String>('library_batch_action_bar'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        border: Border(top: BorderSide(color: palette.border)),
                        boxShadow: palette.stickyDockShadow,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.librarySelectedCountLabel(selectedCount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.titleSmall ?? const TextStyle())
                                  .tabular
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'library_batch_select_all_button',
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.librarySelectAllTooltip,
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedIds
                                  ..clear()
                                  ..addAll(docs.map((d) => d.id));
                              });
                            },
                            icon: const Icon(Icons.select_all_rounded, size: 19),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'library_batch_share_button',
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.actionShare,
                            onPressed: selectedCount == 0
                                ? null
                                : () => _handleBatchShare(docs),
                            icon: const Icon(Icons.ios_share_outlined, size: 19),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'library_batch_folder_button',
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.actionMoveToFolder,
                            onPressed: selectedCount == 0
                                ? null
                                : () => _showMoveToFolderDialog(
                                      _selectedIds.toList(growable: false),
                                      null,
                                      folders,
                                      l10n,
                                      exitSelectionOnComplete: true,
                                    ),
                            icon: const Icon(
                              Icons.drive_file_move_outlined,
                              size: 19,
                            ),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'library_batch_vault_button',
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.actionMoveToVault,
                            onPressed:
                                selectedCount == 0 ? null : _handleBatchVault,
                            icon: const Icon(Icons.shield_outlined, size: 19),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'library_batch_delete_button',
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 36,
                              height: 36,
                            ),
                            padding: EdgeInsets.zero,
                            tooltip: l10n.actionDelete,
                            onPressed: selectedCount == 0
                                ? null
                                : () => _handleBatchDelete(l10n),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: selectedCount == 0
                                  ? palette.textMuted
                                  : palette.crimson,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
      },
    );
  }
}
