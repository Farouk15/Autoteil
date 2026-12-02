import 'package:flutter/material.dart';

import '../demo/models/demo_business.dart';
import '../features/business/business_shell.dart';
import '../features/customer/customer_shell.dart';
import '../features/demo_entry/role_selector_screen.dart';

/// Demo-only roles. Entering a role is a presentation shortcut, NOT
/// authentication (DEMO_SCOPE.md §3).
enum DemoRole { carOwner, serviceCenter, partsStore }

abstract final class AppRoutes {
  static const roleSelector = '/';
  static const carOwner = '/car-owner';
  static const serviceCenter = '/service-center';
  static const partsStore = '/parts-store';

  static String forRole(DemoRole role) => switch (role) {
    DemoRole.carOwner => carOwner,
    DemoRole.serviceCenter => serviceCenter,
    DemoRole.partsStore => partsStore,
  };

  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      carOwner => const CustomerShell(),
      serviceCenter => const BusinessShell(type: BusinessType.serviceCenter),
      partsStore => const BusinessShell(type: BusinessType.partsStore),
      _ => const RoleSelectorScreen(),
    };
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  static void enterRole(BuildContext context, DemoRole role) {
    Navigator.of(context).pushNamed(forRole(role));
  }

  /// Returns to the role selector, clearing the role's navigation stack.
  static void switchRole(BuildContext context) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil(roleSelector, (_) => false);
  }
}
