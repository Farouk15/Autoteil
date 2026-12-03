import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format/formatters.dart';
import '../../../core/format/money.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/bar_chart.dart';
import '../../../core/widgets/layout.dart';
import '../../../demo/logic/business_metrics.dart';
import '../../../demo/models/demo_business.dart';
import '../../../demo/models/demo_invoice.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import '../../../core/widgets/glass_card.dart';

/// Opens Reports from the dashboard shortcut (its only entry point).
void openReports(BuildContext context, {required String businessId}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReportsScreen(businessId: businessId),
    ),
  );
}

/// Small set of understandable demo reports (DEMO_SCOPE.md §5.6). No
/// accounting and no net profit.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;
    final invoices = data.invoicesOf(businessId);
    // Parts stores sell products only, so service figures are omitted.
    final productsOnly =
        data.businessById(businessId)?.type == BusinessType.partsStore;
    final now = data.now();
    final monthly = BusinessMetrics.salesByMonth(invoices, now);
    final sixMonthTotal = Money.sum(monthly.map((m) => m.total));
    final profit = BusinessMetrics.partsGrossProfit(invoices);
    final movement = BusinessMetrics.productMovement(
      data.productsOf(businessId),
      invoices,
      data.stockAdjustmentsOf(businessId),
    );
    final topServices = BusinessMetrics.topItems(
      invoices,
      InvoiceLineType.service,
    );
    final topProducts = BusinessMetrics.topItems(
      invoices,
      InvoiceLineType.product,
    );
    final monthFormat = DateFormat.MMM(format.locale.toLanguageTag());
    String n(int v) => AppFormat.integer(v, format.locale);

    Widget amountRow(String label, String value, {bool strong = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: Text(label, style: text.bodyMedium)),
              Text(
                value,
                style: AppTypography.tabular(
                  strong ? text.titleMedium : text.bodyMedium,
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navReports)),
      body: PageBody(
        maxWidth: 960,
        children: [
          Text(l10n.reportsNote, style: text.bodySmall),
          SectionHeader(l10n.reportGrossSalesByMonth),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SimpleBarChart(
                  data: [
                    for (final m in monthly)
                      BarDatum(
                        label: monthFormat.format(m.month),
                        value: m.total.piastres.toDouble(),
                        valueLabel: format.money(m.total),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final m in monthly.reversed)
                  amountRow(monthFormat.format(m.month), format.money(m.total)),
                const Divider(),
                amountRow(
                  l10n.reportTotalSixMonths,
                  format.money(sixMonthTotal),
                  strong: true,
                ),
              ],
            ),
          ),
          SectionHeader(l10n.reportPartsGrossProfit),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                amountRow(
                  l10n.reportPartsRevenue,
                  format.money(profit.partsRevenue),
                ),
                amountRow(l10n.reportPartsCost, format.money(profit.partsCost)),
                const Divider(),
                amountRow(
                  l10n.reportPartsGrossProfit,
                  format.money(profit.grossProfit),
                  strong: true,
                ),
                if (!productsOnly)
                  amountRow(
                    l10n.reportServiceRevenue,
                    format.money(profit.serviceRevenue),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.reportGrossProfitExplanation, style: text.bodySmall),
              ],
            ),
          ),
          SectionHeader(l10n.reportProductMovement),
          GlassCard(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, m) in movement.indexed) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    title: Text(m.product.name.of(context)),
                    subtitle: Text(
                      '${l10n.reportSold}: ${n(m.unitsSold)} · '
                      '${l10n.reportAdjusted}: ${m.adjusted > 0 ? '+' : ''}${n(m.adjusted)} · '
                      '${l10n.reportInStock}: ${n(m.product.quantity)}',
                      style: AppTypography.tabular(text.bodySmall),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!productsOnly) ...[
            SectionHeader(l10n.reportTopServices),
            _RankedList(
              items: topServices,
              countText: (c) => l10n.timesCount(c),
            ),
          ],
          SectionHeader(l10n.reportTopProducts),
          _RankedList(items: topProducts, countText: (c) => l10n.unitsCount(c)),
        ],
      ),
    );
  }
}

class _RankedList extends StatelessWidget {
  const _RankedList({required this.items, required this.countText});

  final List<RankedItem> items;
  final String Function(int count) countText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final format = AppFormat.of(context);
    if (items.isEmpty) {
      return Text(
        AppLocalizations.of(context).noReportData,
        style: text.bodySmall,
      );
    }
    return GlassCard(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(),
            ListTile(
              leading: CircleAvatar(
                radius: 14,
                child: Text(AppFormat.integer(i + 1, format.locale)),
              ),
              title: Text(item.name.of(context)),
              subtitle: Text(countText(item.count)),
              trailing: Text(
                format.money(item.revenue),
                style: AppTypography.tabular(text.titleSmall),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
