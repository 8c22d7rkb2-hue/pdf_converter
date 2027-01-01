import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../../core/services/external_intent_tracker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../core/widgets_bridge/home_widget_sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/data/document_library_repository.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../../studio/navigation/tool_route_dispatcher.dart';

/// Smooth native-thumbnail PDF Viewer built strictly on [NativePdfPlatform]
/// and Flutter's [InteractiveViewer] (zero third-party commercial/GPL viewers).
class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.documentId,
    this.initialDocument,
    this.openedFromExternalIntent = false,
  });

  final String documentId;
  final PdfDocumentRecord? initialDocument;
  final bool openedFromExternalIntent;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _passwordController = TextEditingController();

  PdfDocumentRecord? _document;
  int _currentPageIndex = 0;
  String? _unlockedSessionPassword;
  bool _obscurePassword = true;
  bool _isUnlocking = false;
  String? _passwordErrorText;
  late bool _showQuickActionsBanner;

  @override
  void initState() {
    super.initState();
    _document = widget.initialDocument;
    _showQuickActionsBanner = widget.openedFromExternalIntent;
    _refreshDocumentAndMarkOpened();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _refreshDocumentAndMarkOpened() async {
    final repo = ref.read(documentLibraryRepositoryProvider);
    final loaded = await repo.getDocumentById(widget.documentId);
    if (!mounted) return;
    if (loaded != null) {
      setState(() => _document = loaded);
      await repo.markDocumentOpened(loaded.id);
    }
  }

  Future<void> _reloadDocumentRecord() async {
    final repo = ref.read(documentLibraryRepositoryProvider);
    final latest = await repo.getDocumentById(widget.documentId);
    if (!mounted || latest == null) return;
    setState(() => _document = latest);
  }

  Future<void> _attemptPasswordUnlock() async {
    final doc = _document;
    if (doc == null) return;
    final l10n = AppLocalizations.of(context);
    final candidate = _passwordController.text;

    if (candidate.isEmpty) {
      setState(() => _passwordErrorText = l10n.viewerInvalidPasswordError);
      return;
    }

    setState(() {
      _isUnlocking = true;
      _passwordErrorText = null;
    });

    try {
      final nativePdf = ref.read(nativePdfPlatformProvider);
      final info = await nativePdf.inspectPdf(
        doc.filePath,
        password: candidate,
      );
      final repo = ref.read(documentLibraryRepositoryProvider);
      if (info.pageCount > 0 && info.pageCount != doc.pageCount) {
        await repo.updateMetadataAfterUnlock(
          doc.id,
          pageCount: info.pageCount,
        );
      }
      final updated = await repo.getDocumentById(doc.id);
      if (!mounted) return;
      setState(() {
        _unlockedSessionPassword = candidate;
        _document = updated ?? doc.copyWith(pageCount: info.pageCount);
        _currentPageIndex = 0;
        _isUnlocking = false;
        _passwordErrorText = null;
      });
    } on NativePdfException catch (error) {
      if (!mounted) return;
      setState(() {
        _isUnlocking = false;
        _passwordErrorText =
            (error.code == NativePdfException.invalidPassword ||
                    error.code == NativePdfException.passwordRequired)
                ? l10n.viewerInvalidPasswordError
                : error.message;
      });
    }
  }

  Future<void> _handleToggleFavorite() async {
    final doc = _document;
    if (doc == null) return;
    final repo = ref.read(documentLibraryRepositoryProvider);
    final updated = await repo.toggleFavorite(doc.id);
    if (!mounted || updated == null) return;
    setState(() => _document = updated);
  }

  Future<void> _showRenameDialog() async {
    final doc = _document;
    if (doc == null) return;
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: doc.title);

    final submitted = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.renameDocumentDialogTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );

    if (submitted != null && submitted.trim().isNotEmpty) {
      final repo = ref.read(documentLibraryRepositoryProvider);
      await repo.renameDocument(doc.id, submitted);
      await _reloadDocumentRecord();
    }
  }

  Future<void> _showMoveToFolderSheet() async {
    final doc = _document;
    if (doc == null) return;
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(documentLibraryRepositoryProvider);
    final folders = await repo.listFolders();
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.folder_off_outlined),
              title: Text(l10n.noFolderUnassigned),
              selected: doc.folderId == null,
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await repo.moveDocumentToFolder(doc.id, null);
                await _reloadDocumentRecord();
              },
            ),
            for (final folder in folders)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(folder.name),
                selected: doc.folderId == folder.id,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await repo.moveDocumentToFolder(doc.id, folder.id);
                  await _reloadDocumentRecord();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleMoveToVaultToggle() async {
    final doc = _document;
    if (doc == null) return;
    final targetVaultState = !doc.isVaulted;
    if (targetVaultState &&
        !ref.read(studioQuotaPolicyProvider).canUsePrivateVault) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.privateVaultProRequired,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(documentLibraryRepositoryProvider);
    await repo.setDocumentVaulted(doc.id, isVaulted: targetVaultState);
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (!mounted) return;
    if (targetVaultState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.movedToVaultNotice)),
      );
      Navigator.of(context).pop();
    } else {
      await _reloadDocumentRecord();
    }
  }

  Future<void> _handleDeleteDocument() async {
    final doc = _document;
    if (doc == null) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteDocumentDialogTitle),
        content: Text(l10n.deleteDocumentDialogBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = ref.read(documentLibraryRepositoryProvider);
      await repo.deleteDocument(doc.id);
      await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final doc = _document;

    if (doc == null) {
      return Scaffold(
        backgroundColor: palette.canvas,
        appBar: AppBar(),
        body: const SizedBox.shrink(),
      );
    }

    final isLockedPendingPassword =
        doc.isEncrypted && _unlockedSessionPassword == null;
    final totalPages = doc.pageCount > 0 ? doc.pageCount : 1;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(
          doc.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          if (!isLockedPendingPassword && doc.pageCount > 0)
            Center(
              child: Container(
                key: const ValueKey<String>('viewer_page_counter'),
                margin: const EdgeInsetsDirectional.only(end: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.subtleSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  l10n.viewerPageCounter(_currentPageIndex + 1, totalPages),
                  style: (textTheme.labelSmall ?? const TextStyle())
                      .tabular
                      .copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
          IconButton(
            key: const ValueKey<String>('viewer_favorite_toggle'),
            tooltip: l10n.filterFavoritesLabel,
            icon: Icon(
              doc.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: doc.isFavorite ? palette.crimson : palette.textPrimary,
            ),
            onPressed: _handleToggleFavorite,
          ),
          PopupMenuButton<String>(
            key: const ValueKey<String>('viewer_overflow_menu'),
            onSelected: (action) {
              switch (action) {
                case 'rename':
                  _showRenameDialog();
                case 'folder':
                  _showMoveToFolderSheet();
                case 'vault':
                  _handleMoveToVaultToggle();
                case 'delete':
                  _handleDeleteDocument();
              }
            },
            itemBuilder: (_) => <PopupMenuEntry<String>>[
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
                child: Text(
                  doc.isVaulted
                      ? l10n.actionRemoveFromVault
                      : l10n.actionMoveToVault,
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(
                  l10n.actionDelete,
                  style: TextStyle(color: palette.crimson),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Non-blocking Quick Action Banner when launched via OS "Open With"
            if (_showQuickActionsBanner)
              Container(
                key: const ValueKey<String>('viewer_open_with_banner'),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(bottom: BorderSide(color: palette.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.viewerQuickActionsBanner,
                            style: textTheme.labelMedium?.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.viewerDismissBanner,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            setState(() => _showQuickActionsBanner = false);
                          },
                        ),
                      ],
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _QuickToolBannerChip(
                            label: l10n.toolCompressPdfTitle,
                            onTap: () => ToolRouteDispatcher.openTool(
                              context,
                              BentoToolKind.compressPdf,
                              seedDocument: doc,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickToolBannerChip(
                            label: l10n.toolHankoSignTitle,
                            onTap: () => ToolRouteDispatcher.openTool(
                              context,
                              BentoToolKind.hankoAndSign,
                              seedDocument: doc,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickToolBannerChip(
                            label: l10n.toolMergeSplitTitle,
                            onTap: () => ToolRouteDispatcher.openTool(
                              context,
                              BentoToolKind.mergeSplit,
                              seedDocument: doc,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _QuickToolBannerChip(
                            label: l10n.toolPdfToImageTitle,
                            onTap: () => ToolRouteDispatcher.openTool(
                              context,
                              BentoToolKind.pdfToImage,
                              seedDocument: doc,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Main Viewer Body: Encrypted Card OR Interactive Paged Canvas
            Expanded(
              child: isLockedPendingPassword
                  ? _buildEncryptedPasswordCard(context, l10n, palette)
                  : _buildUnlockedPageCanvas(context, doc, totalPages, palette),
            ),

            // Bottom Thumbnail Filmstrip Scrubber
            if (!isLockedPendingPassword && totalPages > 1)
              Container(
                height: math.max(
                  82.0,
                  66.0 + MediaQuery.textScalerOf(context).scale(14.0),
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: totalPages,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final isSelected = index == _currentPageIndex;
                    return GestureDetector(
                      key: ValueKey<String>('filmstrip_page_$index'),
                      onTap: () {
                        setState(() => _currentPageIndex = index);
                        if (_pageController.hasClients) {
                          _pageController.jumpToPage(index);
                        }
                      },
                      child: Container(
                        width: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                isSelected ? palette.crimson : palette.border,
                            width: isSelected ? 2.2 : 1.0,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            PdfPageThumbnailTile(
                              filePath: doc.filePath,
                              fileSizeBytes: doc.fileSizeBytes,
                              pageIndex: index,
                              widthPx: 180,
                              isEncrypted: doc.isEncrypted,
                              password: _unlockedSessionPassword,
                              borderRadius: 6,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? palette.crimson
                                      : Colors.black.withValues(alpha: 0.62),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ).tabular,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            // Bottom Quick Tool Action Dock
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
                boxShadow: palette.stickyDockShadow,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    _DockActionButton(
                      key: const ValueKey<String>('viewer_dock_share'),
                      icon: Icons.ios_share_outlined,
                      label: l10n.actionShare,
                      isPrimary: true,
                      onTap: () async {
                        final share = ref.read(externalFileShareProvider);
                        await share(
                          <String>[doc.filePath],
                          subject: doc.title,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _DockActionButton(
                      icon: Icons.compress,
                      label: l10n.toolCompressPdfTitle,
                      onTap: () => ToolRouteDispatcher.openTool(
                        context,
                        BentoToolKind.compressPdf,
                        seedDocument: doc,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DockActionButton(
                      icon: Icons.call_merge,
                      label: l10n.toolMergeSplitTitle,
                      onTap: () => ToolRouteDispatcher.openTool(
                        context,
                        BentoToolKind.mergeSplit,
                        seedDocument: doc,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DockActionButton(
                      icon: Icons.draw_outlined,
                      label: l10n.toolHankoSignTitle,
                      onTap: () => ToolRouteDispatcher.openTool(
                        context,
                        BentoToolKind.hankoAndSign,
                        seedDocument: doc,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DockActionButton(
                      icon: Icons.lock_outline,
                      label: l10n.toolPasswordLockTitle,
                      onTap: () => ToolRouteDispatcher.openTool(
                        context,
                        BentoToolKind.passwordLock,
                        seedDocument: doc,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEncryptedPasswordCard(
    BuildContext context,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          key: const ValueKey<String>('encrypted_pdf_card'),
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(22),
          decoration: palette.cardDecoration(
            radius: 20,
            isHero: true,
            heroAccent: palette.crimson,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const BentoToolIcon(
                kind: BentoToolKind.passwordLock,
                size: 56,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.viewerEncryptedTitle,
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.viewerEncryptedSubtitle,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey<String>('viewer_password_input'),
                controller: _passwordController,
                obscureText: _obscurePassword,
                onSubmitted: (_) => _attemptPasswordUnlock(),
                decoration: InputDecoration(
                  hintText: l10n.viewerPasswordHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
              ),
              if (_passwordErrorText != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _passwordErrorText!,
                  key: const ValueKey<String>('viewer_password_error'),
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.crimson,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey<String>('viewer_unlock_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.ctaPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isUnlocking ? null : _attemptPasswordUnlock,
                child: Text(l10n.viewerUnlockButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnlockedPageCanvas(
    BuildContext context,
    PdfDocumentRecord doc,
    int totalPages,
    StudioPalette palette,
  ) {
    return PageView.builder(
      controller: _pageController,
      itemCount: totalPages,
      onPageChanged: (index) {
        setState(() => _currentPageIndex = index);
      },
      itemBuilder: (context, index) {
        return InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.border),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.11),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: PdfPageThumbnailTile(
                  key: ValueKey<String>('viewer_main_page_$index'),
                  filePath: doc.filePath,
                  fileSizeBytes: doc.fileSizeBytes,
                  pageIndex: index,
                  widthPx: 960,
                  isEncrypted: doc.isEncrypted,
                  password: _unlockedSessionPassword,
                  borderRadius: 9,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickToolBannerChip extends StatelessWidget {
  const _QuickToolBannerChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    return ActionChip(
      backgroundColor: palette.subtleSurface,
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _DockActionButton extends StatelessWidget {
  const _DockActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: isPrimary ? palette.crimson : palette.subtleSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPrimary ? palette.crimson : palette.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: isPrimary ? Colors.white : palette.textPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: isPrimary ? Colors.white : palette.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
