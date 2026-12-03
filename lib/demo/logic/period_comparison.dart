import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_invoice.dart';
import 'business_metrics.dart';

/// Direction of a change, for arrows and colours (never colour alone).
enum ChangeDirection { up, down, flat, noBaseline }

/// A figure for the current period next to the same figure for the
/// previous, equivalent period. Presentation only: both values come from
/// the existing [BusinessMetrics] functions, unchanged.
@immutable
class PeriodChange {
  const PeriodChange({required this.current, required this.previous});

  final Money current;
  final Money previous;

  /// Signed change in percent, or null when there is nothing to compare
  /// against (previous value of zero).
  double? get percent => previous.piastres == 0
      ? null
      : (current.piastres - previous.piastres) / previous.piastres.abs() * 100;

  /// Changes that round to 0% count as flat.
  ChangeDirection get direction {
    final p = percent;
    if (p == null) return ChangeDirection.noBaseline;
    if (p.abs() < 0.5) return ChangeDirection.flat;
    return p > 0 ? ChangeDirection.up : ChangeDirection.down;
  }
}

/// Dashboard comparison of the selected period with the one before it.
@immutable
class PeriodComparison {
  const PeriodComparison({required this.grossSales, required this.partsProfit});

  final PeriodChange grossSales;

  /// Gross profit on parts only (not net profit), as in Reports.
  final PeriodChange partsProfit;

  /// The previous, equivalent window: the 30 or 90 days before the current
  /// window, or the same stretch of last year for "this year". Start is
  /// inclusive, end exclusive; calendar arithmetic keeps DST out of it.
  static (DateTime, DateTime) previousWindow(SalesPeriod period, DateTime now) {
    final start = BusinessMetrics.periodStart(period, now);
    return switch (period) {
      SalesPeriod.last30Days => (
        DateTime(start.year, start.month, start.day - 30),
        start,
      ),
      SalesPeriod.last90Days => (
        DateTime(start.year, start.month, start.day - 90),
        start,
      ),
      SalesPeriod.thisYear => (
        DateTime(now.year - 1),
        DateTime(now.year - 1, now.month, now.day + 1),
      ),
    };
  }

  static PeriodComparison of(
    Iterable<DemoInvoice> invoices,
    SalesPeriod period,
    DateTime now,
  ) {
    final current = BusinessMetrics.inPeriod(invoices, period, now).toList();
    final (start, end) = previousWindow(period, now);
    final previous = invoices
        .where((i) => !i.issuedAt.isBefore(start) && i.issuedAt.isBefore(end))
        .toList();
    return PeriodComparison(
      grossSales: PeriodChange(
        current: BusinessMetrics.grossSales(current),
        previous: BusinessMetrics.grossSales(previous),
      ),
      partsProfit: PeriodChange(
        current: BusinessMetrics.partsGrossProfit(current).grossProfit,
        previous: BusinessMetrics.partsGrossProfit(previous).grossProfit,
      ),
    );
  }
}

/// One calendar month of the dashboard chart.
@immutable
class MonthlyPerformance {
  const MonthlyPerformance({
    required this.month,
    required this.grossSales,
    required this.partsProfit,
  });

  /// First day of the month.
  final DateTime month;

  /// Gross sales against the month before (month-over-month).
  final PeriodChange grossSales;

  /// Gross profit on parts for the month (not net profit).
  final Money partsProfit;

  /// The last [months] calendar months, oldest first. Gross sales come from
  /// [BusinessMetrics.salesByMonth]; one extra month is read so the oldest
  /// shown month also has a month-over-month comparison.
  static List<MonthlyPerformance> lastMonths(
    Iterable<DemoInvoice> invoices,
    DateTime now, {
    int months = 6,
  }) {
    final sales = BusinessMetrics.salesByMonth(
      invoices,
      now,
      months: months + 1,
    );
    return [
      for (var i = 1; i < sales.length; i++)
        MonthlyPerformance(
          month: sales[i].month,
          grossSales: PeriodChange(
            current: sales[i].total,
            previous: sales[i - 1].total,
          ),
          partsProfit: BusinessMetrics.partsGrossProfit(
            invoices.where(
              (inv) =>
                  inv.issuedAt.year == sales[i].month.year &&
                  inv.issuedAt.month == sales[i].month.month,
            ),
          ).grossProfit,
        ),
    ];
  }
}
