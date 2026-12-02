import 'package:flutter/material.dart';

import '../../app/role_exit_guard.dart';
import '../../core/l10n/generated/app_localizations.dart';
import 'centers/centers_screen.dart';
import 'garage/garage_screen.dart';
import 'home/customer_home_screen.dart';
import 'parts/parts_screen.dart';
import 'profile/customer_profile_screen.dart';

/// Car-owner experience with bottom navigation
/// (Home, Garage, Centers, Parts, Profile — DEMO_IMPLEMENTATION.md §5).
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
      const GarageScreen(),
      const CentersScreen(),
      const PartsScreen(),
      const CustomerProfileScreen(),
    ];
    return RoleExitGuard(
      child: Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.garage_outlined),
              selectedIcon: const Icon(Icons.garage),
              label: l10n.navGarage,
            ),
            NavigationDestination(
              icon: const Icon(Icons.build_outlined),
              selectedIcon: const Icon(Icons.build),
              label: l10n.navCenters,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_input_component_outlined),
              selectedIcon: const Icon(Icons.settings_input_component),
              label: l10n.navParts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
