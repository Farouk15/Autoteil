import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/motion/motion_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../demo/logic/maintenance_logic.dart';
import '../../../demo/models/demo_maintenance.dart';
import '../../../demo/models/localized_text.dart';
import '../shared/customer_labels.dart';
import '../../../core/icons/app_icon.dart';

/// One maintenance reminder: name, status, estimated due point and the
/// remaining (or overdue) distance.
class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.estimate});

  final MaintenanceEstimate estimate;

  /// Share of the service interval already used (0–1, past 1 is clamped),
  /// by distance or time, whichever is further along. Null without an
  /// interval or without a known remaining amount.
  static double? usedShare(MaintenanceEstimate estimate) {
    final item = estimate.item;
    final shares = [
      if (item.intervalKm case final km? when km > 0)
        if (estimate.remainingKm case final left?) 1 - left / km,
      if (item.intervalDays case final days? when days > 0)
        if (estimate.remainingDays case final left?) 1 - left / days,
    ];
    if (shares.isEmpty) return null;
    return shares.reduce((a, b) => a > b ? a : b).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final item = estimate.item;
    final remaining = estimate.remainingKm;

    final details = [
      if (estimate.dueKm != null) l10n.dueAtKm(format.mileage(estimate.dueKm!)),
      if (estimate.dueDate != null)
        l10n.dueByDate(format.date(estimate.dueDate!)),
      if (remaining != null)
        remaining < 0
            ? l10n.kmOverdue(format.mileage(-remaining))
            : l10n.kmLeft(format.mileage(remaining)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(item.name.of(context), style: text.titleSmall),
              ),
              const SizedBox(width: AppSpacing.sm),
              MaintenanceStatusBadge(status: estimate.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (usedShare(estimate) case final used?) ...[
            const SizedBox(height: AppSpacing.xs),
            // Visual only: the same information is in the text below.
            ExcludeSemantics(
              child: AnimatedProgressBar(
                value: used,
                color: MaintenanceStatusBadge.toneOf(estimate.status)
                    .colorIn(AutoTeilColors.of(context)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Text(
            details.join(' · '),
            style: AppTypography.tabular(text.bodySmall),
          ),
          Text(
            l10n.reminderLastDone(
              format.date(item.lastServiceDate),
              format.mileage(item.lastServiceKm),
            ),
            style: AppTypography.tabular(text.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// History row: title, date, mileage, provider and amount.
class HistoryRecordTile extends StatelessWidget {
  const HistoryRecordTile({super.key, required this.record, this.onTap});

  final DemoMaintenanceRecord record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      leading: AppIconView(
        record.source == MaintenanceRecordSource.businessInvoice
            ? AppIcon.invoice
            : AppIcon.record,
      ),
      title: Text(record.title.of(context)),
      subtitle: Text(
        '${format.date(record.performedAt)} · '
        '${format.mileage(record.mileageKm)}\n'
        '${record.providerName ?? l10n.providerUnknown}',
        style: AppTypography.tabular(text.bodySmall),
      ),
      isThreeLine: true,
      trailing: Text(
        record.amount == null ? '—' : format.money(record.amount!),
        style: AppTypography.tabular(text.bodyMedium),
      ),
    );
  }
}
