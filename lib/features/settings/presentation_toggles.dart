import 'package:flutter/material.dart';

import '../../app/app_settings.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/icons/app_icon.dart';

/// App-bar button that switches between English and Arabic.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const AppIconView(AppIcon.language),
      tooltip: AppLocalizations.of(context).changeLanguageTooltip,
      onPressed: () => AppSettingsScope.read(context).toggleLanguage(),
    );
  }
}

/// App-bar button that switches between dark and light themes.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = settings.themeMode == ThemeMode.dark;
    return IconButton(
      icon: AppIconView(isDark ? AppIcon.lightMode : AppIcon.darkMode),
      tooltip: isDark ? l10n.themeLight : l10n.themeDark,
      onPressed: () =>
          settings.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}
