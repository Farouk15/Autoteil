import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/models/demo_invoice.dart';
import '../../../demo/models/demo_maintenance.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/icons/app_icon.dart';

/// One history entry: date, mileage, provider, amount, services performed
/// and parts replaced. Invoice-based entries list the invoice lines.
class RecordDetailScreen extends StatelessWidget {
  const RecordDetailScreen({
    super.key,
    required this.vehicleId,
    required this.recordId,
  });

  final String vehicleId;
  final String recordId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final record = data
        .historyOf(vehicleId)
        .where((r) => r.id == recordId)
        .firstOrNull;

    if (record == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: AppIcon.history,
          title: l10n.noResultsTitle,
          message: l10n.noResultsBody,
        ),
      );
    }

    final invoice = record.invoiceId == null
        ? null
        : data.invoiceById(record.invoiceId!);
    String lineText(DemoInvoiceLine l) => l.quantity > 1
        ? '${AppFormat.integer(l.quantity, format.locale)} × '
              '${l.description.of(context)}'
        : l.description.of(context);
    final services = invoice?.lines
        .where((l) => l.type == InvoiceLineType.service)
        .map(lineText)
        .toList();
    final parts = invoice?.lines
        .where((l) => l.type == InvoiceLineType.product)
        .map(lineText)
        .toList();
    final partsText = parts == null
        ? record.partsReplaced
        : (parts.isEmpty ? null : parts.join('\n'));

    Widget field(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: LabeledValue(label: label, value: value, tabular: true),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.recordDetailTitle)),
      body: PageBody(
        children: [
          Text(record.title.of(context), style: text.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field(l10n.labelDate, format.date(record.performedAt)),
                field(
                  l10n.labelMileageAtService,
                  format.mileage(record.mileageKm),
                ),
                field(
                  l10n.labelProvider,
                  record.providerName ?? l10n.providerUnknown,
                ),
                field(
                  l10n.labelAmount,
                  record.amount == null
                      ? l10n.notRecorded
                      : format.money(record.amount!),
                ),
                field(
                  l10n.labelRecordedBy,
                  record.source == MaintenanceRecordSource.businessInvoice
                      ? l10n.recordedByCenter
                      : l10n.recordedByOwner,
                ),
                if (services != null && services.isNotEmpty)
                  field(l10n.labelServicesDone, services.join('\n')),
                field(l10n.labelPartsReplaced, partsText ?? l10n.notRecorded),
                if (record.notes != null) field(l10n.labelNotes, record.notes!),
                if (invoice != null)
                  Text(
                    l10n.invoiceReference(invoice.number),
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
