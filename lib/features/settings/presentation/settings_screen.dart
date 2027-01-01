import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/ads/ad_coordinator.dart';
import '../../../core/localization/locale_paper_defaults.dart';
import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/settings/app_preferences_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../legal/legal_document_screen.dart';
import '../../legal/privacy_policy_constants.dart';
import '../../monetization/application/pro_entitlement_controller.dart';
import '../../monetization/presentation/pro_paywall_screen.dart';
import '../../scan_to_pdf/application/scan_to_pdf_controller.dart';
import '../../shared/widgets/legal_attribution_footer.dart';

/// Tab 3 — Studio Settings (Theme Mode, 4 Core Locales, Default Paper Format,
/// and strict `AppLegalConfig` Legal & Publisher Footer).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _paperLabel(AppLocalizations l10n, PdfPaperSize paper) {
    return switch (paper) {
      PdfPaperSize.a4 => l10n.paperA4,
      PdfPaperSize.usLetter => l10n.paperUsLetter,
      PdfPaperSize.fitImage => l10n.paperFitImage,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final activeLocale = Localizations.localeOf(context);
    final themeMode = ref.watch(appThemeModeProvider);
    final paperOverride = ref.watch(userPaperSizeOverrideProvider);
    final autoPaper = defaultPaperSizeForLocale(activeLocale);
    final isProUnlocked = ref.watch(proEntitlementStateProvider);
    final proState = ref.watch(proEntitlementControllerProvider);
    final adCoordinator = ref.watch(adCoordinatorProvider);

    return SingleChildScrollView(
      key: const ValueKey<String>('settings_list_view'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.navSettings, style: textTheme.headlineMedium),
        const SizedBox(height: 16),

        // Pro Studio Membership & Restore Purchases Card
        Container(
          key: const ValueKey<String>('settings_pro_membership_card'),
          padding: const EdgeInsets.all(16),
          decoration: palette.cardDecoration(
            radius: 18,
            isHero: true,
            heroAccent: isProUnlocked ? palette.success : palette.crimson,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isProUnlocked
                          ? palette.successSoft
                          : palette.crimsonSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isProUnlocked
                          ? Icons.verified_rounded
                          : Icons.workspace_premium_outlined,
                      size: 19,
                      color: isProUnlocked ? palette.success : palette.crimson,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isProUnlocked ? l10n.proActiveBadge : l10n.proTitle,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isProUnlocked
                    ? l10n.proActiveSubtitle
                    : l10n.proSettingsUpgradeSubtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textMuted,
                ),
              ),
              if (!isProUnlocked) ...<Widget>[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      key: const ValueKey<String>(
                        'settings_open_paywall_button',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.ctaPrimary,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            fullscreenDialog: true,
                            builder: (_) => const ProPaywallScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.workspace_premium_outlined,
                        size: 17,
                      ),
                      label: Text(l10n.upgradeToProShort),
                    ),
                    TextButton.icon(
                      key: const ValueKey<String>(
                        'settings_restore_purchases_button',
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: proState.isProcessing
                          ? null
                          : () {
                              ref
                                  .read(
                                    proEntitlementControllerProvider.notifier,
                                  )
                                  .restorePurchases();
                            },
                      icon: const Icon(Icons.restore_rounded, size: 17),
                      label: Text(l10n.restorePurchases),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Appearance & 14-Locale Language Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: palette.cardDecoration(radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.crimsonSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.palette_outlined,
                      size: 17,
                      color: palette.crimson,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.settingsAppearanceSection,
                      style: textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('theme_mode_system'),
                    label: Text(l10n.themeSystemLabel),
                    selected: themeMode == ThemeMode.system,
                    onSelected: (_) {
                      ref
                          .read(appThemeModeProvider.notifier)
                          .setThemeMode(ThemeMode.system);
                    },
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('theme_mode_light'),
                    label: Text(l10n.themeLightLabel),
                    selected: themeMode == ThemeMode.light,
                    onSelected: (_) {
                      ref
                          .read(appThemeModeProvider.notifier)
                          .setThemeMode(ThemeMode.light);
                    },
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('theme_mode_dark'),
                    label: Text(l10n.themeDarkLabel),
                    selected: themeMode == ThemeMode.dark,
                    onSelected: (_) {
                      ref
                          .read(appThemeModeProvider.notifier)
                          .setThemeMode(ThemeMode.dark);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(color: palette.border, height: 1),
              const SizedBox(height: 12),
              Text(l10n.languageSelectorLabel, style: textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final entry in _supportedLocaleChoices)
                    ChoiceChip(
                      key: ValueKey<String>(
                        'settings_locale_${entry.locale.languageCode}',
                      ),
                      label: Text(entry.displayName),
                      selected: activeLocale.languageCode.toLowerCase() ==
                          entry.locale.languageCode,
                      onSelected: (_) {
                        ref
                            .read(appLocaleProvider.notifier)
                            .setLocale(entry.locale);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Smart Default Paper Size Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: palette.cardDecoration(radius: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.subtleSurface,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      size: 17,
                      color: palette.indigoAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.settingsPaperSection,
                      style: textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(l10n.settingsPaperAutoNote, style: textTheme.bodySmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('settings_paper_auto'),
                    label: Text(
                      l10n.settingsUseLocaleDefault(
                        _paperLabel(l10n, autoPaper),
                      ),
                    ),
                    selected: paperOverride == null,
                    onSelected: (_) => persistUserPaperSizeOverride(ref, null),
                  ),
                  for (final paper in PdfPaperSize.values)
                    ChoiceChip(
                      key: ValueKey<String>('settings_paper_${paper.wireKey}'),
                      label: Text(_paperLabel(l10n, paper)),
                      selected: paperOverride == paper,
                      onSelected: (_) =>
                          persistUserPaperSizeOverride(ref, paper),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Replay Welcome Tour Button
        OutlinedButton.icon(
          key: const ValueKey<String>('settings_replay_onboarding_button'),
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.textPrimary,
            backgroundColor: palette.surface,
            side: BorderSide(color: palette.border),
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: () {
            ref
                .read(onboardingCompletedProvider.notifier)
                .resetOnboarding();
          },
          icon: Icon(
            Icons.auto_awesome_outlined,
            size: 18,
            color: palette.crimson,
          ),
          label: Text(l10n.settingsReplayOnboardingButton),
        ),
        const SizedBox(height: 16),

        // Offline Privacy Policy & Terms of Use Card
        Container(
          decoration: palette.cardDecoration(radius: 18),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                ListTile(
                  key: const ValueKey<String>('settings_privacy_policy_tile'),
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: palette.crimson,
                    size: 20,
                  ),
                  title: Text(
                    l10n.privacyPolicyTitle,
                    style: textTheme.titleSmall,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textMuted,
                  ),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          documentType: LegalDocumentType.privacyPolicy,
                        ),
                      ),
                    );
                  },
                ),
                Divider(color: palette.border, height: 1),
                ListTile(
                  key: const ValueKey<String>('settings_terms_of_use_tile'),
                  leading: Icon(
                    Icons.gavel_outlined,
                    color: palette.indigoAccent,
                    size: 20,
                  ),
                  title: Text(
                    l10n.termsOfUseTitle,
                    style: textTheme.titleSmall,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textMuted,
                  ),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          documentType: LegalDocumentType.termsOfUse,
                        ),
                      ),
                    );
                  },
                ),
                ListenableBuilder(
                  listenable: adCoordinator,
                  builder: (context, _) {
                    if (isProUnlocked ||
                        !adCoordinator.isPrivacyOptionsRequired) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Divider(color: palette.border, height: 1),
                        ListTile(
                          key: const ValueKey<String>(
                            'settings_privacy_options_tile',
                          ),
                          leading: Icon(
                            Icons.tune_rounded,
                            color: palette.success,
                            size: 20,
                          ),
                          title: Text(
                            'Privacy Options',
                            style: textTheme.titleSmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: palette.textMuted,
                          ),
                          onTap: adCoordinator.openPrivacyOptionsForm,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

          // Strict Platform-Isolated Legal & Publisher Attribution Footer
          const LegalAttributionFooter(showPublisherRowOnIos: false),
        ],
      ),
    );
  }
}

class _LocaleChoice {
  const _LocaleChoice(this.locale, this.displayName);
  final Locale locale;
  final String displayName;
}

const List<_LocaleChoice> _supportedLocaleChoices = <_LocaleChoice>[
  _LocaleChoice(Locale('en'), 'English'),
  _LocaleChoice(Locale('ja'), '日本語'),
  _LocaleChoice(Locale('de'), 'Deutsch'),
  _LocaleChoice(Locale('ar'), 'العربية'),
  _LocaleChoice(Locale('es'), 'Español'),
  _LocaleChoice(Locale('fr'), 'Français'),
  _LocaleChoice(Locale('pt'), 'Português'),
  _LocaleChoice(Locale('ko'), '한국어'),
  _LocaleChoice(Locale('it'), 'Italiano'),
  _LocaleChoice(Locale('zh'), '繁體中文'),
  _LocaleChoice(Locale('tr'), 'Türkçe'),
  _LocaleChoice(Locale('nl'), 'Nederlands'),
  _LocaleChoice(Locale('id'), 'Bahasa Indonesia'),
  _LocaleChoice(Locale('pl'), 'Polski'),
];
