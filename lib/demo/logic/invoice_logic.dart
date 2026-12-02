import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_invoice.dart';
import '../models/localized_text.dart';

/// One line of an invoice that has not been confirmed yet.
@immutable
class InvoiceLineDraft {
  const InvoiceLineDraft({
    required this.type,
    required this.itemId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.unitCost,
    this.priceEditable = false,
    this.isMaintenance = false,
  });

  final InvoiceLineType type;
  final String itemId;
  final LocalizedText description;
  final int quantity;
  final Money unitPrice;
  final Money? unitCost;

  /// Only variable-price services allow the price to be changed.
  final bool priceEditable;

  /// Whether this line counts as maintenance work for vehicle history.
  final bool isMaintenance;

  Money get total => InvoiceCalculator.lineTotal(quantity, unitPrice);

  /// Selling below cost is allowed, but the UI must warn about it.
  bool get isBelowCost => unitCost != null && unitPrice < unitCost!;

  InvoiceLineDraft copyWith({int? quantity, Money? unitPrice}) {
    return InvoiceLineDraft(
      type: type,
      itemId: itemId,
      description: description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost,
      priceEditable: priceEditable,
      isMaintenance: isMaintenance,
    );
  }

  DemoInvoiceLine toLine() => DemoInvoiceLine(
    type: type,
    itemId: itemId,
    description: description,
    quantity: quantity,
    unitPrice: unitPrice,
    unitCost: unitCost,
  );
}

/// Everything needed to create a demo invoice.
///
/// [draftId] works as an idempotency key: confirming the same draft twice
/// creates only one invoice (DEMO_IMPLEMENTATION.md §7).
@immutable
class InvoiceDraft {
  const InvoiceDraft({
    required this.draftId,
    required this.businessId,
    required this.customerName,
    required this.lines,
    this.customerId,
    this.vehicleId,
    this.mileageKm,
  });

  final String draftId;
  final String businessId;
  final String? customerId;
  final LocalizedText customerName;
  final String? vehicleId;
  final int? mileageKm;
  final List<InvoiceLineDraft> lines;
}

/// Deterministic invoice arithmetic. No discounts or tax in the demo.
abstract final class InvoiceCalculator {
  static Money lineTotal(int quantity, Money unitPrice) => unitPrice * quantity;

  static Money totalOfDrafts(Iterable<InvoiceLineDraft> lines) =>
      Money.sum(lines.map((l) => l.total));

  static Money totalOf(DemoInvoice invoice) =>
      Money.sum(invoice.lines.map((l) => lineTotal(l.quantity, l.unitPrice)));

  /// Product quantities per product id (the same product may appear on more
  /// than one line).
  static Map<String, int> productQuantities(Iterable<InvoiceLineDraft> lines) {
    final result = <String, int>{};
    for (final line in lines) {
      if (line.type != InvoiceLineType.product) continue;
      result[line.itemId] = (result[line.itemId] ?? 0) + line.quantity;
    }
    return result;
  }
}

enum InvoiceIssueType {
  missingCustomer,
  noLines,
  invalidQuantity,
  invalidPrice,
  missingMileage,
  mileageBelowRecorded,
  insufficientStock,
  unknownItem,
}

@immutable
class InvoiceIssue {
  const InvoiceIssue(this.type, {this.itemId});

  final InvoiceIssueType type;

  /// Product id for stock issues.
  final String? itemId;

  @override
  bool operator ==(Object other) =>
      other is InvoiceIssue && other.type == type && other.itemId == itemId;

  @override
  int get hashCode => Object.hash(type, itemId);

  @override
  String toString() => 'InvoiceIssue($type, $itemId)';
}

/// Thrown by the repository when a draft cannot be confirmed. Nothing is
/// changed when this is thrown.
class InvoiceRejected implements Exception {
  const InvoiceRejected(this.issues);

  final List<InvoiceIssue> issues;

  @override
  String toString() => 'InvoiceRejected($issues)';
}

abstract final class InvoiceValidator {
  /// Returns every problem with [draft]; empty means it can be confirmed.
  ///
  /// [stockOf] returns available stock for a product id, or null if the
  /// product does not exist. [recordedMileage] is the selected vehicle's
  /// last known mileage.
  static List<InvoiceIssue> validate(
    InvoiceDraft draft, {
    required int? Function(String productId) stockOf,
    int? recordedMileage,
  }) {
    final issues = <InvoiceIssue>[];

    if (draft.customerId == null && draft.customerName.en.trim().isEmpty) {
      issues.add(const InvoiceIssue(InvoiceIssueType.missingCustomer));
    }
    if (draft.lines.isEmpty) {
      issues.add(const InvoiceIssue(InvoiceIssueType.noLines));
    }
    if (draft.lines.any((l) => l.quantity < 1)) {
      issues.add(const InvoiceIssue(InvoiceIssueType.invalidQuantity));
    }
    if (draft.lines.any((l) => !(l.unitPrice > Money.zero))) {
      issues.add(const InvoiceIssue(InvoiceIssueType.invalidPrice));
    }
    if (draft.vehicleId != null) {
      final mileage = draft.mileageKm;
      if (mileage == null) {
        issues.add(const InvoiceIssue(InvoiceIssueType.missingMileage));
      } else if (recordedMileage != null && mileage < recordedMileage) {
        issues.add(const InvoiceIssue(InvoiceIssueType.mileageBelowRecorded));
      }
    }
    InvoiceCalculator.productQuantities(draft.lines).forEach((id, quantity) {
      final available = stockOf(id);
      if (available == null) {
        issues.add(InvoiceIssue(InvoiceIssueType.unknownItem, itemId: id));
      } else if (quantity > available) {
        issues.add(
          InvoiceIssue(InvoiceIssueType.insufficientStock, itemId: id),
        );
      }
    });
    return issues;
  }
}

/// What happened to the customer's AutoTeil vehicle history.
enum HistoryOutcome {
  /// An entry was added: linked customer, approved consent, maintenance work.
  added,

  /// Linked customer with maintenance work, but consent is not approved:
  /// the invoice stays in the center's own records only.
  withheldNoConsent,

  /// No history applies (walk-in, no vehicle, no AutoTeil account, or no
  /// maintenance line).
  notApplicable,
}

/// Outcome of confirming a demo invoice.
@immutable
class InvoiceResult {
  const InvoiceResult({required this.invoice, required this.history});

  final DemoInvoice invoice;
  final HistoryOutcome history;

  bool get historyAdded => history == HistoryOutcome.added;
}
