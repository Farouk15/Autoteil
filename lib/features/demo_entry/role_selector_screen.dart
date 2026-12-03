import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/autoteil_wordmark.dart';
import '../../core/widgets/demo_badge.dart';
import '../../core/widgets/glass_backdrop.dart';
import '../../core/widgets/layout.dart';
import '../settings/presentation_toggles.dart';
import 'welcome_hero.dart';

/// Welcome page: cinematic hero, then one tap into each role. The role cards
/// are a presentation shortcut, NOT the production authentication flow
/// (DEMO_SCOPE.md §3).
class RoleSelectorScreen extends StatefulWidget {
  const RoleSelectorScreen({super.key});

  @override
  State<RoleSelectorScreen> createState() => _RoleSelectorScreenState();
}

class _RoleSelectorScreenState extends State<RoleSelectorScreen> {
  final _scroll = ScrollController();
  final _rolesKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToRoles() {
    final target = _rolesKey.currentContext;
    if (target == null) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      target,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);
    // The hero and its app bar are always dark, in both app themes.
    final heroTheme = AppTheme.dark(Localizations.localeOf(context));

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Theme(
          data: heroTheme,
          child: AppBar(
            title: const AutoTeilWordmark(),
            actions: const [
              LanguageToggleButton(),
              ThemeToggleButton(),
              SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
      // Eager (not a lazy ListView): the role cards below a tall hero must
      // exist so "Get started" can scroll to them.
      body: SingleChildScrollView(
        controller: _scroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Theme(
              data: heroTheme,
              child: WelcomeHero(
                scrollController: _scroll,
                onGetStarted: _scrollToRoles,
              ),
            ),
            GlassBackdrop(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenMargin,
                        AppSpacing.sm,
                        AppSpacing.screenMargin,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        key: _rolesKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSpacing.lg),
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DemoBadge(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.roleSelectorTitle,
                              style: text.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.roleSelectorSubtitle,
                            style: text.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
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
                  ),
                ),
              ),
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
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    for (final c in colors.accentGradient.colors)
                      c.withValues(alpha: 0.12),
                  ],
                ),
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
