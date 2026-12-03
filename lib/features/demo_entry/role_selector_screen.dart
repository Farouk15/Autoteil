import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/autoteil_wordmark.dart';
import '../../core/widgets/demo_badge.dart';
import '../../core/widgets/layout.dart';
import '../settings/presentation_toggles.dart';

/// Demo entry: one tap into each role. A presentation shortcut, NOT the
/// production authentication flow (DEMO_SCOPE.md §3).
class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const AutoTeilWordmark(),
        actions: const [
          LanguageToggleButton(),
          ThemeToggleButton(),
          SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: PageBody(
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: DemoBadge(),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(l10n.roleSelectorTitle, style: text.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.roleSelectorSubtitle,
              style: text.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            _RoleCard(
              role: DemoRole.carOwner,
              icon: Icons.directions_car_filled_outlined,
              title: l10n.roleCarOwnerTitle,
              description: l10n.roleCarOwnerDescription,
            ),
            const SizedBox(height: AppSpacing.md),
            _RoleCard(
              role: DemoRole.serviceCenter,
              icon: Icons.build_circle_outlined,
              title: l10n.roleServiceCenterTitle,
              description: l10n.roleServiceCenterDescription,
            ),
            const SizedBox(height: AppSpacing.md),
            _RoleCard(
              role: DemoRole.partsStore,
              icon: Icons.inventory_2_outlined,
              title: l10n.rolePartsStoreTitle,
              description: l10n.rolePartsStoreDescription,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.demoModeExplanation,
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.title,
    required this.description,
  });

  final DemoRole role;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).roleEnterSemantics(title),
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: () => AppRoutes.enterRole(context, role),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: Icon(icon, color: colors.accentForeground),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(description, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.chevron_right, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
