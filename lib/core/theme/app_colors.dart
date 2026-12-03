import 'package:flutter/material.dart';

/// Raw colour tokens. Hex values live ONLY in this file (DESIGN.md §2).
///
/// Official AutoTeil palette — "German Racing × Premium Luxury".
abstract final class AppPalette {
  // Brand palette.
  static const graphiteBlack = Color(0xFF111315); // Primary brand colour
  static const racingRed = Color(0xFFD71920); // Primary accent
  static const offWhite = Color(0xFFF2F2F0); // Light background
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

  static const productImageBackground = white; // bg.product.image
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

  static const light = AutoTeilColors(
    canvas: AppPalette.offWhite,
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
    );
  }
}
