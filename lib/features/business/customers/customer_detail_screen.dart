import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/demo_maintenance.dart';
import '../../../demo/models/demo_people.dart';
import '../../../demo/models/demo_vehicle.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../invoices/invoice_preview.dart';
import '../invoices/invoice_screens.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final customer = data.customerById(customerId);
    if (customer == null) return const Scaffold();
    final text = Theme.of(context).textTheme;
    final vehicles = [
      for (final id in customer.vehicleIds) ?data.vehicleById(id),
    ];
    final invoices = data
        .invoicesOf(customer.businessId)
        .where((i) => i.customerId == customer.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(customer.name.of(context))),
      body: PageBody(
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name.of(context), style: text.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                LabeledValue(
                  label: l10n.labelPhone,
                  value: customer.phonePlaceholder,
                ),
                Text(l10n.phonePlaceholderNote, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: () => openCreateInvoice(
              context,
              businessId: customer.businessId,
              customerId: customer.id,
            ),
            icon: const AppIconView.mono(AppIcon.invoice),
            label: Text(l10n.createInvoiceForCustomer),
          ),
          SectionHeader(l10n.customerVehicles),
          if (vehicles.isEmpty)
            Text(l10n.customerNoVehicles, style: text.bodySmall)
          else
            for (final v in vehicles)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _VehicleCard(vehicle: v),
              ),
          SectionHeader(l10n.protectedHistoryTitle),
          _ProtectedHistory(customer: customer, vehicles: vehicles),
          SectionHeader(l10n.customerInvoices),
          if (invoices.isEmpty)
            Text(l10n.noCustomerInvoices, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < invoices.length; i++) ...[
                    if (i > 0) const Divider(),
                    InvoiceListTile(
                      invoice: invoices[i],
                      onTap: () => openInvoice(context, invoices[i]),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle});

  final DemoVehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            vehicle.displayName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.sm,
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

/// Customer-owned history behind a demo consent step (PRD §7.2): the center
/// requests access and sees the status; only the customer answers.
class _ProtectedHistory extends StatelessWidget {
  const _ProtectedHistory({required this.customer, required this.vehicles});

  final DemoCustomer customer;
  final List<DemoVehicle> vehicles;

  /// Sends the request. Only the customer can approve or reject it, from
  /// the car-owner Notifications screen.
  void _requestAccess(BuildContext context) {
    DemoScope.read(context).requestConsent(customer.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).accessRequestSent)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = AutoTeilColors.of(context);

    if (!customer.hasAutoTeilAccount) {
      return SurfaceCard(
        child: Text(l10n.noAutoTeilAccount, style: text.bodyMedium),
      );
    }
    if (customer.consent != DemoConsentState.approved) {
      final pending = customer.consent == DemoConsentState.pending;
      return SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pending || customer.consent == DemoConsentState.rejected) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusBadge(
                  label: pending ? l10n.consentPending : l10n.consentRejected,
                  tone: pending ? StatusTone.warning : StatusTone.error,
                  icon: pending ? AppIcon.pending : AppIcon.blocked,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIconView(AppIcon.locked, color: colors.textSecondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.protectedHistoryLocked,
                    style: text.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // While pending the center can only wait for the customer.
            if (pending)
              Text(l10n.accessRequestAwaiting, style: text.bodySmall)
            else
              OutlinedButton.icon(
                onPressed: () => _requestAccess(context),
                icon: const AppIconView(AppIcon.verified),
                label: Text(l10n.requestAccess),
              ),
          ],
        ),
      );
    }

    final data = DemoScope.of(context).data;
    final format = AppFormat.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusBadge(
            label: l10n.consentApproved,
            tone: StatusTone.success,
            icon: AppIcon.verified,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final vehicle in vehicles) ...[
          Text(vehicle.displayName, style: text.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          () {
            final records = data.historyOf(vehicle.id);
            if (records.isEmpty) {
              return Text(l10n.noHistoryRecords, style: text.bodySmall);
            }
            return GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < records.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(records[i].title.of(context)),
                      subtitle: Text(
                        '${format.date(records[i].performedAt)} · '
                        '${format.mileage(records[i].mileageKm)} · '
                        '${records[i].providerName ?? l10n.providerUnknown}\n'
                        '${records[i].source == MaintenanceRecordSource.businessInvoice ? l10n.recordedByCenter : l10n.recordedByOwner}',
                        style: AppTypography.tabular(text.bodySmall),
                      ),
                      isThreeLine: true,
                      trailing: records[i].amount == null
                          ? null
                          : Text(
                              format.money(records[i].amount!),
                              style: AppTypography.tabular(text.bodyMedium),
                            ),
                    ),
                  ],
                ],
              ),
            );
          }(),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
