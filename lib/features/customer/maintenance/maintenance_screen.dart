import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/motion/motion_widgets.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/maintenance_logic.dart';
import '../../../demo/state/demo_controller.dart';
import 'maintenance_widgets.dart';
import 'manual_service_screen.dart';
import 'record_detail_screen.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

void openMaintenance(BuildContext context, String vehicleId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MaintenanceScreen(vehicleId: vehicleId),
    ),
  );
}

/// Reminders (estimates) and the chronological service history of one
/// owner vehicle. The history is the owner's own, private record.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final vehicle = data.vehicleById(vehicleId);
    final text = Theme.of(context).textTheme;
    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: AppIcon.car,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }

    final estimates = MaintenanceTracker.estimateAll(
      data.trackerOf(vehicle.id),
      currentKm: vehicle.mileageKm,
      today: data.now(),
    );
    final history = data.historyOf(vehicle.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.maintenanceTitle} · ${vehicle.displayName}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ManualServiceScreen(vehicleId: vehicle.id),
          ),
        ),
        icon: const AppIconView.mono(AppIcon.add),
        label: Text(l10n.addPastService),
      ),
      body: PageBody(
        children: [
          SectionHeader(l10n.remindersTitle),
          InlineNotice(message: l10n.estimatesNote, tone: StatusTone.info),
          const SizedBox(height: AppSpacing.sm),
          if (estimates.isEmpty)
            Text(l10n.noReminders, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, e) in estimates.indexed) ...[
                    if (i > 0) const Divider(),
                    ReminderTile(estimate: e),
                  ],
                ],
              ),
            ),
          SectionHeader(l10n.historyTitle),
          InlineNotice(message: l10n.historyPrivateNote, tone: StatusTone.info),
          const SizedBox(height: AppSpacing.sm),
          if (history.isEmpty)
            Text(l10n.noHistoryRecords, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, r) in history.indexed) ...[
                    if (i > 0) const Divider(),
                    EntranceTransition(
                      index: i,
                      child: HistoryRecordTile(
                        record: r,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RecordDetailScreen(
                              vehicleId: vehicle.id,
                              recordId: r.id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 72),
        ],
      ),
    );
  }
}
