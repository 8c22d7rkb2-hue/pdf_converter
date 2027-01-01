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
import '../../library/data/document_library_repository.dart';
import '../../shared/pdf_picker/pdf_source_selector.dart';
import '../../shared/widgets/pdf_page_thumbnail_tile.dart';
import '../../viewer/presentation/pdf_viewer_screen.dart';
import '../services/vault_auth_service.dart';

/// Backwards-compatible symbol alias used by `WorkspaceShellScreen` and Phase 3 tests.
typedef VaultShellScreen = PrivateVaultScreen;

/// Biometric Private Vault Screen (`local_auth` + immediate background auto-lock).
///
/// - While locked: renders ONLY the vaulted document count badge (zero titles,
///   zero file paths, zero thumbnails exist in the widget tree).
/// - Auto-locks immediately when the app enters `AppLifecycleState.paused` or
///   `AppLifecycleState.hidden`.
/// - Moving documents into the Vault or deleting documents immediately syncs
///   `HomeWidgetSyncService` so vaulted titles never persist on Android widgets.
class PrivateVaultScreen extends ConsumerStatefulWidget {
  const PrivateVaultScreen({
    super.key,
    this.showStandaloneAppBar = false,
  });

  final bool showStandaloneAppBar;

  @override
  ConsumerState<PrivateVaultScreen> createState() => _PrivateVaultScreenState();
}

class _PrivateVaultScreenState extends ConsumerState<PrivateVaultScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();

  bool _isUnlocked = false;
  bool _isAuthenticating = false;
  String _searchQuery = '';
  VaultAuthOutcome? _lastAuthError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_isUnlocked && mounted) {
        setState(() {
          _isUnlocked = false;
          _searchQuery = '';
          _searchController.clear();
        });
      }
    }
  }

  void _lockNow() {
    setState(() {
      _isUnlocked = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  Future<void> _handleUnlockPressed() async {
    if (_isAuthenticating) return;
    final quota = ref.read(studioQuotaPolicyProvider);
    if (!quota.canUsePrivateVault) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.privateVaultProRequired,
      );
      return;
    }

    final l10n = AppLocalizations.of(context);
    final authService = ref.read(vaultAuthServiceProvider);
    final intentTracker = ref.read(externalIntentTrackerProvider);

    setState(() {
      _isAuthenticating = true;
      _lastAuthError = null;
    });

    try {
      final outcome = await intentTracker.runExternalFlow<VaultAuthOutcome>(
        ExternalIntentSource.systemPermission,
        () => authService.authenticate(localizedReason: l10n.vaultAuthReason),
      );
      if (!mounted) return;
      if (outcome == VaultAuthOutcome.authenticated) {
        setState(() {
          _isUnlocked = true;
          _lastAuthError = null;
        });
      } else {
        setState(() {
          _isUnlocked = false;
          _lastAuthError = outcome;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isAuthenticating = false);
      }
    }
  }

  Future<void> _handleAddPdfToVault() async {
    final quota = ref.read(studioQuotaPolicyProvider);
    if (!quota.canUsePrivateVault) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.privateVaultProRequired,
      );
      return;
    }

    final picked = await PdfSourceSelectorSheet.pickSingle(
      context: context,
      ref: ref,
      requireUnlocked: false,
    );
    if (picked == null || !mounted) return;

    final repo = ref.read(documentLibraryRepositoryProvider);
    await repo.setDocumentVaulted(picked.id, isVaulted: true);
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (mounted) setState(() {});
  }

  Future<void> _restoreToPublicLibrary(PdfDocumentRecord doc) async {
    final repo = ref.read(documentLibraryRepositoryProvider);
    await repo.setDocumentVaulted(doc.id, isVaulted: false);
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (mounted) setState(() {});
  }

  Future<void> _deleteVaultedDocument(PdfDocumentRecord doc) async {
    final repo = ref.read(documentLibraryRepositoryProvider);
    await repo.deleteDocument(doc.id);
    await ref.read(homeWidgetSyncServiceProvider).syncLastPublicPdf();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;

    final content = _isUnlocked
        ? _buildUnlockedVaultView(context, l10n, palette)
        : _buildLockedGateView(context, l10n, palette);

    if (!widget.showStandaloneAppBar) {
      return content;
    }

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(
          _isUnlocked ? l10n.vaultUnlockedTitle : l10n.vaultGateTitle,
        ),
        actions: <Widget>[
          if (_isUnlocked)
            IconButton(
              tooltip: l10n.vaultLockNowTooltip,
              onPressed: _lockNow,
              icon: const Icon(Icons.lock_outline),
            ),
        ],
      ),
      body: SafeArea(child: content),
    );
  }

  Widget _buildLockedGateView(
    BuildContext context,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final countAsync = ref.watch(vaultedDocumentCountProvider);
    final vaultedCount = countAsync.valueOrNull ?? 0;

    String? inlineErrorText;
    if (_lastAuthError == VaultAuthOutcome.deviceNotConfigured) {
      inlineErrorText = l10n.vaultDeviceNotConfiguredError;
    } else if (_lastAuthError == VaultAuthOutcome.failed) {
      inlineErrorText = l10n.vaultAuthFailedError;
    }

    final gateCard = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          key: const ValueKey<String>('vault_locked_gate_card'),
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: palette.cardDecoration(
            radius: 22,
            isHero: true,
            heroAccent: palette.success,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.successSoft.withValues(alpha: 0.55),
                  border: Border.all(
                    color: palette.success.withValues(alpha: 0.22),
                  ),
                ),
                child: const BentoToolIcon(
                  kind: BentoToolKind.privateVault,
                  size: 64,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.vaultGateTitle,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.vaultGateSubtitle,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                key: const ValueKey<String>('vault_locked_count_badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: palette.success.withValues(alpha: 0.30),
                  ),
                ),
                child: Text(
                  l10n.vaultLockedCountBadge(vaultedCount),
                  style: (textTheme.labelMedium ?? const TextStyle())
                      .tabular
                      .copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              if (inlineErrorText != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  key: const ValueKey<String>('vault_auth_error_banner'),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: palette.crimsonSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    inlineErrorText,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.crimson,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const ValueKey<String>('vault_unlock_cta_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.ctaPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                onPressed: _isAuthenticating ? null : _handleUnlockPressed,
                icon: const Icon(Icons.fingerprint, size: 20),
                label: Text(l10n.vaultUnlockCta),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.showStandaloneAppBar) {
      return gateCard;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.navVault,
                  style: textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: palette.success.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: palette.success,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'AES',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(child: gateCard),
      ],
    );
  }

  Widget _buildUnlockedVaultView(
    BuildContext context,
    AppLocalizations l10n,
    StudioPalette palette,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final repo = ref.watch(documentLibraryRepositoryProvider);
    ref.watch(libraryRevisionStreamProvider);

    return Column(
      key: const ValueKey<String>('vault_unlocked_workspace'),
      children: <Widget>[
        // Unlocked Vault Header Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.vaultUnlockedTitle,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.vaultAutoLockNotice,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.success,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey<String>('vault_lock_now_button'),
                tooltip: l10n.vaultLockNowTooltip,
                onPressed: _lockNow,
                icon: const Icon(Icons.lock_outline),
              ),
            ],
          ),
        ),

        // Add PDF to Vault CTA Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              key: const ValueKey<String>('vault_add_pdf_button'),
              onPressed: _handleAddPdfToVault,
              icon: const Icon(Icons.add, size: 17),
              label: Text(
                l10n.vaultAddFromLibraryButton
                    .replaceFirst(RegExp(r'^[+＋]\s*'), ''),
              ),
            ),
          ),
        ),

        // Vault Search Field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: TextField(
            key: const ValueKey<String>('vault_search_input'),
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: l10n.librarySearchHint,
              prefixIcon: const Icon(Icons.search, size: 19),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        Expanded(
          child: FutureBuilder<List<PdfDocumentRecord>>(
            future: repo.listVaultedDocuments(searchQuery: _searchQuery),
            builder: (context, snapshot) {
              final docs = snapshot.data ?? const <PdfDocumentRecord>[];
              if (docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.vaultEmptyUnlocked,
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: docs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return InkWell(
                    key: ValueKey<String>('vault_doc_card_${doc.id}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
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
                      decoration: palette.cardDecoration(radius: 16),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: palette.paperThumbShadow,
                            ),
                            child: PdfPageThumbnailTile(
                              filePath: doc.filePath,
                              fileSizeBytes: doc.fileSizeBytes,
                              isEncrypted: doc.isEncrypted,
                              widthPx: 160,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  doc.title,
                                  style: textTheme.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${FileFormatUtils.formatBytes(doc.fileSizeBytes)} • '
                                  '${doc.isEncrypted && doc.pageCount == 0 ? l10n.encryptedBadgeLabel : l10n.pageCountLabel(doc.pageCount)}',
                                  style: (textTheme.bodySmall ??
                                          const TextStyle())
                                      .tabular,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            key: ValueKey<String>('vault_restore_doc_${doc.id}'),
                            tooltip: l10n.actionRemoveFromVault,
                            icon: const Icon(
                              Icons.drive_file_move_rtl_outlined,
                              size: 20,
                            ),
                            onPressed: () => _restoreToPublicLibrary(doc),
                          ),
                          IconButton(
                            key: ValueKey<String>('vault_delete_doc_${doc.id}'),
                            tooltip: l10n.actionDelete,
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: palette.crimson,
                            ),
                            onPressed: () => _deleteVaultedDocument(doc),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
