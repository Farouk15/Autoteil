import 'package:flutter/material.dart';

import '../../app/role_exit_guard.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/motion_widgets.dart';
import 'centers/centers_screen.dart';
import 'home/customer_home_screen.dart';
import 'parts/parts_screen.dart';
import 'profile/customer_profile_screen.dart';
import '../../core/icons/app_icon.dart';

/// Car-owner experience with bottom navigation
/// (Home, Centers, Parts, Profile — DEMO_IMPLEMENTATION.md §5). The garage
/// opens from the Home "My Garage" button.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Order must match [CustomerTab].
    final pages = <Widget>[
      CustomerHomeScreen(
        onOpenTab: (tab) => setState(() => _index = tab.index),
      ),
      const CentersScreen(),
      const PartsScreen(),
      const CustomerProfileScreen(),
    ];
    return RoleExitGuard(
      child: Scaffold(
        body: FadeThroughIndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const AppIconView.mono(AppIcon.home),
              selectedIcon: const PopInIcon(AppIcon.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const AppIconView.mono(AppIcon.serviceCenter),
              selectedIcon: const PopInIcon(AppIcon.serviceCenter),
              label: l10n.navCenters,
            ),
            NavigationDestination(
              icon: const AppIconView.mono(AppIcon.parts),
              selectedIcon: const PopInIcon(AppIcon.parts),
              label: l10n.navParts,
            ),
            NavigationDestination(
              icon: const AppIconView.mono(AppIcon.profile),
              selectedIcon: const PopInIcon(AppIcon.profile),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
