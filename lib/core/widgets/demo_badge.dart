import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'status_badge.dart';
import '../icons/app_icon.dart';

/// Small, unobtrusive "Demo mode" indicator (DEMO_SCOPE.md §3).
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusBadge(
      label: AppLocalizations.of(context).demoModeLabel,
      tone: StatusTone.warning,
      icon: AppIcon.demo,
    );
  }
}
