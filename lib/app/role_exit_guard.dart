import 'package:flutter/material.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/widgets/confirm_dialog.dart';
import 'routes.dart';

/// Wraps a role's root shell. The Android back button/gesture is handled
/// (not blocked): instead of leaving immediately, it asks for confirmation
/// and then returns to the role selector. Screens pushed on top of the shell
/// keep their normal back behaviour.
class RoleExitGuard extends StatelessWidget {
  const RoleExitGuard({super.key, required this.child});

  final Widget child;

  Future<void> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final leave = await showConfirmDialog(
      context,
      title: l10n.leaveRoleTitle,
      message: l10n.leaveRoleBody,
      confirmLabel: l10n.actionLeave,
    );
    if (leave && context.mounted) AppRoutes.switchRole(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: child,
    );
  }
}
