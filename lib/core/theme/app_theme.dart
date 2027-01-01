import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Offline multi-script typography builder for `en`, `ja`, `de`, and `ar`.
abstract final class AppTypography {
  static const String latinFontFamily = 'PlusJakartaSans';
  static const String arabicFontFamily = 'IBMPlexSansArabic';
  static const String kanjiSealFontFamily = 'KanjiSealSerif';

  static const List<String> japaneseFallbacks = <String>[
    'Hiragino Sans',
    'Hiragino Kaku Gothic ProN',
    'Noto Sans CJK JP',
    'Noto Sans JP',
    'Yu Gothic UI',
    'sans-serif',
  ];

  static const List<String> koreanFallbacks = <String>[
    'Apple SD Gothic Neo',
    'Noto Sans CJK KR',
    'Noto Sans KR',
    'Malgun Gothic',
    'sans-serif',
  ];

  static const List<String> chineseFallbacks = <String>[
    'PingFang TC',
    'Heiti TC',
    'Noto Sans CJK TC',
    'Noto Sans TC',
    'PingFang SC',
    'Microsoft JhengHei',
    'sans-serif',
  ];

  static const List<String> arabicFallbacks = <String>[
    latinFontFamily,
    'sans-serif',
  ];

  static const List<String> latinFallbacks = <String>[
    arabicFontFamily,
    'Noto Sans',
    'sans-serif',
  ];

  static String primaryFamilyFor(Locale locale) {
    return locale.languageCode.toLowerCase() == 'ar'
        ? arabicFontFamily
        : latinFontFamily;
  }

  static List<String> fallbacksFor(Locale locale) {
    final code = locale.languageCode.toLowerCase();
    if (code == 'ar') return arabicFallbacks;
    if (code == 'ja') return japaneseFallbacks;
    if (code == 'ko') return koreanFallbacks;
    if (code == 'zh') return chineseFallbacks;
    return latinFallbacks;
  }

  /// Applies OpenType `tnum` (`FontFeature.tabularFigures()`) for zero-jitter
  /// file sizes, MB counters, compression percentages, page indices, and prices.
  static TextStyle tabularStyle(TextStyle base) {
    final existing = base.fontFeatures ?? const <FontFeature>[];
    const tnum = FontFeature.tabularFigures();
    if (existing.contains(tnum)) return base;
    return base.copyWith(fontFeatures: <FontFeature>[...existing, tnum]);
  }

  /// Builds a fully locale-tuned [TextTheme].
  ///
  /// For Arabic (`ar`), strictly enforces `IBMPlexSansArabic`,
  /// `letterSpacing: 0.0`, `fontStyle: FontStyle.normal`, and `height: 1.35`
  /// across every single [TextStyle] slot so connected Arabic ligatures never break.
  static TextTheme buildTextTheme(
    Locale locale,
    Brightness brightness, {
    TextTheme? base,
  }) {
    final code = locale.languageCode.toLowerCase();
    final isArabic = code == 'ar';
    final isJapanese = code == 'ja';
    final isKorean = code == 'ko';
    final isChinese = code == 'zh';
    final isCjk = isJapanese || isKorean || isChinese;
    final isDark = brightness == Brightness.dark;

    final primaryText =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimarySlate;
    final mutedText =
        isDark ? AppColors.darkMutedText : AppColors.lightMutedSlate;

    final fontFamily = primaryFamilyFor(locale);
    final fallbacks = fallbacksFor(locale);

    final headingHeight = isArabic
        ? 1.35
        : (isJapanese || isChinese)
            ? 1.34
            : isKorean
                ? 1.30
                : 1.26;
    final bodyHeight = isArabic
        ? 1.35
        : (isJapanese || isChinese)
            ? 1.44
            : isKorean
                ? 1.42
                : 1.38;

    TextStyle style({
      required double size,
      required FontWeight weight,
      required Color color,
      required bool isHeading,
      double latinLetterSpacing = 0.0,
      TextStyle? seed,
    }) {
      final effectiveWeight =
          (isCjk && isHeading && weight.value > FontWeight.w700.value)
              ? FontWeight.w700
              : weight;
      final effectiveSpacing = isArabic ? 0.0 : latinLetterSpacing;
      return (seed ?? const TextStyle()).copyWith(
        inherit: true,
        fontFamily: fontFamily,
        fontFamilyFallback: fallbacks,
        fontSize: size,
        fontWeight: effectiveWeight,
        fontStyle: FontStyle.normal,
        letterSpacing: effectiveSpacing,
        height: isHeading ? headingHeight : bodyHeight,
        color: color,
      );
    }

    return TextTheme(
      displayLarge: style(
        size: 36,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.6,
        seed: base?.displayLarge,
      ),
      displayMedium: style(
        size: 30,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.5,
        seed: base?.displayMedium,
      ),
      displaySmall: style(
        size: 26,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.4,
        seed: base?.displaySmall,
      ),
      headlineLarge: style(
        size: 24,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.35,
        seed: base?.headlineLarge,
      ),
      headlineMedium: style(
        size: 21,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.25,
        seed: base?.headlineMedium,
      ),
      headlineSmall: style(
        size: 18,
        weight: FontWeight.w600,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.15,
        seed: base?.headlineSmall,
      ),
      titleLarge: style(
        size: 18,
        weight: FontWeight.w700,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.15,
        seed: base?.titleLarge,
      ),
      titleMedium: style(
        size: 15.5,
        weight: FontWeight.w600,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: -0.05,
        seed: base?.titleMedium,
      ),
      titleSmall: style(
        size: 13.5,
        weight: FontWeight.w600,
        color: primaryText,
        isHeading: true,
        latinLetterSpacing: 0.0,
        seed: base?.titleSmall,
      ),
      bodyLarge: style(
        size: 15.5,
        weight: FontWeight.w400,
        color: primaryText,
        isHeading: false,
        latinLetterSpacing: 0.0,
        seed: base?.bodyLarge,
      ),
      bodyMedium: style(
        size: 14,
        weight: FontWeight.w400,
        color: primaryText,
        isHeading: false,
        latinLetterSpacing: 0.0,
        seed: base?.bodyMedium,
      ),
      bodySmall: style(
        size: 12.5,
        weight: FontWeight.w400,
        color: mutedText,
        isHeading: false,
        latinLetterSpacing: 0.0,
        seed: base?.bodySmall,
      ),
      labelLarge: style(
        size: 13.5,
        weight: FontWeight.w600,
        color: primaryText,
        isHeading: false,
        latinLetterSpacing: 0.05,
        seed: base?.labelLarge,
      ),
      labelMedium: style(
        size: 12,
        weight: FontWeight.w600,
        color: mutedText,
        isHeading: false,
        latinLetterSpacing: 0.08,
        seed: base?.labelMedium,
      ),
      labelSmall: style(
        size: 11,
        weight: FontWeight.w500,
        color: mutedText,
        isHeading: false,
        latinLetterSpacing: 0.1,
        seed: base?.labelSmall,
      ),
    );
  }
}

extension TabularTextStyleExtension on TextStyle {
  TextStyle get tabular => AppTypography.tabularStyle(this);
}

/// Swiss/Japanese Precision Studio light and dark [ThemeData] factory.
abstract final class AppTheme {
  static ThemeData light([Locale locale = const Locale('en')]) {
    return _build(
      locale: locale,
      brightness: Brightness.light,
      palette: StudioPalette.light,
    );
  }

  static ThemeData dark([Locale locale = const Locale('en')]) {
    return _build(
      locale: locale,
      brightness: Brightness.dark,
      palette: StudioPalette.dark,
    );
  }

  static ThemeData _build({
    required Locale locale,
    required Brightness brightness,
    required StudioPalette palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.crimson,
      onPrimary: isDark ? AppColors.darkCanvas : Colors.white,
      primaryContainer: palette.crimsonSoft,
      onPrimaryContainer: palette.textPrimary,
      secondary: palette.textPrimary,
      onSecondary: palette.surface,
      secondaryContainer: palette.subtleSurface,
      onSecondaryContainer: palette.textPrimary,
      tertiary: palette.success,
      onTertiary: Colors.white,
      tertiaryContainer: palette.successSoft,
      onTertiaryContainer: palette.textPrimary,
      error: palette.crimson,
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      onSurfaceVariant: palette.textMuted,
      outline: palette.border,
      outlineVariant: palette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      fontFamily: AppTypography.primaryFamilyFor(locale),
      extensions: <ThemeExtension<dynamic>>[palette],
    );

    // Apply locale-tuned TextTheme after ThemeData initialization so Material's
    // default englishLike letterSpacing never pollutes Arabic text styles.
    final resolvedTextTheme = AppTypography.buildTextTheme(
      locale,
      brightness,
      base: base.textTheme,
    );

    return base.copyWith(
      textTheme: resolvedTextTheme,
      primaryTextTheme: resolvedTextTheme,
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: palette.canvas,
        foregroundColor: palette.textPrimary,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: resolvedTextTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: palette.surface,
        indicatorColor: palette.crimsonSoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: palette.crimson.withValues(alpha: isDark ? 0.35 : 0.20),
          ),
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: palette.crimson, size: 23);
          }
          return IconThemeData(color: palette.textMuted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final baseLabel = resolvedTextTheme.labelMedium!;
          if (states.contains(WidgetState.selected)) {
            return baseLabel.copyWith(
              color: palette.crimson,
              fontWeight: FontWeight.w700,
            );
          }
          return baseLabel;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.ctaPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: resolvedTextTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.border),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: resolvedTextTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: palette.crimson, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: palette.surface,
        selectedColor: palette.crimsonSoft,
        side: BorderSide(color: palette.border),
        labelStyle: resolvedTextTheme.labelMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
    );
  }
}
