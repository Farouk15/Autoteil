import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../demo/logic/maintenance_logic.dart';
import '../../../demo/models/demo_maintenance.dart';
import '../../../demo/models/localized_text.dart';
import '../shared/customer_labels.dart';

/// One maintenance reminder: name, status, estimated due point and the
/// remaining (or overdue) distance.
class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.estimate});

  final MaintenanceEstimate estimate;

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
      leading: Icon(
        record.source == MaintenanceRecordSource.businessInvoice
            ? Icons.receipt_long_outlined
            : Icons.edit_note,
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
