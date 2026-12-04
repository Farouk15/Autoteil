import 'package:flutter/material.dart';

import '../../app/app_settings.dart';
import '../../app/routes.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/demo_badge.dart';
import '../../core/widgets/layout.dart';
import '../../demo/state/demo_controller.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/icons/app_icon.dart';

/// Standalone settings page (used from the business "More" tab).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).settingsTitle)),
      body: const PageBody(children: [SettingsSections()]),
    );
  }
}

/// Demo-mode notice, language/theme, switch role and reset demo data.
/// Shared by the customer Profile tab and the business Settings page.
class SettingsSections extends StatelessWidget {
  const SettingsSections({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.resetDemoConfirmTitle,
      message: l10n.resetDemoConfirmBody,
      confirmLabel: l10n.actionReset,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    DemoScope.read(context).resetDemoData();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.resetDemoDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = AppSettingsScope.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBadge(),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.demoModeExplanation, style: text.bodySmall),
            ],
          ),
        ),
        SectionHeader(l10n.settingsAppearance),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.settingsLanguage, style: text.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                  ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                ],
                selected: {settings.locale.languageCode},
                onSelectionChanged: (s) => settings.setLocale(Locale(s.first)),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.settingsTheme, style: text.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const AppIconView(AppIcon.darkMode),
                    label: Text(l10n.themeDark),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const AppIconView(AppIcon.lightMode),
                    label: Text(l10n.themeLight),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => settings.setThemeMode(s.first),
              ),
            ],
          ),
        ),
        SectionHeader(l10n.settingsDemoSection),
        GlassCard(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const AppIconView(AppIcon.swap),
                title: Text(l10n.switchRole),
                subtitle: Text(l10n.switchRoleSubtitle),
                trailing: const AppIconView(AppIcon.chevronForward),
                onTap: () => AppRoutes.switchRole(context),
              ),
              const Divider(),
              ListTile(
                leading: AppIconView(AppIcon.reset, color: colors.error),
                title: Text(
                  l10n.resetDemoData,
                  style: TextStyle(color: colors.error),
                ),
                subtitle: Text(l10n.resetDemoDataSubtitle),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
