import 'package:flutter/material.dart';

/// Raw colour tokens. Hex values live ONLY in this file (DESIGN.md §2).
abstract final class AppPalette {
  // Dark palette — reference-derived values from DESIGN.md §2.2.
  static const darkCanvas = Color(0xFF101827); // bg.primary
  static const darkSurface = Color(0xFF1E293B); // bg.surface
  static const darkSurfaceNested = Color(0xFF162032); // bg.surface.nested
  static const darkBorder = Color(0xFF334155); // border.subtle
  static const darkTextPrimary = Color(0xFFF8FAFC); // text.primary
  static const darkTextSecondary = Color(0xFF94A3B8); // text.secondary
  static const darkSuccess = Color(0xFF22C55E); // semantic.success
  static const darkWarning = Color(0xFFF59E0B); // semantic.warning
  static const darkError = Color(0xFFEF4444); // semantic.error

  // Light palette — deliberate counterpart (DESIGN.md §2.3). Semantic colours
  // are darkened so they keep readable contrast on white surfaces.
  static const lightCanvas = Color(0xFFF5F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceNested = Color(0xFFEEF2F7);
  static const lightBorder = Color(0xFFD9E0EA);
  static const lightTextPrimary = Color(0xFF0F172A);
  static const lightTextSecondary = Color(0xFF475569);
  static const lightSuccess = Color(0xFF15803D);
  static const lightWarning = Color(0xFFB45309);
  static const lightError = Color(0xFFDC2626);

  // Shared.
  static const accent = Color(0xFF2563EB); // accent.primary
  static const onAccent = Color(0xFFFFFFFF);
  static const productImageBackground = Color(0xFFFFFFFF); // bg.product.image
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
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.error,
    required this.productImageBackground,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceNested;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color error;
  final Color productImageBackground;

  static const dark = AutoTeilColors(
    canvas: AppPalette.darkCanvas,
    surface: AppPalette.darkSurface,
    surfaceNested: AppPalette.darkSurfaceNested,
    border: AppPalette.darkBorder,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    accent: AppPalette.accent,
    onAccent: AppPalette.onAccent,
    success: AppPalette.darkSuccess,
    warning: AppPalette.darkWarning,
    error: AppPalette.darkError,
    productImageBackground: AppPalette.productImageBackground,
  );

  static const light = AutoTeilColors(
    canvas: AppPalette.lightCanvas,
    surface: AppPalette.lightSurface,
    surfaceNested: AppPalette.lightSurfaceNested,
    border: AppPalette.lightBorder,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    accent: AppPalette.accent,
    onAccent: AppPalette.onAccent,
    success: AppPalette.lightSuccess,
    warning: AppPalette.lightWarning,
    error: AppPalette.lightError,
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
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? error,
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
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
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
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      productImageBackground: Color.lerp(
        productImageBackground,
        other.productImageBackground,
        t,
      )!,
    );
  }
}
