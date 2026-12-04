import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/discovery_search.dart';
import '../../../demo/models/demo_catalog.dart';
import '../../../demo/models/demo_maintenance.dart';

/// Label and tone for a maintenance status (icon + text, never colour only).
class MaintenanceStatusBadge extends StatelessWidget {
  const MaintenanceStatusBadge({super.key, required this.status});

  final MaintenanceStatus status;

  /// Tone of [status]; also colours the reminder's progress bar.
  static StatusTone toneOf(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.ok => StatusTone.success,
    MaintenanceStatus.upcoming || MaintenanceStatus.due => StatusTone.warning,
    MaintenanceStatus.overdue => StatusTone.error,
    MaintenanceStatus.unknown => StatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, icon) = switch (status) {
      MaintenanceStatus.ok => (l10n.statusOk, Icons.check_circle_outline),
      MaintenanceStatus.upcoming => (l10n.statusUpcoming, Icons.schedule),
      MaintenanceStatus.due => (l10n.statusDue, Icons.warning_amber_rounded),
      MaintenanceStatus.overdue => (l10n.statusOverdue, Icons.error_outline),
      MaintenanceStatus.unknown => (l10n.statusUnknown, Icons.help_outline),
    };
    return StatusBadge(label: label, tone: toneOf(status), icon: icon);
  }
}

/// Customer-facing availability; exact store quantities are not shown.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.product});

  final DemoProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (product.isOutOfStock) {
      return StatusBadge(
        label: l10n.availabilityOut,
        tone: StatusTone.error,
        icon: Icons.remove_shopping_cart_outlined,
      );
    }
    if (product.isLowStock) {
      return StatusBadge(
        label: l10n.availabilityLimited,
        tone: StatusTone.warning,
        icon: Icons.inventory_outlined,
      );
    }
    return StatusBadge(
      label: l10n.availabilityIn,
      tone: StatusTone.success,
      icon: Icons.inventory_2_outlined,
    );
  }
}

String priceBandLabel(BuildContext context, PriceBand band) {
  final l10n = AppLocalizations.of(context);
  final format = AppFormat.of(context);
  return switch (band) {
    PriceBand.any => l10n.priceAny,
    PriceBand.under1000 => l10n.priceUnder(format.money(PriceBand.lowLimit)),
    PriceBand.from1000To2000 => l10n.priceBetween(
      format.money(PriceBand.lowLimit),
      format.money(PriceBand.highLimit),
    ),
    PriceBand.over2000 => l10n.priceOver(format.money(PriceBand.highLimit)),
  };
}
