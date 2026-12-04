import 'package:flutter/material.dart';

import '../icons/app_icon.dart';
import '../motion/app_motion.dart';
import '../motion/motion_widgets.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'glass_border.dart';

/// Builds light/dark [ThemeData] from the centralized tokens.
abstract final class AppTheme {
  static ThemeData dark(Locale locale) =>
      _build(Brightness.dark, AutoTeilColors.dark, locale);

  static ThemeData light(Locale locale) =>
      _build(Brightness.light, AutoTeilColors.light, locale);

  static ThemeData _build(
    Brightness brightness,
    AutoTeilColors c,
    Locale locale,
  ) {
    final scheme = ColorScheme(
      brightness: brightness,
      // Racing Red is reserved for primary actions and active states; the
      // neutral graphite/silver carries secondary emphasis.
      primary: c.accent,
      onPrimary: c.onAccent,
      // Containers (e.g. CircleAvatar defaults) stay neutral, not red.
      primaryContainer: c.surfaceNested,
      onPrimaryContainer: c.emphasis,
      secondary: c.emphasis,
      onSecondary: c.canvas,
      tertiary: c.info,
      onTertiary: c.onAccent,
      error: c.error,
      onError: brightness == Brightness.dark ? c.canvas : c.onAccent,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.canvas,
      surfaceContainerLow: c.surfaceNested,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.surfaceNested,
      outline: c.border,
      outlineVariant: c.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.primaryFor(locale),
      fontFamilyFallback: AppFonts.fallbackFor(locale),
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
    );
    const buttonSize = Size(AppSizes.minTouchTarget, AppSizes.buttonHeight);

    return base.copyWith(
      scaffoldBackgroundColor: c.canvas,
      extensions: [c],
      textTheme: AppTypography.textTheme(
        base.textTheme,
        c.textPrimary,
        c.textSecondary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      // Subtle glassmorphism: translucent fill, pink-edged hairline and a
      // soft shadow (DESIGN.md §2.2).
      cardTheme: CardThemeData(
        color: c.glassSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: c.glassShadow,
        elevation: AppSizes.glassElevation,
        margin: EdgeInsets.zero,
        shape: GlassBorder(
          borderColor: c.glassBorder,
          edgeHighlight: c.glassEdgeHighlight,
          sheen: c.glassSheen,
          width: AppSizes.borderWidth,
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // The gradient below is the fill; the Material stays clear so the
          // pressed scale doesn't reveal a flat edge. Disabled buttons keep
          // the flat Material disabled colour.
          backgroundColor: AppPalette.transparentBlack,
          foregroundColor: c.onAccent,
          minimumSize: buttonSize,
          shape: controlShape,
          // Signature Racing Red → Hot Pink fill with tactile press feedback
          // (scales down while pressed, springs back on release).
          backgroundBuilder: (context, states, child) {
            if (states.contains(WidgetState.disabled)) {
              return child ?? const SizedBox.shrink();
            }
            return PressScale(
              pressed: states.contains(WidgetState.pressed),
              scale: AppMotion.pressScaleButton,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: c.accentGradient,
                  borderRadius: BorderRadius.circular(AppRadii.control),
                ),
                child: child,
              ),
            );
          },
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          minimumSize: buttonSize,
          shape: controlShape,
          side: BorderSide(color: c.border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accentForeground,
          minimumSize: buttonSize,
          shape: controlShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceNested,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: BorderSide(color: c.error),
        ),
        hintStyle: TextStyle(color: c.textSecondary),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? c.error
                : states.contains(WidgetState.focused)
                ? c.accentForeground
                : c.textSecondary,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.surfaceNested,
        circularTrackColor: Colors.transparent,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 0,
        highlightElevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.activeIndicator,
        side: BorderSide(color: c.border),
        checkmarkColor: c.accentForeground,
      ),
      iconTheme: IconThemeData(color: c.textPrimary),
      // No pill behind the selected icon: selection shows through the
      // vivid icon, the bolder label and the pop-in (DESIGN.md §2.6).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: AppPalette.transparentBlack,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.accentForeground
                : c.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? c.textPrimary
                : c.textSecondary,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        useIndicator: false,
        selectedIconTheme: IconThemeData(color: c.accentForeground),
        unselectedIconTheme: IconThemeData(color: c.textSecondary),
        selectedLabelTextStyle: TextStyle(
          color: c.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: TextStyle(color: c.textSecondary),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.accent,
          selectedForegroundColor: c.onAccent,
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border),
          minimumSize: buttonSize,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        minVerticalPadding: AppSpacing.md,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      // App bar back/close buttons use the bundled icon set (mirrored in
      // RTL like the Material back arrow).
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) =>
            const AppIconView.mono(AppIcon.back),
        closeButtonIconBuilder: (context) =>
            const AppIconView.mono(AppIcon.close),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceNested,
        contentTextStyle: TextStyle(color: c.textPrimary),
      ),
    );
  }
}
