import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/logic/invoice_logic.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

InvoiceLineDraft _service(String id, int egp, {int qty = 1}) =>
    InvoiceLineDraft(
      type: InvoiceLineType.service,
      itemId: id,
      description: LocalizedText.same(id),
      quantity: qty,
      unitPrice: Money.egp(egp),
      isMaintenance: true,
    );

InvoiceLineDraft _product(String id, int egp, {int qty = 1}) =>
    InvoiceLineDraft(
      type: InvoiceLineType.product,
      itemId: id,
      description: LocalizedText.same(id),
      quantity: qty,
      unitPrice: Money.egp(egp),
      unitCost: Money.egp(egp ~/ 2),
    );

InvoiceDraft _draft({
  List<InvoiceLineDraft> lines = const [],
  String? customerId = 'c1',
  String customerName = '',
  String? vehicleId,
  int? mileage,
}) => InvoiceDraft(
  draftId: 'd1',
  businessId: 'b1',
  customerId: customerId,
  customerName: LocalizedText.same(customerName),
  vehicleId: vehicleId,
  mileageKm: mileage,
  lines: lines,
);

void main() {
  group('InvoiceCalculator', () {
    test('line total is quantity × unit price', () {
      expect(
        InvoiceCalculator.lineTotal(3, const Money.piastres(1999)),
        const Money.piastres(5997),
      );
      expect(_product('p', 1600, qty: 2).total, const Money.egp(3200));
    });

    test('mixed service and product invoice total', () {
      final lines = [
        _service('periodic', 2500),
        _product('oil', 1600, qty: 2),
        _product('filter', 380),
      ];
      expect(InvoiceCalculator.totalOfDrafts(lines), const Money.egp(6080));
    });

    test('total of a saved invoice matches its lines', () {
      final invoice = DemoInvoice(
        id: 'i',
        number: 'n',
        businessId: 'b',
        customerName: const LocalizedText.same('x'),
        issuedAt: DateTime(2026),
        lines: [
          _service('s', 450).toLine(),
          _product('p', 320, qty: 3).toLine(),
        ],
      );
      expect(InvoiceCalculator.totalOf(invoice), const Money.egp(1410));
    });

    test('product quantities are merged per product; services ignored', () {
      final quantities = InvoiceCalculator.productQuantities([
        _product('oil', 1, qty: 2),
        _service('s', 1),
        _product('oil', 1, qty: 3),
        _product('filter', 1),
      ]);
      expect(quantities, {'oil': 5, 'filter': 1});
    });
  });

  group('InvoiceValidator', () {
    List<InvoiceIssueType> issues(InvoiceDraft d, {int? recorded}) =>
        InvoiceValidator.validate(
          d,
          stockOf: (id) => id == 'oil' ? 2 : null,
          recordedMileage: recorded,
        ).map((i) => i.type).toList();

    test('valid mixed draft has no issues', () {
      expect(
        issues(_draft(lines: [_service('s', 100), _product('oil', 10)])),
        isEmpty,
      );
    });

    test('requires a customer or a walk-in name', () {
      expect(
        issues(_draft(customerId: null, lines: [_service('s', 1)])),
        contains(InvoiceIssueType.missingCustomer),
      );
      expect(
        issues(
          _draft(
            customerId: null,
            customerName: 'Walk-in',
            lines: [_service('s', 1)],
          ),
        ),
        isNot(contains(InvoiceIssueType.missingCustomer)),
      );
    });

    test('requires at least one line', () {
      expect(issues(_draft()), contains(InvoiceIssueType.noLines));
    });

    test('rejects zero quantity and non-positive prices', () {
      expect(
        issues(_draft(lines: [_service('s', 100, qty: 0)])),
        contains(InvoiceIssueType.invalidQuantity),
      );
      expect(
        issues(_draft(lines: [_service('s', 0)])),
        contains(InvoiceIssueType.invalidPrice),
      );
    });

    test('rejects more stock than available, across merged lines', () {
      expect(
        issues(
          _draft(lines: [_product('oil', 10), _product('oil', 10, qty: 2)]),
        ),
        contains(InvoiceIssueType.insufficientStock),
      );
    });

    test('rejects unknown products', () {
      expect(
        issues(_draft(lines: [_product('ghost', 10)])),
        contains(InvoiceIssueType.unknownItem),
      );
    });

    test('selling below cost is flagged but never rejected', () {
      final loss = _product(
        'oil',
        100,
      ).copyWith(unitPrice: const Money.egp(40));
      expect(loss.isBelowCost, isTrue);
      expect(_product('oil', 100).isBelowCost, isFalse);
      expect(_service('s', 100).isBelowCost, isFalse, reason: 'no cost');
      expect(issues(_draft(lines: [loss])), isEmpty);
    });

    test('vehicle requires mileage not below the recorded value', () {
      final lines = [_service('s', 1)];
      expect(
        issues(_draft(lines: lines, vehicleId: 'v'), recorded: 1000),
        contains(InvoiceIssueType.missingMileage),
      );
      expect(
        issues(
          _draft(lines: lines, vehicleId: 'v', mileage: 999),
          recorded: 1000,
        ),
        contains(InvoiceIssueType.mileageBelowRecorded),
      );
      expect(
        issues(
          _draft(lines: lines, vehicleId: 'v', mileage: 1000),
          recorded: 1000,
        ),
        isEmpty,
      );
    });
  });
}
