import 'package:flutter/material.dart';

/// Raw colour tokens. Hex values live ONLY in this file (DESIGN.md §2).
///
/// Official AutoTeil palette — "German Racing × Premium Luxury".
abstract final class AppPalette {
  // Brand palette.
  static const graphiteBlack = Color(0xFF111315); // Primary brand colour
  static const racingRed = Color(0xFFD71920); // Primary accent
  static const hotPink = Color(0xFFFF2D8D); // Secondary accent (gradient start)
  static const hotPinkDeep = Color(
    0xFFD41475,
  ); // Secondary accent (gradient end)
  static const offWhite = Color(0xFFF2F2F0); // Brand off-white
  static const lightCanvas = Color(0xFFF8F7FA); // Light-mode background
  static const darkGraphite = Color(0xFF25292E); // Dark surfaces/cards
  static const metallicSilver = Color(0xFFA7ADB4); // Borders, secondary
  static const white = Color(0xFFFFFFFF);

  // Semantic palette (brand values).
  static const success = Color(0xFF16A36A);
  static const warning = Color(0xFFE6A23C);
  static const error = racingRed;
  static const info = Color(0xFF3478C7);

  // Light mode — neutrals and text-safe semantic variants. The brand
  // success/warning values fall below 4.5:1 on white, so light mode uses
  // darker shades of the same hues for text and badges.
  static const lightSurfaceNested = Color(0xFFEBEBE8);
  static const lightBorder = Color(0xFFDCDEE0);
  static const lightTextSecondary = Color(0xFF5F6670);
  static const lightSuccess = Color(0xFF0F7A4F);
  static const lightWarning = Color(0xFF9A5B0A);

  // Dark mode — neutrals and text-safe variants. Racing Red reads at only
  // ~2.8:1 as text on Dark Graphite, so red text/icons and error text use a
  // lighter red; red fills (buttons) keep the exact brand value.
  static const darkSurfaceNested = Color(0xFF1B1E22);
  static const darkBorder = Color(0xFF363B41);
  static const darkRedForeground = Color(0xFFFF5A5F);
  static const darkInfo = Color(0xFF5B9BE0);

  // Hot Pink is only 3.5:1 under white text, so gradients that carry text
  // (button fills, wordmark on light) end on Hot Pink Deep, which keeps
  // 5.0:1. Purely decorative gradients may use both pinks.

  // Subtle glassmorphism (DESIGN.md §2.2): translucent surfaces, hairline
  // borders, soft shadows and a faint ambient glow behind page content.
  // Light mode is the same glass adapted to a bright canvas: frosted white
  // (denser than dark's 30% so cards stay distinct from the off-white
  // canvas) and a pink-tinted shadow, so the shadow that shows through a
  // translucent card reads as a soft glow instead of grey.
  static const lightGlassSurface = Color(0xB3FFFFFF); // white, 70%
  static const lightGlassBorder = Color(0xCCDCDEE0); // lightBorder, 80%
  static const lightGlassShadow = Color(0x1FD41475); // hotPinkDeep, 12%
  static const darkGlassSurface = Color(0x4D25292E); // darkGraphite, 30%
  static const darkGlassBorder = Color(0x1FFFFFFF); // white, 12%
  static const darkGlassShadow = Color(0x66000000); // black, 40%
  // Light mode carries more hot pink than dark: a brighter canvas needs
  // stronger tints for the pink gradients to read.
  static const lightGlassEdgeHighlight = Color(0x73FF2D8D); // hotPink, 45%
  static const lightGlassSheen = Color(0x17FF2D8D); // hotPink, 9%
  static const lightAmbientGlow = Color(0x2EFF2D8D); // hotPink, 18%
  static const lightAmbientGlowPink = Color(0x1FD41475); // hotPinkDeep, 12%
  static const darkGlassEdgeHighlight = Color(0x59FF2D8D); // hotPink, 35%
  static const darkGlassSheen = Color(0x0DFF2D8D); // hotPink, 5%
  static const darkAmbientGlow = Color(0x24FF2D8D); // hotPink, 14%
  static const darkAmbientGlowRed = Color(0x12D71920); // racingRed, 7%
  static const lightActiveIndicator = Color(0x24D41475); // hotPinkDeep, 14%
  static const darkActiveIndicator = Color(0x33FF2D8D); // hotPink, 20%

  // Chart series (dashboard gross sales vs gross profit). Validated per mode
  // against the pink series for colour-vision deficiency (OKLab ΔE ≥ 8
  // under deutan, protan and tritan simulation) and ≥ 3:1 against the card
  // surface. The neutral is quieter than the pink so sales stay the lead.
  static const lightChartNeutral = Color(0xFF3F454C);
  static const darkChartNeutral = Color(0xFF7A8088);

  static const productImageBackground = white; // bg.product.image

  // Loading screen alloy wheel (DESIGN.md §2.2). Drawn in code (no image
  // asset); identical in light and dark, only the glow strength changes.
  static const wheelTire = Color(0xFF16181B);
  static const wheelTread = Color(0xFF2B3036);
  static const wheelRimLight = Color(0xFFE6E8EB);
  static const wheelRim = metallicSilver;
  static const wheelRimShade = Color(0xFF6B727B);
  static const wheelBarrel = Color(0xFF0B0C0E);
  static const wheelRotor = Color(0xFF50565E);
  static const wheelCaliper = hotPinkDeep;
  static const wheelSpecular = Color(0x59FFFFFF); // white, 35%
  static const lightWheelGlow = Color(0x47D41475); // hotPinkDeep, 28%
  static const darkWheelGlow = Color(0x66D41475); // hotPinkDeep, 40%

  // Vivid icon gradients (DESIGN.md §2.6), same in light and dark. Hot
  // Pink leads (core and vehicles); blue, orange, purple and teal mark the
  // other feature groups. Each end colour is the darker one, so icons keep
  // their shape on the light canvas.
  static const iconBlueStart = Color(0xFF4C9DFF);
  static const iconBlueEnd = Color(0xFF2563EB);
  static const iconOrangeStart = Color(0xFFFFA63D);
  static const iconOrangeEnd = Color(0xFFF2620F);
  static const iconPurpleStart = Color(0xFFA970FF);
  static const iconPurpleEnd = Color(0xFF6D3FE0);
  static const iconTealStart = Color(0xFF2DD4BF);
  static const iconTealEnd = Color(0xFF0D9488);

  // Alpha masks (not visible colours) for fades.
  static const transparentBlack = Color(0x00000000);
  static const opaqueBlack = Color(0xFF000000);
}

/// Semantic colours exposed to widgets through the theme.
@immutable
class AutoTeilColors extends ThemeExtension<AutoTeilColors> {
  const AutoTeilColors({
    required this.canvas,
    required this.surface,
    required this.surfaceNested,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentForeground,
    required this.onAccent,
    required this.emphasis,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.productImageBackground,
    required this.accentGradient,
    required this.accentGradientForeground,
    required this.accentGradientVivid,
    required this.glassSurface,
    required this.glassBorder,
    required this.glassShadow,
    required this.ambientGlow,
    required this.activeIndicator,
    required this.glassEdgeHighlight,
    required this.glassSheen,
    required this.ambientGlowSecondary,
    required this.chartPrimary,
    required this.chartSecondary,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceNested;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;

  /// Racing Red fill: primary actions, selected/active states only.
  final Color accent;

  /// Racing Red used as text or icon colour on the theme's surfaces.
  final Color accentForeground;
  final Color onAccent;

  /// Neutral brand emphasis (graphite / silver) for decorative icons, charts
  /// and avatars — keeps red reserved for actions.
  final Color emphasis;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color productImageBackground;

  /// Signature Racing Red → Hot Pink fill for primary actions (white label
  /// stays at 4.5:1 or better across the whole gradient).
  final LinearGradient accentGradient;

  /// Gradient for text drawn directly on the theme's canvas (wordmark).
  final LinearGradient accentGradientForeground;

  /// Hot Pink → Hot Pink Deep for decorative accents only (no text).
  final LinearGradient accentGradientVivid;

  /// Translucent card/container fill (subtle glassmorphism).
  final Color glassSurface;

  /// Neutral hairline of glass surfaces (fades in from a pink edge).
  final Color glassBorder;

  /// Soft shadow under glass surfaces.
  final Color glassShadow;

  /// Faint pink glow painted behind page content so glass reads as glass.
  final Color ambientGlow;

  /// Tint behind selected navigation items and chips.
  final Color activeIndicator;

  /// Pink start of a glass card's hairline (top-start corner).
  final Color glassEdgeHighlight;

  /// Faint pink tint across a glass card's top-start corner.
  final Color glassSheen;

  /// Second (red, bottom-start) ambient glow behind page content.
  final Color ambientGlowSecondary;

  /// Main chart series (pink). Marks only, never text.
  final Color chartPrimary;

  /// Secondary chart series (quiet neutral). Marks only, never text.
  final Color chartSecondary;

  static const light = AutoTeilColors(
    canvas: AppPalette.lightCanvas,
    surface: AppPalette.white,
    surfaceNested: AppPalette.lightSurfaceNested,
    border: AppPalette.lightBorder,
    textPrimary: AppPalette.graphiteBlack,
    textSecondary: AppPalette.lightTextSecondary,
    accent: AppPalette.racingRed,
    accentForeground: AppPalette.racingRed,
    onAccent: AppPalette.white,
    emphasis: AppPalette.graphiteBlack,
    success: AppPalette.lightSuccess,
    warning: AppPalette.lightWarning,
    error: AppPalette.error,
    info: AppPalette.info,
    productImageBackground: AppPalette.productImageBackground,
    accentGradient: _fillGradient,
    accentGradientForeground: _fillGradient,
    accentGradientVivid: _vividGradient,
    glassSurface: AppPalette.lightGlassSurface,
    glassBorder: AppPalette.lightGlassBorder,
    glassShadow: AppPalette.lightGlassShadow,
    ambientGlow: AppPalette.lightAmbientGlow,
    activeIndicator: AppPalette.lightActiveIndicator,
    glassEdgeHighlight: AppPalette.lightGlassEdgeHighlight,
    glassSheen: AppPalette.lightGlassSheen,
    ambientGlowSecondary: AppPalette.lightAmbientGlowPink,
    chartPrimary: AppPalette.hotPinkDeep,
    chartSecondary: AppPalette.lightChartNeutral,
  );

  static const dark = AutoTeilColors(
    canvas: AppPalette.graphiteBlack,
    surface: AppPalette.darkGraphite,
    surfaceNested: AppPalette.darkSurfaceNested,
    border: AppPalette.darkBorder,
    textPrimary: AppPalette.white,
    textSecondary: AppPalette.metallicSilver,
    accent: AppPalette.racingRed,
    accentForeground: AppPalette.darkRedForeground,
    onAccent: AppPalette.white,
    emphasis: AppPalette.metallicSilver,
    success: AppPalette.success,
    warning: AppPalette.warning,
    error: AppPalette.darkRedForeground,
    info: AppPalette.darkInfo,
    productImageBackground: AppPalette.productImageBackground,
    accentGradient: _fillGradient,
    accentGradientForeground: LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [AppPalette.darkRedForeground, AppPalette.hotPink],
    ),
    accentGradientVivid: _vividGradient,
    glassSurface: AppPalette.darkGlassSurface,
    glassBorder: AppPalette.darkGlassBorder,
    glassShadow: AppPalette.darkGlassShadow,
    ambientGlow: AppPalette.darkAmbientGlow,
    activeIndicator: AppPalette.darkActiveIndicator,
    glassEdgeHighlight: AppPalette.darkGlassEdgeHighlight,
    glassSheen: AppPalette.darkGlassSheen,
    ambientGlowSecondary: AppPalette.darkAmbientGlowRed,
    chartPrimary: AppPalette.hotPink,
    chartSecondary: AppPalette.darkChartNeutral,
  );

  static const _fillGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppPalette.racingRed, AppPalette.hotPinkDeep],
  );

  static const _vividGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppPalette.hotPink, AppPalette.hotPinkDeep],
  );

  static AutoTeilColors of(BuildContext context) =>
      Theme.of(context).extension<AutoTeilColors>()!;

  @override
  AutoTeilColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceNested,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentForeground,
    Color? onAccent,
    Color? emphasis,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? productImageBackground,
    LinearGradient? accentGradient,
    LinearGradient? accentGradientForeground,
    LinearGradient? accentGradientVivid,
    Color? glassSurface,
    Color? glassBorder,
    Color? glassShadow,
    Color? ambientGlow,
    Color? activeIndicator,
    Color? glassEdgeHighlight,
    Color? glassSheen,
    Color? ambientGlowSecondary,
    Color? chartPrimary,
    Color? chartSecondary,
  }) {
    return AutoTeilColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceNested: surfaceNested ?? this.surfaceNested,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      onAccent: onAccent ?? this.onAccent,
      emphasis: emphasis ?? this.emphasis,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      productImageBackground:
          productImageBackground ?? this.productImageBackground,
      accentGradient: accentGradient ?? this.accentGradient,
      accentGradientForeground:
          accentGradientForeground ?? this.accentGradientForeground,
      accentGradientVivid: accentGradientVivid ?? this.accentGradientVivid,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      glassShadow: glassShadow ?? this.glassShadow,
      ambientGlow: ambientGlow ?? this.ambientGlow,
      activeIndicator: activeIndicator ?? this.activeIndicator,
      glassEdgeHighlight: glassEdgeHighlight ?? this.glassEdgeHighlight,
      glassSheen: glassSheen ?? this.glassSheen,
      ambientGlowSecondary: ambientGlowSecondary ?? this.ambientGlowSecondary,
      chartPrimary: chartPrimary ?? this.chartPrimary,
      chartSecondary: chartSecondary ?? this.chartSecondary,
    );
  }

  @override
  AutoTeilColors lerp(AutoTeilColors? other, double t) {
    if (other == null) return this;
    return AutoTeilColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceNested: Color.lerp(surfaceNested, other.surfaceNested, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      emphasis: Color.lerp(emphasis, other.emphasis, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      productImageBackground: Color.lerp(
        productImageBackground,
        other.productImageBackground,
        t,
      )!,
      accentGradient: LinearGradient.lerp(
        accentGradient,
        other.accentGradient,
        t,
      )!,
      accentGradientForeground: LinearGradient.lerp(
        accentGradientForeground,
        other.accentGradientForeground,
        t,
      )!,
      accentGradientVivid: LinearGradient.lerp(
        accentGradientVivid,
        other.accentGradientVivid,
        t,
      )!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassShadow: Color.lerp(glassShadow, other.glassShadow, t)!,
      ambientGlow: Color.lerp(ambientGlow, other.ambientGlow, t)!,
      activeIndicator: Color.lerp(activeIndicator, other.activeIndicator, t)!,
      glassEdgeHighlight: Color.lerp(
        glassEdgeHighlight,
        other.glassEdgeHighlight,
        t,
      )!,
      glassSheen: Color.lerp(glassSheen, other.glassSheen, t)!,
      ambientGlowSecondary: Color.lerp(
        ambientGlowSecondary,
        other.ambientGlowSecondary,
        t,
      )!,
      chartPrimary: Color.lerp(chartPrimary, other.chartPrimary, t)!,
      chartSecondary: Color.lerp(chartSecondary, other.chartSecondary, t)!,
    );
  }
}
