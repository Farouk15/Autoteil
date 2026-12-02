import 'package:flutter/material.dart';

/// Font families bundled in assets/fonts (DESIGN.md §2.4).
abstract final class AppFonts {
  static const latin = 'Inter';
  static const arabic = 'NotoSansArabic';

  /// Arabic UI uses Noto Sans Arabic first and falls back to Inter for Latin
  /// runs (brand names, plates, invoice IDs); English does the opposite.
  static String primaryFor(Locale locale) =>
      locale.languageCode == 'ar' ? arabic : latin;

  static List<String> fallbackFor(Locale locale) =>
      locale.languageCode == 'ar' ? const [latin] : const [arabic];
}

abstract final class AppTypography {
  static const _tabular = [FontFeature.tabularFigures()];

  /// Applies tabular figures for prices, mileage, quantities and IDs.
  static TextStyle? tabular(TextStyle? style) =>
      style?.copyWith(fontFeatures: _tabular);

  static TextTheme textTheme(TextTheme base, Color primary, Color secondary) {
    return base
        .copyWith(
          displaySmall: base.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          bodySmall: base.bodySmall?.copyWith(color: secondary),
          labelSmall: base.labelSmall?.copyWith(color: secondary),
        )
        .apply(bodyColor: primary, displayColor: primary);
  }
}
