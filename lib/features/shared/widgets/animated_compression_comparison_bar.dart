import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// Boutique animated `Before → After (Saved X%!)` visual comparison bar
/// shared by `PdfCompressorScreen` and `ExportCelebrationScreen`.
///
/// Uses a finite 650ms `TweenAnimationBuilder` (never an infinite animation)
/// and strict `FontFeature.tabularFigures()` metrics.
class AnimatedCompressionComparisonBar extends StatelessWidget {
  const AnimatedCompressionComparisonBar({
    super.key,
    required this.beforeBytes,
    required this.afterBytes,
  });

  static const int twoMegabytesBytes = 2 * 1024 * 1024;

  final int beforeBytes;
  final int afterBytes;

  /// Formats bytes to 1-decimal MB/KB (e.g. `15,518,925` -> `14.8 MB`,
  /// `1,468,006` -> `1.4 MB`).
  static String formatCompactDecimalBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024.0;
    if (kb < 1024.0) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024.0;
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    final safeBefore = beforeBytes > 0 ? beforeBytes : 1;
    final clampedAfter = afterBytes.clamp(0, safeBefore);
    final savedBytes = safeBefore - clampedAfter;
    final savedPct = (savedBytes / safeBefore) * 100.0;
    final targetRatio = (clampedAfter / safeBefore).clamp(0.04, 1.0);
    final isUnder2Mb = afterBytes > 0 && afterBytes < twoMegabytesBytes;

    final beforeText = formatCompactDecimalBytes(beforeBytes);
    final afterText = formatCompactDecimalBytes(afterBytes);
    final pctText = savedPct.toStringAsFixed(1);
    final labelColWidth =
        MediaQuery.textScalerOf(context).scale(58.0).clamp(62.0, 102.0);

    return Container(
      key: const ValueKey<String>('animated_compression_comparison_bar'),
      padding: const EdgeInsets.all(15),
      decoration: palette.cardDecoration(
        radius: 18,
        borderColor: palette.success.withValues(alpha: 0.36),
        isHero: true,
        heroAccent: palette.success,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, animValue, _) {
          final animatedRatio =
              1.0 - ((1.0 - targetRatio) * animValue).clamp(0.0, 0.96);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.compressionComparisonHeadline(
                  beforeText,
                  afterText,
                  pctText,
                ),
                style: (textTheme.titleSmall ?? const TextStyle())
                    .tabular
                    .copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),

              // Original Track (100%)
              Row(
                children: <Widget>[
                  SizedBox(
                    width: labelColWidth,
                    child: Text(
                      l10n.compressionBeforeLabel,
                      style: textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: palette.subtleSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.border),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    beforeText,
                    style: (textTheme.labelSmall ?? const TextStyle()).tabular,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Compressed Emerald Track (Animated Ratio)
              Row(
                children: <Widget>[
                  SizedBox(
                    width: labelColWidth,
                    child: Text(
                      l10n.compressionAfterLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.success,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final barWidth =
                            (constraints.maxWidth * animatedRatio)
                                .clamp(8.0, constraints.maxWidth);
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            width: barWidth,
                            height: 10,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  palette.success.withValues(alpha: 0.85),
                                  palette.success,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    afterText,
                    style: (textTheme.labelSmall ?? const TextStyle())
                        .tabular
                        .copyWith(
                          color: palette.success,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),

              if (isUnder2Mb) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey<String>('portal_under_2mb_badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.successSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: palette.success.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: palette.success,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          l10n.portalReadyUnder2MbBadge,
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .tabular
                              .copyWith(
                                color: palette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
