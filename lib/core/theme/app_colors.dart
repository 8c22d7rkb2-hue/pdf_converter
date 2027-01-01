import 'package:material_ui/material_ui.dart';

/// Swiss/Japanese Precision Studio color & optical elevation tokens.
abstract final class AppColors {
  // Light Theme Tokens
  static const Color lightCanvas = Color(0xFFF8F9FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSubtleSurface = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightCrimson = Color(0xFFDC2626);
  static const Color lightCrimsonDeep = Color(0xFFB91C1C);
  static const Color lightCrimsonSoft = Color(0xFFFEE2E2);
  static const Color lightPrimarySlate = Color(0xFF1E293B);
  static const Color lightMutedSlate = Color(0xFF64748B);
  static const Color lightSuccess = Color(0xFF059669);
  static const Color lightSuccessSoft = Color(0xFFD1FAE5);

  // Dark Theme Tokens
  static const Color darkCanvas = Color(0xFF0F1115);
  static const Color darkSurface = Color(0xFF181B22);
  static const Color darkSubtleSurface = Color(0xFF1F242E);
  static const Color darkBorder = Color(0xFF262B36);
  static const Color darkCrimson = Color(0xFFF87171);
  static const Color darkCrimsonDeep = Color(0xFFEF4444);
  static const Color darkCrimsonSoft = Color(0xFF3B181B);
  static const Color darkPrimaryText = Color(0xFFF1F5F9);
  static const Color darkMutedText = Color(0xFF94A3B8);
  static const Color darkSuccess = Color(0xFF34D399);
  static const Color darkSuccessSoft = Color(0xFF0E3428);

  // Authentic Japanese Hanko Vermilion (朱色)
  static const Color hankoVermilion = Color(0xFFD73327);
  static const Color hankoVermilionSoftLight = Color(0xFFFCE8E6);
  static const Color hankoVermilionSoftDark = Color(0xFF3A1B19);

  // Accent Duo-Tone Tokens for Bento Tool Categorization
  static const Color indigoInkLight = Color(0xFF2563EB);
  static const Color indigoInkDark = Color(0xFF60A5FA);
  static const Color amberSealLight = Color(0xFFD97706);
  static const Color amberSealDark = Color(0xFFFBBF24);
}

/// Theme extension providing Swiss/Japanese Bento surface, border, seal,
/// multi-layer soft shadows, and subtle surface sheen gradients.
@immutable
class StudioPalette extends ThemeExtension<StudioPalette> {
  const StudioPalette({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.subtleSurface,
    required this.border,
    required this.crimson,
    required this.crimsonSoft,
    required this.textPrimary,
    required this.textMuted,
    required this.success,
    required this.successSoft,
    required this.hankoVermilion,
    required this.hankoVermilionSoft,
    required this.indigoAccent,
    required this.amberAccent,
  });

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color subtleSurface;
  final Color border;
  final Color crimson;
  final Color crimsonSoft;
  final Color textPrimary;
  final Color textMuted;
  final Color success;
  final Color successSoft;
  final Color hankoVermilion;
  final Color hankoVermilionSoft;
  final Color indigoAccent;
  final Color amberAccent;

  /// Rich, authoritative crimson fill (`#DC2626`) for primary CTA buttons so
  /// `#FFFFFF` button text achieves high WCAG AA contrast (>4.8:1) in both
  /// Light Mode and Dark Mode without pastel wash-out.
  Color get ctaPrimary => AppColors.lightCrimson;

  static const StudioPalette light = StudioPalette(
    isDark: false,
    canvas: AppColors.lightCanvas,
    surface: AppColors.lightSurface,
    subtleSurface: AppColors.lightSubtleSurface,
    border: AppColors.lightBorder,
    crimson: AppColors.lightCrimson,
    crimsonSoft: AppColors.lightCrimsonSoft,
    textPrimary: AppColors.lightPrimarySlate,
    textMuted: AppColors.lightMutedSlate,
    success: AppColors.lightSuccess,
    successSoft: AppColors.lightSuccessSoft,
    hankoVermilion: AppColors.hankoVermilion,
    hankoVermilionSoft: AppColors.hankoVermilionSoftLight,
    indigoAccent: AppColors.indigoInkLight,
    amberAccent: AppColors.amberSealLight,
  );

  static const StudioPalette dark = StudioPalette(
    isDark: true,
    canvas: AppColors.darkCanvas,
    surface: AppColors.darkSurface,
    subtleSurface: AppColors.darkSubtleSurface,
    border: AppColors.darkBorder,
    crimson: AppColors.darkCrimson,
    crimsonSoft: AppColors.darkCrimsonSoft,
    textPrimary: AppColors.darkPrimaryText,
    textMuted: AppColors.darkMutedText,
    success: AppColors.darkSuccess,
    successSoft: AppColors.darkSuccessSoft,
    hankoVermilion: AppColors.hankoVermilion,
    hankoVermilionSoft: AppColors.hankoVermilionSoftDark,
    indigoAccent: AppColors.indigoInkDark,
    amberAccent: AppColors.amberSealDark,
  );

  /// Multi-layer soft optical shadow for standard Bento cards, document rows,
  /// and configuration panels.
  List<BoxShadow> get cardShadow => isDark
      ? const <BoxShadow>[
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x0B0F172A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ];

  /// Elevated tactile shadow for Hero Bento cards, Vault Gate, and Celebration cards.
  List<BoxShadow> get heroShadow => isDark
      ? const <BoxShadow>[
          BoxShadow(
            color: Color(0x47000000),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ];

  /// Upward separation shadow for sticky bottom docks and NavigationBar.
  List<BoxShadow> get stickyDockShadow => isDark
      ? const <BoxShadow>[
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C0F172A),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ];

  /// Crisp miniature paper shadow so white PDF thumbnails stand out against white cards.
  List<BoxShadow> get paperThumbShadow => isDark
      ? const <BoxShadow>[
          BoxShadow(
            color: Color(0x45000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ];

  /// Subtle top-start sheen gradient tinted by [accent] for Hero cards.
  LinearGradient heroSurfaceGradient(Color accent) {
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: <Color>[
        Color.alphaBlend(
          accent.withValues(alpha: isDark ? 0.11 : 0.055),
          surface,
        ),
        surface,
      ],
      stops: const <double>[0.0, 0.72],
    );
  }

  /// Standard sculpted Bento card decoration with soft shadow and crisp 1px border.
  BoxDecoration cardDecoration({
    double radius = 18,
    Color? borderColor,
    Color? fillColor,
    bool isHero = false,
    Color? heroAccent,
  }) {
    return BoxDecoration(
      color: (isHero && heroAccent != null) ? null : (fillColor ?? surface),
      gradient: (isHero && heroAccent != null)
          ? heroSurfaceGradient(heroAccent)
          : null,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? border),
      boxShadow: isHero ? heroShadow : cardShadow,
    );
  }

  @override
  StudioPalette copyWith({
    bool? isDark,
    Color? canvas,
    Color? surface,
    Color? subtleSurface,
    Color? border,
    Color? crimson,
    Color? crimsonSoft,
    Color? textPrimary,
    Color? textMuted,
    Color? success,
    Color? successSoft,
    Color? hankoVermilion,
    Color? hankoVermilionSoft,
    Color? indigoAccent,
    Color? amberAccent,
  }) {
    return StudioPalette(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      border: border ?? this.border,
      crimson: crimson ?? this.crimson,
      crimsonSoft: crimsonSoft ?? this.crimsonSoft,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      hankoVermilion: hankoVermilion ?? this.hankoVermilion,
      hankoVermilionSoft: hankoVermilionSoft ?? this.hankoVermilionSoft,
      indigoAccent: indigoAccent ?? this.indigoAccent,
      amberAccent: amberAccent ?? this.amberAccent,
    );
  }

  @override
  StudioPalette lerp(ThemeExtension<StudioPalette>? other, double t) {
    if (other is! StudioPalette) return this;
    return StudioPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      crimsonSoft: Color.lerp(crimsonSoft, other.crimsonSoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      hankoVermilion: Color.lerp(hankoVermilion, other.hankoVermilion, t)!,
      hankoVermilionSoft:
          Color.lerp(hankoVermilionSoft, other.hankoVermilionSoft, t)!,
      indigoAccent: Color.lerp(indigoAccent, other.indigoAccent, t)!,
      amberAccent: Color.lerp(amberAccent, other.amberAccent, t)!,
    );
  }
}

extension StudioPaletteContext on BuildContext {
  StudioPalette get studioPalette =>
      Theme.of(this).extension<StudioPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? StudioPalette.dark
          : StudioPalette.light);
}
