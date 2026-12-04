import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../demo/logic/invoice_logic.dart';
import '../../../demo/models/demo_invoice.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Readable invoice preview, clearly labelled as a demo, not a tax invoice
/// (DEMO_SCOPE.md §5.5).
class InvoicePreview extends StatelessWidget {
  const InvoicePreview({super.key, required this.invoice});

  final DemoInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = AppFormat.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;
    final data = DemoScope.of(context).data;
    final business = data.businessById(invoice.businessId);
    final vehicle = invoice.vehicleId == null
        ? null
        : data.vehicleById(invoice.vehicleId!);

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: text.bodySmall)),
          Expanded(
            flex: 3,
            child: Text(value, style: AppTypography.tabular(text.bodyMedium)),
          ),
        ],
      ),
    );

    return GlassCard(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: colors.warning.withValues(alpha: 0.16),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                AppIconView(
                  AppIcon.info,
                  size: AppSizes.iconSm,
                  color: colors.warning,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.demoInvoiceBanner,
                    style: text.labelLarge?.copyWith(color: colors.warning),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(business?.name ?? '', style: text.titleLarge),
                Text(l10n.demoBranchName, style: text.bodySmall),
                const SizedBox(height: AppSpacing.md),
                row(l10n.labelInvoiceNumber, invoice.number),
                row(l10n.labelDate, format.date(invoice.issuedAt)),
                row(l10n.labelCustomer, invoice.customerName.of(context)),
                if (vehicle != null)
                  row(
                    l10n.labelVehicle,
                    '${vehicle.displayName} (${vehicle.year}) · ${vehicle.plate}',
                  ),
                if (invoice.mileageKm != null)
                  row(
                    l10n.labelMileageAtService,
                    format.mileage(invoice.mileageKm!),
                  ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(),
                for (final line in invoice.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.description.of(context),
                                style: text.bodyMedium,
                              ),
                              Text(
                                '${line.type == InvoiceLineType.service ? l10n.lineTypeService : l10n.lineTypePart}'
                                ' · ${AppFormat.integer(line.quantity, format.locale)}'
                                ' × ${format.money(line.unitPrice)}',
                                style: AppTypography.tabular(text.bodySmall),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          format.money(
                            InvoiceCalculator.lineTotal(
                              line.quantity,
                              line.unitPrice,
                            ),
                          ),
                          style: AppTypography.tabular(text.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.invoiceTotal, style: text.titleMedium),
                    ),
                    Text(
                      format.money(InvoiceCalculator.totalOf(invoice)),
                      style: AppTypography.tabular(text.titleLarge),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.demoInvoiceFootnote, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One invoice in a list.
class InvoiceListTile extends StatelessWidget {
  const InvoiceListTile({super.key, required this.invoice, this.onTap});

  final DemoInvoice invoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    return ListTile(
      onTap: onTap,
      leading: const AppIconView(AppIcon.invoice),
      title: Text(invoice.customerName.of(context)),
      subtitle: Text(
        '${invoice.number} · ${format.date(invoice.issuedAt)}',
        style: AppTypography.tabular(text.bodySmall),
      ),
      trailing: Text(
        format.money(InvoiceCalculator.totalOf(invoice)),
        style: AppTypography.tabular(text.titleSmall),
      ),
    );
  }
}
