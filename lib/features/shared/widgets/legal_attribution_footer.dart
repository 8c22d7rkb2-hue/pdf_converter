import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_legal_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Strict platform-isolated legal & publisher attribution footer shared across
/// the Studio Hub and Settings screen.
///
/// - Android (`TargetPlatform.android`): renders `ArcaGames`,
///   `mohamedwooous@gmail.com`, and `© 2026 ArcaGames`.
/// - iOS (`TargetPlatform.iOS`): renders `© 2026 Hassan Attia` and hides
///   support email / Android publisher strings completely.
class LegalAttributionFooter extends ConsumerWidget {
  const LegalAttributionFooter({
    super.key,
    this.showPublisherRowOnIos = false,
  });

  final bool showPublisherRowOnIos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final legal = ref.watch(appLegalIdentityProvider);
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      key: const ValueKey<String>('legal_attribution_footer'),
      padding: const EdgeInsets.all(12),
      decoration: palette.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: palette.success,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  l10n.settingsLegalSectionTitle,
                  style: textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.settingsOfflineGuarantee,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: 8),
          if (legal.hasSupportEmail || showPublisherRowOnIos) ...<Widget>[
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: <Widget>[
                Text(
                  '${l10n.settingsPublisherLabel}: ${legal.publisherName}',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                if (legal.hasSupportEmail)
                  Text(
                    '${l10n.settingsSupportEmailLabel}: ${legal.supportEmail!}',
                    style: textTheme.labelMedium?.copyWith(
                      color: palette.textMuted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Text(
            legal.copyrightFooter,
            style: (textTheme.labelSmall ?? const TextStyle()).tabular,
          ),
        ],
      ),
    );
  }
}
