import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ads/ad_coordinator.dart';
import '../../../core/localization/locale_paper_defaults.dart';
import '../../../core/settings/app_preferences_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bento_tool_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../scan_to_pdf/application/scan_to_pdf_controller.dart';

/// 3-Slide Swiss/Japanese Boutique Welcome Onboarding shown on first launch
/// (and replayable anytime from Settings).
class StudioOnboardingScreen extends ConsumerStatefulWidget {
  const StudioOnboardingScreen({super.key});

  @override
  ConsumerState<StudioOnboardingScreen> createState() =>
      _StudioOnboardingScreenState();
}

class _StudioOnboardingScreenState
    extends ConsumerState<StudioOnboardingScreen> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding({bool fromPrimaryCta = false}) async {
    HapticFeedback.lightImpact();
    if (fromPrimaryCta) {
      await ref
          .read(adCoordinatorProvider)
          .showPostOnboardingTransitionInterstitialIfReady();
    } else {
      ref.read(adCoordinatorProvider).markColdStartSplashWindowClosed();
    }
    if (!mounted) return;
    await ref.read(onboardingCompletedProvider.notifier).completeOnboarding();
    ref.read(onOnboardingTransitionCompletedProvider)?.call();
  }

  Future<void> _handlePrimaryAction() async {
    if (_activeIndex < 2) {
      HapticFeedback.selectionClick();
      if (_activeIndex == 0) {
        unawaited(
          ref.read(adCoordinatorProvider).notifyOnboardingEngagementStarted(),
        );
      }
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _finishOnboarding(fromPrimaryCta: true);
  }

  String _paperLabel(AppLocalizations l10n, PdfPaperSize paper) {
    return switch (paper) {
      PdfPaperSize.a4 => l10n.paperA4,
      PdfPaperSize.usLetter => l10n.paperUsLetter,
      PdfPaperSize.fitImage => l10n.paperFitImage,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;
    final activeLocale = Localizations.localeOf(context);
    final paperOverride = ref.watch(userPaperSizeOverrideProvider);
    final effectivePaper =
        paperOverride ?? defaultPaperSizeForLocale(activeLocale);

    return Scaffold(
      key: const ValueKey<String>('studio_onboarding_screen'),
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top Precision Header: App Logo + Offline Pill + Skip Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
              child: Row(
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: palette.paperThumbShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.successSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: palette.success.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Text(
                          l10n.offlinePrivacyBadge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    flex: 0,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 136),
                      child: TextButton(
                        key: const ValueKey<String>('onboarding_skip_button'),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        onPressed: _finishOnboarding,
                        child: Text(
                          l10n.onboardingSkipButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3 Interactive Welcome Slides
            Expanded(
              child: PageView(
                key: const ValueKey<String>('onboarding_page_view'),
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _activeIndex = index);
                },
                children: <Widget>[
                  _OnboardingSlideCard(
                    primaryKind: BentoToolKind.cameraScan,
                    secondaryKind: BentoToolKind.photoToPdf,
                    accentColor: palette.crimson,
                    pillLabel: l10n.proZeroWatermarkBadge,
                    title: l10n.onboardingSlide1Title,
                    body: l10n.onboardingSlide1Body,
                  ),
                  _OnboardingSlideCard(
                    primaryKind: BentoToolKind.compressPdf,
                    secondaryKind: BentoToolKind.mergeSplit,
                    accentColor: palette.success,
                    pillLabel: '< 2.0 MB',
                    forceLtrPill: true,
                    title: l10n.onboardingSlide2Title,
                    body: l10n.onboardingSlide2Body,
                  ),
                  _OnboardingSlideCard(
                    primaryKind: BentoToolKind.hankoAndSign,
                    secondaryKind: BentoToolKind.passwordLock,
                    accentColor: AppColors.hankoVermilion,
                    pillLabel: (activeLocale.languageCode == 'ja' ||
                            activeLocale.languageCode == 'zh')
                        ? 'AES • 印'
                        : 'AES-256',
                    forceLtrPill: true,
                    title: l10n.onboardingSlide3Title,
                    body: l10n.onboardingSlide3Body,
                    footerWidget: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: palette.cardDecoration(radius: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.onboardingPaperPrompt,
                            style: textTheme.labelMedium?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'onboarding_paper_a4',
                                ),
                                label: Text(
                                  _paperLabel(l10n, PdfPaperSize.a4),
                                ),
                                selected: effectivePaper == PdfPaperSize.a4,
                                onSelected: (_) {
                                  HapticFeedback.selectionClick();
                                  persistUserPaperSizeOverride(
                                    ref,
                                    PdfPaperSize.a4,
                                  );
                                },
                              ),
                              ChoiceChip(
                                key: const ValueKey<String>(
                                  'onboarding_paper_usLetter',
                                ),
                                label: Text(
                                  _paperLabel(l10n, PdfPaperSize.usLetter),
                                ),
                                selected:
                                    effectivePaper == PdfPaperSize.usLetter,
                                onSelected: (_) {
                                  HapticFeedback.selectionClick();
                                  persistUserPaperSizeOverride(
                                    ref,
                                    PdfPaperSize.usLetter,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Indicator Dots + Primary CTA Dock
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.border)),
                boxShadow: palette.stickyDockShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (var i = 0; i < 3; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _activeIndex == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _activeIndex == i
                                ? palette.crimson
                                : palette.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: ValueKey<String>(
                      _activeIndex == 2
                          ? 'onboarding_start_button'
                          : 'onboarding_next_button',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.ctaPrimary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _handlePrimaryAction,
                    iconAlignment: IconAlignment.end,
                    icon: Icon(
                      _activeIndex == 2
                          ? Icons.check_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: _activeIndex == 2 ? 20 : 15,
                    ),
                    label: Text(
                      _activeIndex == 2
                          ? l10n.onboardingStartButton
                          : l10n.onboardingNextButton,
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

class _OnboardingSlideCard extends StatelessWidget {
  const _OnboardingSlideCard({
    required this.primaryKind,
    required this.secondaryKind,
    required this.accentColor,
    required this.pillLabel,
    required this.title,
    required this.body,
    this.forceLtrPill = false,
    this.footerWidget,
  });

  final BentoToolKind primaryKind;
  final BentoToolKind secondaryKind;
  final Color accentColor;
  final String pillLabel;
  final String title;
  final String body;
  final bool forceLtrPill;
  final Widget? footerWidget;

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: palette.cardDecoration(
              radius: 24,
              isHero: true,
              heroAccent: accentColor,
              borderColor: accentColor.withValues(alpha: 0.28),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    BentoToolIcon(kind: primaryKind, size: 68),
                    const SizedBox(width: 14),
                    BentoToolIcon(kind: secondaryKind, size: 52),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(
                      alpha: palette.isDark ? 0.20 : 0.10,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Directionality(
                    textDirection: forceLtrPill
                        ? TextDirection.ltr
                        : Directionality.of(context),
                    child: Text(
                      pillLabel,
                      textAlign: TextAlign.center,
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .tabular
                          .copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
            textAlign: TextAlign.center,
          ),
          if (footerWidget != null) ...<Widget>[
            const SizedBox(height: 20),
            footerWidget!,
          ],
        ],
      ),
    );
  }
}
