import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_legal_config.dart';
import '../../core/services/external_intent_tracker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../shared/widgets/legal_attribution_footer.dart';
import 'privacy_policy_constants.dart';

/// Offline, scrollable, platform-isolated legal viewer for both Privacy Policy
/// and Terms of Use across all 14 supported locales.
class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({
    super.key,
    required this.documentType,
  });

  final LegalDocumentType documentType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final activeLocale = Localizations.localeOf(context);
    final legal = ref.watch(appLegalIdentityProvider);

    final title = documentType == LegalDocumentType.privacyPolicy
        ? l10n.privacyPolicyTitle
        : l10n.termsOfUseTitle;

    final sections = PrivacyPolicyConstants.buildSections(
      type: documentType,
      locale: activeLocale,
      legalIdentity: legal,
    );

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: ValueKey<String>('legal_doc_list_${documentType.name}'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: <Widget>[
            // Offline Privacy Guarantee Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.successSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: palette.success.withValues(alpha: 0.30),
                ),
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
                      l10n.offlinePrivacyBadge,
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            for (var i = 0; i < sections.length; i++) ...<Widget>[
              Container(
                key: ValueKey<String>(
                  'legal_section_${documentType.name}_$i',
                ),
                padding: const EdgeInsets.all(16),
                decoration: palette.cardDecoration(radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      sections[i].heading,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sections[i].body,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .tabular
                          .copyWith(
                            color: palette.textPrimary,
                            height: 1.48,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (documentType == LegalDocumentType.privacyPolicy) ...<Widget>[
              Container(
                key: const ValueKey<String>('legal_online_privacy_url_card'),
                padding: const EdgeInsets.all(14),
                decoration: palette.cardDecoration(radius: 18),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.public_rounded,
                      size: 19,
                      color: palette.crimson,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SelectableText(
                        AppLegalConfig.privacyPolicyUrl,
                        maxLines: 2,
                        style: (textTheme.labelSmall ?? const TextStyle())
                            .copyWith(
                              color: palette.textMuted,
                              height: 1.35,
                            ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey<String>(
                        'legal_copy_privacy_url_button',
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: title,
                      onPressed: () {
                        Clipboard.setData(
                          const ClipboardData(
                            text: AppLegalConfig.privacyPolicyUrl,
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: palette.textMuted,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey<String>(
                        'legal_open_privacy_url_button',
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: title,
                      onPressed: () {
                        ref
                            .read(externalUrlLauncherProvider)(
                              AppLegalConfig.privacyPolicyUrl,
                            );
                      },
                      icon: Icon(
                        Icons.open_in_new_rounded,
                        size: 18,
                        color: palette.crimson,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 4),
            const LegalAttributionFooter(showPublisherRowOnIos: false),
          ],
        ),
      ),
    );
  }
}
