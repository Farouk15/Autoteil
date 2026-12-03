import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/autoteil_wordmark.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/maintenance_logic.dart';
import '../../../demo/models/demo_vehicle.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../garage/garage_screen.dart';
import '../maintenance/maintenance_screen.dart';
import '../maintenance/maintenance_widgets.dart';
import '../notifications/notifications_screen.dart';
import '../shared/vehicle_switcher.dart';
import '../../../core/widgets/glass_card.dart';

/// Customer tabs reachable from Home shortcuts.
enum CustomerTab { home, garage, centers, parts, profile }

/// Car-owner home (DEMO_SCOPE.md §4.1): selected vehicle, vehicle count,
/// spending, maintenance needing attention, shortcuts and notifications.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<CustomerTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final owner = data.carOwner;
    final vehicles = data.vehiclesOfOwner(owner.id);
    final selected = data.vehicleById(data.selectedVehicleId);
    final now = data.now();
    final text = Theme.of(context).textTheme;
    final format = AppFormat.of(context);
    final records = [for (final v in vehicles) ...data.historyOf(v.id)];
    // Unread reminders plus pending access requests awaiting an answer.
    final unread =
        data.notifications.where((n) => !n.isRead).length +
        data.pendingAccessRequests(owner.id).length;
    final attention = selected == null
        ? const <MaintenanceEstimate>[]
        : MaintenanceTracker.estimateAll(
            data.trackerOf(selected.id),
            currentKm: selected.mileageKm,
            today: now,
          ).where((e) => MaintenanceTracker.needsAttention(e.status)).toList();

    return Scaffold(
      // Root tab: no back arrow; "Switch demo role" returns to the selector.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const AutoTeilWordmark(),
        actions: [
          IconButton(
            tooltip: l10n.notificationsUnread(unread),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text(AppFormat.integer(unread, format.locale)),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Text(
            l10n.greeting(owner.name.of(context)),
            style: text.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.vehicleCount(vehicles.length), style: text.bodyMedium),
          SectionHeader(
            l10n.selectedVehicle,
            trailing: vehicles.length > 1
                ? TextButton.icon(
                    onPressed: () => showVehicleSwitcher(context),
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(l10n.switchVehicle),
                  )
                : null,
          ),
          if (selected != null)
            _VehicleSummaryCard(
              vehicle: selected,
              onTap: () => openVehicle(context, selected.id),
            ),
          const SizedBox(height: AppSpacing.lg),
          MetricGrid(
            children: [
              MetricCard(
                label: l10n.homeSpendingThisYear,
                value: format.money(OwnerSpending.thisYear(records, now)),
                icon: Icons.payments_outlined,
              ),
              MetricCard(
                label: l10n.homeSpendingSinceJoining,
                value: format.money(
                  OwnerSpending.sinceJoining(records, owner.joinedAt),
                ),
                icon: Icons.savings_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.spendingNote, style: text.bodySmall),
          SectionHeader(
            l10n.homeMaintenanceTitle,
            trailing: selected == null
                ? null
                : TextButton(
                    onPressed: () => openMaintenance(context, selected.id),
                    child: Text(l10n.viewAll),
                  ),
          ),
          if (attention.isEmpty)
            Text(l10n.homeAllGood, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, e) in attention.indexed) ...[
                    if (i > 0) const Divider(),
                    ReminderTile(estimate: e),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          InlineNotice(message: l10n.estimatesNote, tone: StatusTone.info),
          SectionHeader(l10n.shortcutsTitle),
          _Shortcuts(
            onOpenTab: onOpenTab,
            onOpenHistory: selected == null
                ? null
                : () => openMaintenance(context, selected.id),
          ),
        ],
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.onOpenTab, required this.onOpenHistory});

  final ValueChanged<CustomerTab> onOpenTab;
  final VoidCallback? onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget item(IconData icon, String label, VoidCallback? onTap) => SizedBox(
      width: 152,
      child: SurfaceCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: AutoTeilColors.of(context).emphasis),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        item(
          Icons.garage_outlined,
          l10n.navGarage,
          () => onOpenTab(CustomerTab.garage),
        ),
        item(
          Icons.build_outlined,
          l10n.navCenters,
          () => onOpenTab(CustomerTab.centers),
        ),
        item(
          Icons.settings_input_component_outlined,
          l10n.navParts,
          () => onOpenTab(CustomerTab.parts),
        ),
        item(Icons.history, l10n.shortcutHistory, onOpenHistory),
      ],
    );
  }
}

class _VehicleSummaryCard extends StatelessWidget {
  const _VehicleSummaryCard({required this.vehicle, required this.onTap});

  final DemoVehicle vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;

    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.directions_car_filled, color: colors.emphasis),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(vehicle.displayName, style: text.titleLarge),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              LabeledValue(
                label: l10n.labelYear,
                value: '${vehicle.year}',
                tabular: true,
              ),
              LabeledValue(
                label: l10n.labelEngine,
                value: vehicle.engineDisplacement,
              ),
              LabeledValue(
                label: l10n.labelMileage,
                value: format.mileage(vehicle.mileageKm),
                tabular: true,
              ),
              LabeledValue(label: l10n.labelPlate, value: vehicle.plate),
            ],
          ),
        ],
      ),
    );
  }
}
