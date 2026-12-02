import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_catalog.dart';
import '../models/demo_invoice.dart';
import '../models/localized_text.dart';
import 'invoice_logic.dart';

/// Dashboard period options.
enum SalesPeriod { last30Days, last90Days, thisYear }

@immutable
class MonthlySales {
  const MonthlySales(this.month, this.total);

  /// First day of the month.
  final DateTime month;
  final Money total;
}

@immutable
class ProductMovement {
  const ProductMovement({
    required this.product,
    required this.unitsSold,
    required this.adjusted,
  });

  final DemoProduct product;
  final int unitsSold;

  /// Net manual adjustment (positive or negative).
  final int adjusted;
}

@immutable
class RankedItem {
  const RankedItem(this.name, this.count, this.revenue);

  final LocalizedText name;

  /// Times performed (services) or units sold (products).
  final int count;
  final Money revenue;
}

/// Gross profit on parts only: parts revenue minus parts purchase cost.
/// Service labour has no recorded cost and is reported separately. This is
/// NOT net profit (DEMO_SCOPE.md §5.1, PRD §7.5).
@immutable
class PartsGrossProfit {
  const PartsGrossProfit({
    required this.partsRevenue,
    required this.partsCost,
    required this.serviceRevenue,
  });

  final Money partsRevenue;
  final Money partsCost;
  final Money serviceRevenue;

  Money get grossProfit => partsRevenue - partsCost;
}

/// All dashboard and report figures are derived from saved invoices, never
/// hardcoded (DEMO_IMPLEMENTATION.md §7).
abstract final class BusinessMetrics {
  /// Inclusive start of [period] relative to [now].
  static DateTime periodStart(SalesPeriod period, DateTime now) {
    // Calendar arithmetic (not Duration) so DST changes cannot shift days.
    return switch (period) {
      SalesPeriod.last30Days => DateTime(now.year, now.month, now.day - 29),
      SalesPeriod.last90Days => DateTime(now.year, now.month, now.day - 89),
      SalesPeriod.thisYear => DateTime(now.year),
    };
  }

  static Iterable<DemoInvoice> inPeriod(
    Iterable<DemoInvoice> invoices,
    SalesPeriod period,
    DateTime now,
  ) {
    final start = periodStart(period, now);
    return invoices.where((i) => !i.issuedAt.isBefore(start));
  }

  static Money grossSales(Iterable<DemoInvoice> invoices) =>
      Money.sum(invoices.map(InvoiceCalculator.totalOf));

  /// Gross sales for each of the last [months] calendar months, oldest first.
  static List<MonthlySales> salesByMonth(
    Iterable<DemoInvoice> invoices,
    DateTime now, {
    int months = 6,
  }) {
    return [
      for (var offset = months - 1; offset >= 0; offset--)
        () {
          final month = DateTime(now.year, now.month - offset);
          final total = grossSales(
            invoices.where(
              (i) =>
                  i.issuedAt.year == month.year &&
                  i.issuedAt.month == month.month,
            ),
          );
          return MonthlySales(month, total);
        }(),
    ];
  }

  static List<DemoInvoice> newestFirst(Iterable<DemoInvoice> invoices) =>
      invoices.toList()..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));

  static PartsGrossProfit partsGrossProfit(Iterable<DemoInvoice> invoices) {
    var revenue = Money.zero;
    var cost = Money.zero;
    var services = Money.zero;
    for (final line in invoices.expand((i) => i.lines)) {
      final total = InvoiceCalculator.lineTotal(line.quantity, line.unitPrice);
      if (line.type == InvoiceLineType.product) {
        revenue += total;
        cost += (line.unitCost ?? Money.zero) * line.quantity;
      } else {
        services += total;
      }
    }
    return PartsGrossProfit(
      partsRevenue: revenue,
      partsCost: cost,
      serviceRevenue: services,
    );
  }

  static List<ProductMovement> productMovement(
    Iterable<DemoProduct> products,
    Iterable<DemoInvoice> invoices,
    Iterable<DemoStockAdjustment> adjustments,
  ) {
    final sold = <String, int>{};
    for (final line in invoices.expand((i) => i.lines)) {
      if (line.type != InvoiceLineType.product) continue;
      sold[line.itemId] = (sold[line.itemId] ?? 0) + line.quantity;
    }
    final adjusted = <String, int>{};
    for (final a in adjustments) {
      adjusted[a.productId] = (adjusted[a.productId] ?? 0) + a.quantityDelta;
    }
    return [
      for (final p in products)
        ProductMovement(
          product: p,
          unitsSold: sold[p.id] ?? 0,
          adjusted: adjusted[p.id] ?? 0,
        ),
    ];
  }

  /// Services ranked by times performed, or products by units sold.
  static List<RankedItem> topItems(
    Iterable<DemoInvoice> invoices,
    InvoiceLineType type, {
    int limit = 5,
  }) {
    final names = <String, LocalizedText>{};
    final counts = <String, int>{};
    final revenue = <String, Money>{};
    for (final line in invoices.expand((i) => i.lines)) {
      if (line.type != type) continue;
      names[line.itemId] = line.description;
      counts[line.itemId] = (counts[line.itemId] ?? 0) + line.quantity;
      revenue[line.itemId] =
          (revenue[line.itemId] ?? Money.zero) +
          InvoiceCalculator.lineTotal(line.quantity, line.unitPrice);
    }
    final ids = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : revenue[b]!.compareTo(revenue[a]!);
      });
    return [
      for (final id in ids.take(limit))
        RankedItem(names[id]!, counts[id]!, revenue[id]!),
    ];
  }
}
