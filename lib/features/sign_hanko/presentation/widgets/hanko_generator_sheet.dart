import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/monetization/free_quota_hook.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/saved_stamps_repository.dart';
import '../../domain/hanko_seal_spec.dart';
import '../../domain/japanese_era_formatter.dart';
import '../../domain/signature_stroke_model.dart';
import '../../services/stamp_rasterizer.dart';
import 'hanko_seal_painter.dart';
import 'vector_signature_pad.dart';

/// Authentic 3-Style Japanese Electronic Seal (`電子印鑑`) Generator Sheet:
/// - `丸印` (`HankoStyle.maruin`)
/// - `日付印` (`HankoStyle.hizukein` with Gregorian & `令和` Reiwa era dates)
/// - `角印` (`HankoStyle.kakuin` with `済`, `承認`, `検収`, `秘`, `至急` presets)
///
/// Free users can customize and preview every seal style interactively; tapping
/// **Place on Page** enforces `StudioQuotaPolicy.canUseHankoSuite`.
class HankoGeneratorSheet extends ConsumerStatefulWidget {
  const HankoGeneratorSheet({
    super.key,
    this.initialDate,
    this.initialStyle = HankoStyle.maruin,
  });

  final DateTime? initialDate;
  final HankoStyle initialStyle;

  static Future<PlacedStampCreationResult?> show(
    BuildContext context, {
    DateTime? initialDate,
    HankoStyle initialStyle = HankoStyle.maruin,
  }) {
    return showModalBottomSheet<PlacedStampCreationResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => HankoGeneratorSheet(
        initialDate: initialDate,
        initialStyle: initialStyle,
      ),
    );
  }

  @override
  ConsumerState<HankoGeneratorSheet> createState() =>
      _HankoGeneratorSheetState();
}

class _HankoGeneratorSheetState extends ConsumerState<HankoGeneratorSheet> {
  late HankoSealSpec _spec;
  late final TextEditingController _maruinCtrl;
  late final TextEditingController _topBandCtrl;
  late final TextEditingController _bottomBandCtrl;
  late final TextEditingController _kakuinCtrl;

  bool _saveForFutureReuse = true;
  bool _isRasterizing = false;

  @override
  void initState() {
    super.initState();
    _spec = HankoSealSpec(
      style: widget.initialStyle,
      hizukeinDate: widget.initialDate ?? DateTime.now(),
    );
    _maruinCtrl = TextEditingController(text: _spec.maruinText);
    _topBandCtrl = TextEditingController(text: _spec.hizukeinTopText);
    _bottomBandCtrl = TextEditingController(text: _spec.hizukeinBottomText);
    _kakuinCtrl = TextEditingController(text: _spec.kakuinText);
  }

  @override
  void dispose() {
    _maruinCtrl.dispose();
    _topBandCtrl.dispose();
    _bottomBandCtrl.dispose();
    _kakuinCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _spec.hizukeinDate,
      firstDate: DateTime(1989, 1, 8),
      lastDate: DateTime(2099, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _spec = _spec.copyWith(hizukeinDate: picked));
    }
  }

  Future<void> _handlePlaceHanko() async {
    final quota = ref.read(studioQuotaPolicyProvider);
    if (!quota.canUseHankoSuite) {
      await showProUpgradePromptSheet(
        context,
        reason: QuotaBlockReason.hankoProRequired,
      );
      return;
    }

    if (_isRasterizing) return;
    setState(() => _isRasterizing = true);
    try {
      final rasterizer = ref.read(stampRasterizerProvider);
      final rasterized = await rasterizer.rasterizeHanko(_spec);

      if (_saveForFutureReuse) {
        final repo = ref.read(savedStampsRepositoryProvider);
        await repo.saveStamp(
          kind: SavedStampKind.hanko,
          label: _spec.displaySummaryLabel,
          pngBytes: rasterized.pngBytes,
          aspectRatio: 1.0,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(
          PlacedStampCreationResult(
            kind: SavedStampKind.hanko,
            label: _spec.displaySummaryLabel,
            pngBytes: rasterized.pngBytes,
            aspectRatio: 1.0,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRasterizing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final quota = ref.watch(studioQuotaPolicyProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.hankoGeneratorTitle,
                      style: textTheme.titleMedium,
                    ),
                  ),
                  if (!quota.canUseHankoSuite)
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => showProUpgradePromptSheet(
                        context,
                        reason: QuotaBlockReason.hankoProRequired,
                      ),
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
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // 3 Hanko Style Tabs
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('hanko_tab_maruin'),
                    label: Text(l10n.hankoStyleMaruin),
                    selected: _spec.style == HankoStyle.maruin,
                    onSelected: (_) => setState(
                      () => _spec = _spec.copyWith(style: HankoStyle.maruin),
                    ),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('hanko_tab_hizukein'),
                    label: Text(l10n.hankoStyleHizukein),
                    selected: _spec.style == HankoStyle.hizukein,
                    onSelected: (_) => setState(
                      () => _spec = _spec.copyWith(style: HankoStyle.hizukein),
                    ),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('hanko_tab_kakuin'),
                    label: Text(l10n.hankoStyleKakuin),
                    selected: _spec.style == HankoStyle.kakuin,
                    onSelected: (_) => setState(
                      () => _spec = _spec.copyWith(style: HankoStyle.kakuin),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Live Authentic Vermilion (#D73327) Preview Card
              Center(
                child: Container(
                  width: 148,
                  height: 148,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.border),
                  ),
                  child: CustomPaint(
                    key: const ValueKey<String>('hanko_live_preview_canvas'),
                    painter: HankoSealPainter(spec: _spec),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Style-Specific Precision Fields
              if (_spec.style == HankoStyle.maruin) ...<Widget>[
                TextField(
                  key: const ValueKey<String>('hanko_maruin_input'),
                  controller: _maruinCtrl,
                  maxLength: 4,
                  onChanged: (v) =>
                      setState(() => _spec = _spec.copyWith(maruinText: v)),
                  decoration: InputDecoration(
                    labelText: l10n.hankoTextFieldLabel,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ] else if (_spec.style == HankoStyle.hizukein) ...<Widget>[
                TextField(
                  key: const ValueKey<String>('hanko_hizukein_top_input'),
                  controller: _topBandCtrl,
                  maxLength: 12,
                  onChanged: (v) => setState(
                    () => _spec = _spec.copyWith(hizukeinTopText: v),
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.hankoTopBandLabel,
                    counterText: '',
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    ChoiceChip(
                      key: const ValueKey<String>('hanko_calendar_gregorian'),
                      label: Text(l10n.hankoCalendarGregorian),
                      selected:
                          _spec.calendarMode == HankoDateCalendarMode.gregorian,
                      onSelected: (_) => setState(
                        () => _spec = _spec.copyWith(
                          calendarMode: HankoDateCalendarMode.gregorian,
                        ),
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey<String>('hanko_calendar_reiwa'),
                      label: Text(l10n.hankoCalendarReiwa),
                      selected:
                          _spec.calendarMode == HankoDateCalendarMode.reiwa,
                      onSelected: (_) => setState(
                        () => _spec = _spec.copyWith(
                          calendarMode: HankoDateCalendarMode.reiwa,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey<String>('hanko_pick_date_button'),
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 15),
                      label: Text(
                        _spec.formattedHizukeinDate,
                        style: (textTheme.labelMedium ?? const TextStyle())
                            .tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey<String>('hanko_hizukein_bottom_input'),
                  controller: _bottomBandCtrl,
                  maxLength: 12,
                  onChanged: (v) => setState(
                    () => _spec = _spec.copyWith(hizukeinBottomText: v),
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.hankoBottomBandLabel,
                    counterText: '',
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ] else ...<Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    _buildPresetChip(
                      preset: KakuinWorkflowPreset.completed,
                      label: l10n.hankoPresetCompleted,
                    ),
                    _buildPresetChip(
                      preset: KakuinWorkflowPreset.approved,
                      label: l10n.hankoPresetApproved,
                    ),
                    _buildPresetChip(
                      preset: KakuinWorkflowPreset.inspected,
                      label: l10n.hankoPresetInspected,
                    ),
                    _buildPresetChip(
                      preset: KakuinWorkflowPreset.confidential,
                      label: l10n.hankoPresetConfidential,
                    ),
                    _buildPresetChip(
                      preset: KakuinWorkflowPreset.urgent,
                      label: l10n.hankoPresetUrgent,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey<String>('hanko_kakuin_input'),
                  controller: _kakuinCtrl,
                  maxLength: 12,
                  onChanged: (v) =>
                      setState(() => _spec = _spec.copyWith(kakuinText: v)),
                  decoration: InputDecoration(
                    labelText: l10n.hankoSquareTextLabel,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 10),

              // Mandatory Japanese Non-Cryptographic Legal Note (電子署名法)
              Container(
                key: const ValueKey<String>('hanko_legal_notice_card'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.subtleSurface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: palette.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.hankoLegalNotice,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SwitchListTile.adaptive(
                key: const ValueKey<String>('hanko_save_reuse_toggle'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l10n.saveToStampsToggle,
                  style: textTheme.bodyMedium,
                ),
                value: _saveForFutureReuse,
                onChanged: (v) => setState(() => _saveForFutureReuse = v),
              ),
              const SizedBox(height: 8),

              FilledButton.icon(
                key: const ValueKey<String>('hanko_place_on_page_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.hankoVermilion,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                onPressed: _isRasterizing ? null : _handlePlaceHanko,
                icon: Icon(
                  quota.canUseHankoSuite
                      ? Icons.verified_outlined
                      : Icons.workspace_premium_outlined,
                  size: 19,
                ),
                label: Text(
                  quota.canUseHankoSuite
                      ? l10n.placeOnDocumentButton
                      : '${l10n.placeOnDocumentButton} (${l10n.proBadgeShort})',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetChip({
    required KakuinWorkflowPreset preset,
    required String label,
  }) {
    final selected = _spec.kakuinText.trim() == preset.kanji;
    return ChoiceChip(
      key: ValueKey<String>('hanko_preset_${preset.name}'),
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        _kakuinCtrl.text = preset.kanji;
        setState(() => _spec = _spec.copyWith(kakuinText: preset.kanji));
      },
    );
  }
}
