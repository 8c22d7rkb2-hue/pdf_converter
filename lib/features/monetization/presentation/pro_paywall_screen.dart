import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/monetization/free_quota_hook.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../legal/legal_document_screen.dart';
import '../../legal/privacy_policy_constants.dart';
import '../../shared/widgets/legal_attribution_footer.dart';
import '../application/pro_entitlement_controller.dart';
import '../domain/pro_product_catalog.dart';

/// Boutique Swiss/Japanese Precision Studio Pro Paywall Screen (Apple 3.1.2 &
/// Google Play Billing compliant, responsive down to 320px–360px across all 14 locales).
class ProPaywallScreen extends ConsumerWidget {
  const ProPaywallScreen({
    super.key,
    this.triggerReason,
  });

  final QuotaBlockReason? triggerReason;

  String _planTitle(AppLocalizations l10n, ProPlanKind kind) {
    return switch (kind) {
      ProPlanKind.yearly => l10n.proPlanYearlyTitle,
      ProPlanKind.lifetime => l10n.proPlanLifetimeTitle,
      ProPlanKind.monthly => l10n.proPlanMonthlyTitle,
    };
  }

  String _planSubtitle(AppLocalizations l10n, ProPlanKind kind) {
    return switch (kind) {
      ProPlanKind.yearly => l10n.proYearlySubtitle,
      ProPlanKind.lifetime => l10n.proLifetimeSubtitle,
      ProPlanKind.monthly => l10n.proMonthlySubtitle,
    };
  }

  String _formattedPriceWithCadence(
    AppLocalizations l10n,
    ProPlanOffer offer,
  ) {
    return switch (offer.kind) {
      ProPlanKind.yearly => l10n.proPeriodPerYear(offer.displayPrice),
      ProPlanKind.monthly => l10n.proPeriodPerMonth(offer.displayPrice),
      ProPlanKind.lifetime => offer.displayPrice,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(proEntitlementControllerProvider);
    final ctrl = ref.read(proEntitlementControllerProvider.notifier);

    ref.listen<ProEntitlementState>(proEntitlementControllerProvider, (
      prev,
      next,
    ) {
      if (next.feedback != BillingUiFeedback.none &&
          next.feedback != prev?.feedback) {
        final message = switch (next.feedback) {
          BillingUiFeedback.restoredSuccess => l10n.proPurchaseRestoredToast,
          BillingUiFeedback.restoreFoundNothing =>
            l10n.proNoPurchasesFoundToast,
          BillingUiFeedback.purchaseError => l10n.proPurchaseErrorToast,
          BillingUiFeedback.none => '',
        };
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(message),
            ),
          );
        }
        ctrl.clearFeedback();
      }
    });

    final benefits = <({IconData icon, String label})>[
      (
        icon: Icons.all_inclusive_rounded,
        label: l10n.proBenefitUnlimitedPages,
      ),
      (
        icon: Icons.compress_rounded,
        label: l10n.proBenefitPortalCompression,
      ),
      (
        icon: Icons.verified_outlined,
        label: l10n.proBenefitHankoSuite,
      ),
      (
        icon: Icons.enhanced_encryption_outlined,
        label: l10n.proBenefitAesPassword,
      ),
      (
        icon: Icons.shield_outlined,
        label: l10n.proBenefitPrivateVault,
      ),
      (
        icon: Icons.block_rounded,
        label: l10n.proBenefitAdFree,
      ),
    ];

    final selectedOffer = state.selectedOffer;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              key: const ValueKey<String>('pro_upgrade_prompt_sheet'),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: palette.crimsonSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.proBadgeShort,
                style: textTheme.labelSmall?.copyWith(
                  color: palette.crimson,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            key: const ValueKey<String>('pro_upgrade_dismiss_button'),
            tooltip: l10n.celebrationDoneCta,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          key: const ValueKey<String>('pro_paywall_scroll_view'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Contextual Trigger Banner (when opened from a specific Pro tool gate)
            if (triggerReason != null && !state.isProUnlocked) ...<Widget>[
              Container(
                key: const ValueKey<String>('paywall_trigger_reason_banner'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.crimsonSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.crimson.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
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
                        localizedQuotaBlockMessage(l10n, triggerReason!),
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Hero Value Proposition Card
            Container(
              padding: const EdgeInsets.all(15),
              decoration: palette.cardDecoration(
                radius: 20,
                isHero: true,
                heroAccent: palette.crimson,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.successSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.proZeroWatermarkBadge,
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.proTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.proSubtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textMuted,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final benefit in benefits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.crimsonSoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              benefit.icon,
                              size: 13,
                              color: palette.crimson,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              benefit.label,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (state.isProUnlocked) ...<Widget>[
              Container(
                key: const ValueKey<String>('paywall_pro_unlocked_banner'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.successSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.success.withValues(alpha: 0.40),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.verified_rounded,
                      color: palette.success,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.proActiveBadge,
                            style: textTheme.titleMedium?.copyWith(
                              color: palette.success,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.proActiveSubtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...<Widget>[
              // 3 Selectable Plan Cards (Yearly, Lifetime, Monthly)
              for (final offer in state.offers) ...<Widget>[
                _ProPlanSelectableCard(
                  key: ValueKey<String>('paywall_plan_${offer.productId}'),
                  title: _planTitle(l10n, offer.kind),
                  subtitle: _planSubtitle(l10n, offer.kind),
                  priceLabel: _formattedPriceWithCadence(l10n, offer),
                  badgeLabel: offer.isBestValue
                      ? l10n.proBestValueBadge
                      : (!offer.isSubscription
                          ? l10n.proPlanLifetimeLabel
                          : null),
                  isBestValue: offer.isBestValue,
                  isSelected: offer.productId == state.selectedProductId,
                  onTap: state.isProcessing
                      ? null
                      : () => ctrl.selectPlan(offer.productId),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 6),

              // Primary Crimson Purchase CTA
              FilledButton(
                key: const ValueKey<String>('paywall_purchase_cta_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.ctaPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: state.isProcessing
                    ? null
                    : () async {
                        await ctrl.purchaseSelectedPlan();
                      },
                child: state.isProcessing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              l10n.proProcessingLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        l10n.proContinueWithPlanCta(
                          _formattedPriceWithCadence(l10n, selectedOffer),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                        ).tabular,
                      ),
              ),
            ],
            const SizedBox(height: 12),

            // Mandatory Restore Purchases Button
            Center(
              child: TextButton.icon(
                key: const ValueKey<String>('paywall_restore_purchases_button'),
                onPressed: state.isProcessing
                    ? null
                    : () async {
                        await ctrl.restorePurchases();
                      },
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: Text(l10n.restorePurchases),
              ),
            ),
            const SizedBox(height: 10),

            // Mandatory Apple 3.1.2 & Play Billing Auto-Renewal Disclosure
            Text(
              l10n.proApple312ComplianceNotice,
              key: const ValueKey<String>('paywall_apple_312_disclosure'),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: palette.textMuted,
                height: 1.45,
                fontSize: 11.5,
              ),
            ),
            const SizedBox(height: 12),

            // Direct Offline Privacy Policy & Terms of Use Links
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: <Widget>[
                TextButton(
                  key: const ValueKey<String>('paywall_privacy_policy_link'),
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          documentType: LegalDocumentType.privacyPolicy,
                        ),
                      ),
                    );
                  },
                  child: Text(l10n.privacyPolicyTitle),
                ),
                TextButton(
                  key: const ValueKey<String>('paywall_terms_of_use_link'),
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          documentType: LegalDocumentType.termsOfUse,
                        ),
                      ),
                    );
                  },
                  child: Text(l10n.termsOfUseTitle),
                ),
              ],
            ),
            const SizedBox(height: 8),

              // Strict Platform-Isolated Legal & Copyright Footer
              const LegalAttributionFooter(showPublisherRowOnIos: false),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProPlanSelectableCard extends StatelessWidget {
  const _ProPlanSelectableCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.isBestValue,
    required this.isSelected,
    this.badgeLabel,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String priceLabel;
  final String? badgeLabel;
  final bool isBestValue;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? palette.crimsonSoft : palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? palette.crimson : palette.border,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: palette.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                size: 20,
                color: isSelected ? palette.crimson : palette.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (badgeLabel != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isBestValue
                                ? palette.crimson
                                : palette.subtleSurface,
                            borderRadius: BorderRadius.circular(999),
                            border: isBestValue
                                ? null
                                : Border.all(color: palette.border),
                          ),
                          child: Text(
                            badgeLabel!,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isBestValue
                                  ? Colors.white
                                  : palette.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    priceLabel,
                    style: (textTheme.titleMedium ?? const TextStyle())
                        .tabular
                        .copyWith(
                          color: isSelected
                              ? palette.crimson
                              : palette.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
