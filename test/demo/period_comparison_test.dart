import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/business_metrics.dart';
import 'package:autoteil/demo/logic/period_comparison.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);
  final repo = InMemoryDemoRepository(clock: () => now);

  PeriodChange change(int current, int previous) =>
      PeriodChange(current: Money.egp(current), previous: Money.egp(previous));

  group('PeriodChange', () {
    test('percent and direction', () {
      expect(change(120, 100).percent, closeTo(20, 1e-9));
      expect(change(120, 100).direction, ChangeDirection.up);
      expect(change(75, 100).percent, closeTo(-25, 1e-9));
      expect(change(75, 100).direction, ChangeDirection.down);
      expect(change(1000, 1000).direction, ChangeDirection.flat);
      // Rounds to 0% → flat, never "up 0%".
      expect(
        PeriodChange(
          current: const Money.piastres(100400),
          previous: const Money.egp(1000),
        ).direction,
        ChangeDirection.flat,
      );
    });

    test('no previous value means nothing to compare', () {
      expect(change(500, 0).percent, isNull);
      expect(change(500, 0).direction, ChangeDirection.noBaseline);
      expect(change(0, 0).direction, ChangeDirection.noBaseline);
    });

    test('a negative previous value still gives the right sign', () {
      // From a loss of 100 to a profit of 50 is an improvement.
      expect(change(50, -100).direction, ChangeDirection.up);
    });
  });

  group('previous window', () {
    test('30 and 90 days end where the current period starts', () {
      for (final (period, days) in [
        (SalesPeriod.last30Days, 30),
        (SalesPeriod.last90Days, 90),
      ]) {
        final start = BusinessMetrics.periodStart(period, now);
        final (prevStart, prevEnd) = PeriodComparison.previousWindow(
          period,
          now,
        );
        expect(prevEnd, start);
        expect(prevStart, DateTime(start.year, start.month, start.day - days));
      }
    });

    test('this year compares with the same stretch of last year', () {
      final (start, end) = PeriodComparison.previousWindow(
        SalesPeriod.thisYear,
        now,
      );
      expect(start, DateTime(2025));
      expect(end, DateTime(2025, 6, 16));
    });
  });

  group('built on the unchanged BusinessMetrics figures', () {
    final invoices = repo.invoicesOf(DemoIds.apex);

    test('current values equal the existing dashboard and report figures', () {
      for (final period in SalesPeriod.values) {
        final inPeriod = BusinessMetrics.inPeriod(invoices, period, now);
        final c = PeriodComparison.of(invoices, period, now);
        expect(c.grossSales.current, BusinessMetrics.grossSales(inPeriod));
        expect(
          c.partsProfit.current,
          BusinessMetrics.partsGrossProfit(inPeriod).grossProfit,
        );
      }
    });

    test('previous values come from the previous window only', () {
      final c = PeriodComparison.of(invoices, SalesPeriod.last30Days, now);
      final (start, end) = PeriodComparison.previousWindow(
        SalesPeriod.last30Days,
        now,
      );
      final previous = invoices.where(
        (i) => !i.issuedAt.isBefore(start) && i.issuedAt.isBefore(end),
      );
      expect(previous, isNotEmpty); // seed has a sale 33 days ago
      expect(c.grossSales.previous, BusinessMetrics.grossSales(previous));
      expect(c.grossSales.current, const Money.egp(3230));
      expect(c.grossSales.direction, isNot(ChangeDirection.noBaseline));
    });

    test('no sales last year: this-year comparison has no baseline', () {
      final c = PeriodComparison.of(invoices, SalesPeriod.thisYear, now);
      expect(c.grossSales.direction, ChangeDirection.noBaseline);
    });

    test('monthly sales equal salesByMonth; profit per month adds up', () {
      final months = MonthlyPerformance.lastMonths(invoices, now);
      final byMonth = BusinessMetrics.salesByMonth(invoices, now);
      expect(months, hasLength(6));
      for (var i = 0; i < 6; i++) {
        expect(months[i].month, byMonth[i].month);
        expect(months[i].grossSales.current, byMonth[i].total);
      }
      // Month-over-month: each month's "previous" is the month before.
      for (var i = 1; i < 6; i++) {
        expect(months[i].grossSales.previous, months[i - 1].grossSales.current);
      }
      final shown = invoices.where(
        (i) => !i.issuedAt.isBefore(months.first.month),
      );
      expect(
        Money.sum(months.map((m) => m.partsProfit)),
        BusinessMetrics.partsGrossProfit(shown).grossProfit,
      );
    });

    test('works for a products-only store', () {
      final store = repo.invoicesOf(DemoIds.autoHub);
      final c = PeriodComparison.of(store, SalesPeriod.last90Days, now);
      expect(
        c.grossSales.current,
        BusinessMetrics.grossSales(
          BusinessMetrics.inPeriod(store, SalesPeriod.last90Days, now),
        ),
      );
      expect(
        store.every(
          (i) => i.lines.every((l) => l.type == InvoiceLineType.product),
        ),
        isTrue,
      );
    });
  });
}
