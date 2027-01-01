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
import '../application/pdf_password_controller.dart';

/// Offline AES PDF Password Lock & Unlock Studio (`PDFパスワード保護`).
class PdfPasswordStudioScreen extends ConsumerStatefulWidget {
  const PdfPasswordStudioScreen({
    super.key,
    this.initialDocument,
  });

  final PdfDocumentRecord? initialDocument;

  @override
  ConsumerState<PdfPasswordStudioScreen> createState() =>
      _PdfPasswordStudioScreenState();
}

class _PdfPasswordStudioScreenState
    extends ConsumerState<PdfPasswordStudioScreen> {
  final TextEditingController _openPwdCtrl = TextEditingController();
  final TextEditingController _confirmPwdCtrl = TextEditingController();
  final TextEditingController _ownerPwdCtrl = TextEditingController();
  final TextEditingController _unlockPwdCtrl = TextEditingController();

  PdfPasswordController? _controller;
  VoidCallback? _removeListener;
  bool _initialized = false;

  bool _obscureOpen = true;
  bool _obscureConfirm = true;
  bool _obscureOwner = true;
  bool _obscureCurrent = true;
  bool _showOwnerAdvanced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final ctrl = PdfPasswordController(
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
    _clearSensitiveInputs();
    _openPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    _ownerPwdCtrl.dispose();
    _unlockPwdCtrl.dispose();
    _removeListener?.call();
    _controller?.dispose();
    super.dispose();
  }

  void _clearSensitiveInputs() {
    _openPwdCtrl.clear();
    _confirmPwdCtrl.clear();
    _ownerPwdCtrl.clear();
    _unlockPwdCtrl.clear();
  }

  String? _localizedValidationText(
    AppLocalizations l10n,
    PasswordValidationError? error,
  ) {
    if (error == null) return null;
    return switch (error) {
      PasswordValidationError.emptyPassword => l10n.passwordEmptyError,
      PasswordValidationError.passwordMismatch => l10n.passwordMismatchError,
      PasswordValidationError.invalidCurrentPassword =>
        l10n.viewerInvalidPasswordError,
    };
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
    final isLockMode = state.mode == PasswordStudioMode.lockPdf;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(l10n.passwordStudioTitle),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top Sculpted Segmented Switcher: Lock PDF (AES) | Unlock PDF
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
                        child: _PasswordModeSegment(
                          key: const ValueKey<String>('password_tab_lock'),
                          label: l10n.tabLockPdf,
                          selected: isLockMode,
                          onTap: () => ctrl.setMode(PasswordStudioMode.lockPdf),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _PasswordModeSegment(
                          key: const ValueKey<String>('password_tab_unlock'),
                          label: l10n.tabUnlockPdf,
                          selected: !isLockMode,
                          onTap: () =>
                              ctrl.setMode(PasswordStudioMode.unlockPdf),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: <Widget>[
                  if (!quota.canUseAesPasswordLock)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: const ValueKey<String>('password_pro_info_banner'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => showProUpgradePromptSheet(
                            context,
                            reason: QuotaBlockReason.passwordLockProRequired,
                          ),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: palette.crimsonSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: palette.crimson.withValues(alpha: 0.40),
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
                                        l10n.quotaPasswordProBanner,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.ctaPrimary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      l10n.upgradeToProShort,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (source == null)
                    PdfSourceSelectorCard(
                      requireUnlocked: isLockMode,
                      onDocumentSelected: ctrl.setSourceDocument,
                    )
                  else ...<Widget>[
                    // Source Document Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: palette.cardDecoration(radius: 18),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 62,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: palette.paperThumbShadow,
                            ),
                            child: PdfPageThumbnailTile(
                              filePath: source.filePath,
                              fileSizeBytes: source.fileSizeBytes,
                              isEncrypted: source.isEncrypted,
                              widthPx: 160,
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
                                  '${source.isEncrypted ? l10n.encryptedBadgeLabel : l10n.pageCountLabel(source.pageCount)}',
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
                              onPressed: state.isProcessing
                                  ? null
                                  : () async {
                                      final picked =
                                          await PdfSourceSelectorSheet.pickSingle(
                                        context: context,
                                        ref: ref,
                                        requireUnlocked: isLockMode,
                                      );
                                      if (picked != null) {
                                        ctrl.setSourceDocument(picked);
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

                    if (isLockMode) ...<Widget>[
                      TextField(
                        key: const ValueKey<String>('password_lock_open_input'),
                        controller: _openPwdCtrl,
                        obscureText: _obscureOpen,
                        onChanged: (_) => ctrl.clearValidationErrors(),
                        decoration: InputDecoration(
                          labelText: l10n.openPasswordLabel,
                          errorText: state.validationError ==
                                  PasswordValidationError.emptyPassword
                              ? _localizedValidationText(
                                  l10n,
                                  state.validationError,
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureOpen
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _obscureOpen = !_obscureOpen),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const ValueKey<String>(
                          'password_lock_confirm_input',
                        ),
                        controller: _confirmPwdCtrl,
                        obscureText: _obscureConfirm,
                        onChanged: (_) => ctrl.clearValidationErrors(),
                        decoration: InputDecoration(
                          labelText: l10n.confirmOpenPasswordLabel,
                          errorText: state.validationError ==
                                  PasswordValidationError.passwordMismatch
                              ? _localizedValidationText(
                                  l10n,
                                  state.validationError,
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: const ValueKey<String>(
                            'password_toggle_owner_button',
                          ),
                          onPressed: () => setState(
                            () => _showOwnerAdvanced = !_showOwnerAdvanced,
                          ),
                          icon: Icon(
                            _showOwnerAdvanced
                                ? Icons.expand_less
                                : Icons.expand_more,
                            size: 18,
                          ),
                          label: Text(l10n.ownerPasswordOptionalLabel),
                        ),
                      ),
                      if (_showOwnerAdvanced) ...<Widget>[
                        const SizedBox(height: 6),
                        TextField(
                          key: const ValueKey<String>(
                            'password_lock_owner_input',
                          ),
                          controller: _ownerPwdCtrl,
                          obscureText: _obscureOwner,
                          decoration: InputDecoration(
                            labelText: l10n.ownerPasswordOptionalLabel,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureOwner
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscureOwner = !_obscureOwner,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ] else ...<Widget>[
                      TextField(
                        key: const ValueKey<String>(
                          'password_unlock_current_input',
                        ),
                        controller: _unlockPwdCtrl,
                        obscureText: _obscureCurrent,
                        onChanged: (_) => ctrl.clearValidationErrors(),
                        decoration: InputDecoration(
                          labelText: l10n.currentPdfPasswordLabel,
                          errorText: _localizedValidationText(
                            l10n,
                            state.validationError,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCurrent
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscureCurrent = !_obscureCurrent,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Offline AES Security Note
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.subtleSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: palette.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.offlineAesReminder,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            if (source != null)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                  boxShadow: palette.stickyDockShadow,
                ),
                child: FilledButton.icon(
                  key: const ValueKey<String>('password_execute_cta_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.ctaPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: state.isProcessing
                      ? null
                      : () async {
                          PdfDocumentRecord? record;
                          if (isLockMode) {
                            record = await ctrl.lockPdf(
                              openPassword: _openPwdCtrl.text,
                              confirmOpenPassword: _confirmPwdCtrl.text,
                              ownerPassword: _ownerPwdCtrl.text,
                            );
                          } else {
                            record = await ctrl.unlockPdf(
                              currentPassword: _unlockPwdCtrl.text,
                            );
                          }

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
                            _clearSensitiveInputs();
                            await Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => ExportCelebrationScreen(
                                  exportedDocument: record!,
                                  operationBadgeLabel: isLockMode
                                      ? l10n.tabLockPdf
                                      : l10n.tabUnlockPdf,
                                ),
                              ),
                            );
                          }
                        },
                  icon: Icon(
                    isLockMode ? Icons.lock_outline : Icons.lock_open_outlined,
                    size: 19,
                  ),
                  label: Text(
                    isLockMode ? l10n.lockPdfCta : l10n.unlockPdfCta,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PasswordModeSegment extends StatelessWidget {
  const _PasswordModeSegment({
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
