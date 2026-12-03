import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/logic/business_metrics.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../inventory/inventory_screen.dart';
import '../invoices/invoice_preview.dart';
import '../invoices/invoice_screens.dart';
import '../shared/business_labels.dart';
import '../reports/reports_screen.dart';
import 'performance_section.dart';
import '../../../core/widgets/glass_card.dart';

/// Business dashboard for service centers and parts stores (a store shows
/// products instead of customers). Every figure is derived from local invoices
/// and stock, so it updates after a demo invoice is confirmed.
class ServiceCenterDashboardScreen extends StatefulWidget {
  const ServiceCenterDashboardScreen({super.key, required this.businessId});

  final String businessId;

  @override
  State<ServiceCenterDashboardScreen> createState() =>
      _ServiceCenterDashboardScreenState();
}

class _ServiceCenterDashboardScreenState
    extends State<ServiceCenterDashboardScreen> {
  SalesPeriod _period = SalesPeriod.last30Days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final business = data.businessById(widget.businessId)!;
    final now = data.now();
    final invoices = data.invoicesOf(business.id);
    final periodInvoices = BusinessMetrics.inPeriod(
      invoices,
      _period,
      now,
    ).toList();
    final products = data.productsOf(business.id);
    final lowStock = products.where((p) => p.isLowStock).toList();
    final format = AppFormat.of(context);
    final colors = AutoTeilColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(business.name),
      ),
      body: PageBody(
        maxWidth: 960,
        children: [
          _BranchHeader(business: business),
          const SizedBox(height: AppSpacing.md),
          _DashboardActions(businessId: business.id),
          const SizedBox(height: AppSpacing.lg),
          SegmentedButton<SalesPeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: SalesPeriod.last30Days,
                label: Text(l10n.periodLast30Days),
              ),
              ButtonSegment(
                value: SalesPeriod.last90Days,
                label: Text(l10n.periodLast90Days),
              ),
              ButtonSegment(
                value: SalesPeriod.thisYear,
                label: Text(l10n.periodThisYear),
              ),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          PerformanceSection(invoices: invoices, period: _period, now: now),
          const SizedBox(height: AppSpacing.lg),
          MetricGrid(
            children: [
              MetricCard(
                label: l10n.metricInvoices,
                value: AppFormat.integer(periodInvoices.length, format.locale),
                icon: Icons.receipt_long_outlined,
              ),
              // Stores have no customer records; show the product count.
              if (business.type == BusinessType.partsStore)
                MetricCard(
                  label: l10n.metricProducts,
                  value: AppFormat.integer(products.length, format.locale),
                  icon: Icons.inventory_2_outlined,
                )
              else
                MetricCard(
                  label: l10n.metricCustomers,
                  value: AppFormat.integer(
                    data.customersOf(business.id).length,
                    format.locale,
                  ),
                  icon: Icons.people_outline,
                ),
              MetricCard(
                label: l10n.metricLowStock,
                value: AppFormat.integer(lowStock.length, format.locale),
                icon: Icons.warning_amber_rounded,
                highlight: lowStock.isEmpty ? colors.success : colors.warning,
              ),
            ],
          ),
          SectionHeader(l10n.lowStockAlerts),
          if (lowStock.isEmpty)
            Text(l10n.noLowStock, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < lowStock.length; i++) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(lowStock[i].name.of(context)),
                      subtitle: Text(
                        l10n.quantityInStock(
                          AppFormat.integer(
                            lowStock[i].quantity,
                            format.locale,
                          ),
                        ),
                      ),
                      trailing: StockBadge(product: lowStock[i]),
                      onTap: () => openProduct(context, lowStock[i]),
                    ),
                  ],
                ],
              ),
            ),
          SectionHeader(l10n.recentInvoices),
          if (invoices.isEmpty)
            Text(l10n.noInvoicesBody, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, invoice) in invoices.take(5).indexed) ...[
                    if (i > 0) const Divider(),
                    InvoiceListTile(
                      invoice: invoice,
                      onTap: () => openInvoice(context, invoice),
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

/// Primary dashboard actions: create an invoice and open Reports. Side by
/// side when there is room, stacked full-width on phones.
class _DashboardActions extends StatelessWidget {
  const _DashboardActions({required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final invoice = FilledButton.icon(
      onPressed: () => openCreateInvoice(context, businessId: businessId),
      icon: const Icon(Icons.add),
      label: Text(l10n.newDemoInvoice),
    );
    final reports = OutlinedButton.icon(
      onPressed: () => openReports(context, businessId: businessId),
      icon: const Icon(Icons.bar_chart_outlined),
      label: Text(l10n.navReports),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 420
          ? Row(
              children: [
                Expanded(child: invoice),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: reports),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                invoice,
                const SizedBox(height: AppSpacing.sm),
                reports,
              ],
            ),
    );
  }
}

class _BranchHeader extends StatelessWidget {
  const _BranchHeader({required this.business});

  final DemoBusiness business;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        StatusBadge(
          label: '${l10n.labelBranch}: ${l10n.demoBranchName}',
          tone: StatusTone.info,
          icon: Icons.store_mall_directory_outlined,
        ),
        StatusBadge(
          label: business.area.of(context),
          icon: Icons.place_outlined,
        ),
      ],
    );
  }
}
