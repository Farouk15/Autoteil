import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/business_metrics.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expected values are computed by hand from demo_seed_data.dart with
/// "today" = 15 June 2026.
void main() {
  final today = DateTime(2026, 6, 15);
  final repo = InMemoryDemoRepository(clock: () => today);
  final invoices = repo.invoicesOf(DemoIds.apex);

  Money salesIn(SalesPeriod p) =>
      BusinessMetrics.grossSales(BusinessMetrics.inPeriod(invoices, p, today));

  test('gross sales per period', () {
    expect(salesIn(SalesPeriod.last30Days), const Money.egp(3230));
    expect(salesIn(SalesPeriod.last90Days), const Money.egp(11860));
    expect(salesIn(SalesPeriod.thisYear), const Money.egp(19140));
  });

  test('period start dates', () {
    expect(
      BusinessMetrics.periodStart(SalesPeriod.last30Days, today),
      DateTime(2026, 5, 17),
    );
    expect(
      BusinessMetrics.periodStart(SalesPeriod.thisYear, today),
      DateTime(2026),
    );
  });

  test('sales by month covers the last six months, oldest first', () {
    final months = BusinessMetrics.salesByMonth(invoices, today);
    expect(months.map((m) => m.month.month), [1, 2, 3, 4, 5, 6]);
    expect(months.map((m) => m.total.piastres ~/ 100), [
      0,
      4480,
      2800,
      2430,
      6200,
      3230,
    ]);
  });

  test('sales by month handles year boundaries', () {
    final months = BusinessMetrics.salesByMonth(
      const [],
      DateTime(2026, 2, 10),
    );
    expect(months.first.month, DateTime(2025, 9));
    expect(months.last.month, DateTime(2026, 2));
  });

  test('gross profit on parts excludes service revenue', () {
    final profit = BusinessMetrics.partsGrossProfit(invoices);
    expect(profit.partsRevenue, const Money.egp(12240));
    expect(profit.partsCost, const Money.egp(8610));
    expect(profit.grossProfit, const Money.egp(3630));
    expect(profit.serviceRevenue, const Money.egp(6900));
    expect(
      profit.partsRevenue + profit.serviceRevenue,
      BusinessMetrics.grossSales(invoices),
    );
  });

  test('most frequent services and top-selling parts', () {
    final services = BusinessMetrics.topItems(
      invoices,
      InvoiceLineType.service,
    );
    expect(services.first.name.en, 'Periodic maintenance');
    expect(services.first.count, 2);

    final parts = BusinessMetrics.topItems(invoices, InvoiceLineType.product);
    expect(parts.map((p) => (p.name.en, p.count)), [
      ('Oil filter', 3),
      ('Front suspension link', 2), // ties broken by revenue
      ('Engine oil 5W-40 (4L)', 2),
      ('Front brake pads', 1),
    ]);
  });

  test('product movement combines sales and manual adjustments', () {
    final local = InMemoryDemoRepository(clock: () => today);
    local.adjustStock(
      productId: 'prd-apex-filter',
      quantityDelta: -1,
      reason: 'Damaged item',
    );
    final movement = BusinessMetrics.productMovement(
      local.productsOf(DemoIds.apex),
      local.invoicesOf(DemoIds.apex),
      local.stockAdjustmentsOf(DemoIds.apex),
    );
    final filter = movement.firstWhere(
      (m) => m.product.id == 'prd-apex-filter',
    );
    expect(filter.unitsSold, 3);
    expect(filter.adjusted, -1);
    expect(filter.product.quantity, 10);
  });

  test('newestFirst orders invoices by date', () {
    final ordered = BusinessMetrics.newestFirst(invoices.reversed);
    expect(ordered.first.issuedAt.isAfter(ordered.last.issuedAt), isTrue);
  });
}
