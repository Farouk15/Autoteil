import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/business_metrics.dart';
import 'package:autoteil/demo/logic/invoice_logic.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:autoteil/demo/models/demo_maintenance.dart';
import 'package:autoteil/demo/models/demo_people.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

const apex = DemoIds.apex;
const linkedCustomer = 'cust-apex-1'; // Youssef Adel, BMW 320i
const unlinkedCustomer = 'cust-apex-2'; // Mariam Hassan, Mercedes C200

void main() {
  final today = DateTime(2026, 6, 15, 10);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  /// The center requests access and the customer approves it.
  void approveAccess(String customerId) {
    repo.requestConsent(customerId);
    repo.respondToAccessRequest(customerId, approve: true);
  }

  InvoiceLineDraft serviceLine(String id) {
    final s = repo.serviceById(id)!;
    return InvoiceLineDraft(
      type: InvoiceLineType.service,
      itemId: s.id,
      description: s.name,
      quantity: 1,
      unitPrice: s.indicativePrice,
      isMaintenance: s.isMaintenance,
    );
  }

  InvoiceLineDraft productLine(String id, int qty) {
    final p = repo.productById(id)!;
    return InvoiceLineDraft(
      type: InvoiceLineType.product,
      itemId: p.id,
      description: p.name,
      quantity: qty,
      unitPrice: p.sellingPrice,
      unitCost: p.purchaseCost,
    );
  }

  InvoiceDraft mixedDraft({
    String draftId = 'draft-1',
    String customerId = linkedCustomer,
    String vehicleId = DemoIds.bmw,
    int mileage = 69000,
    int oilQty = 2,
  }) => InvoiceDraft(
    draftId: draftId,
    businessId: apex,
    customerId: customerId,
    customerName: repo.customerById(customerId)!.name,
    vehicleId: vehicleId,
    mileageKm: mileage,
    lines: [
      serviceLine('svc-apex-periodic'),
      productLine('prd-apex-oil', oilQty),
    ],
  );

  int stock(String id) => repo.productById(id)!.quantity;

  test('mixed invoice is saved with a sequential demo number', () {
    final before = repo.invoicesOf(apex).length;
    final result = repo.createInvoice(mixedDraft());

    expect(repo.invoicesOf(apex).length, before + 1);
    expect(repo.invoicesOf(apex).first.id, result.invoice.id);
    expect(result.invoice.number, 'DEMO-APX-0007');
    expect(result.invoice.issuedAt, today);
    // 2,500 periodic + 2 × 1,600 oil.
    expect(InvoiceCalculator.totalOf(result.invoice), const Money.egp(5700));
  });

  test('confirmation deducts product stock only', () {
    final oil = stock('prd-apex-oil');
    final filter = stock('prd-apex-filter');
    repo.createInvoice(mixedDraft(oilQty: 3));
    expect(stock('prd-apex-oil'), oil - 3);
    expect(stock('prd-apex-filter'), filter);
  });

  test('dashboard metrics are derived from the saved invoice', () {
    final invoicesBefore = BusinessMetrics.inPeriod(
      repo.invoicesOf(apex),
      SalesPeriod.last30Days,
      today,
    ).toList();
    final salesBefore = BusinessMetrics.grossSales(invoicesBefore);

    repo.createInvoice(mixedDraft());

    final invoicesAfter = BusinessMetrics.inPeriod(
      repo.invoicesOf(apex),
      SalesPeriod.last30Days,
      today,
    ).toList();
    expect(invoicesAfter.length, invoicesBefore.length + 1);
    expect(
      BusinessMetrics.grossSales(invoicesAfter),
      salesBefore + const Money.egp(5700),
    );
  });

  test('approved consent: maintenance invoice is added to history', () {
    approveAccess(linkedCustomer);
    final before = repo.historyOf(DemoIds.bmw).length;
    final result = repo.createInvoice(mixedDraft());

    expect(result.history, HistoryOutcome.added);
    expect(repo.invoicesOf(apex).first.id, result.invoice.id);
    final history = repo.historyOf(DemoIds.bmw);
    expect(history.length, before + 1);
    final entry = history.first;
    expect(entry.invoiceId, result.invoice.id);
    expect(entry.source, MaintenanceRecordSource.businessInvoice);
    expect(entry.providerName, 'Apex German Auto');
    expect(entry.mileageKm, 69000);
    expect(entry.amount, const Money.egp(5700));
    expect(entry.title.en, 'Periodic maintenance');
  });

  group('consent not approved: invoice is kept in center records only', () {
    void expectWithheld() {
      final invoices = repo.invoicesOf(apex).length;
      final history = repo.historyOf(DemoIds.bmw).length;
      final oil = stock('prd-apex-oil');

      final result = repo.createInvoice(mixedDraft());

      expect(result.history, HistoryOutcome.withheldNoConsent);
      expect(result.historyAdded, isFalse);
      // The center still saves its own invoice, stock and sales.
      expect(repo.invoicesOf(apex).length, invoices + 1);
      expect(repo.invoiceById(result.invoice.id), isNotNull);
      expect(stock('prd-apex-oil'), oil - 2);
      // ...but the customer-owned history is untouched.
      expect(repo.historyOf(DemoIds.bmw).length, history);
      expect(
        repo
            .historyOf(DemoIds.bmw)
            .any((r) => r.invoiceId == result.invoice.id),
        isFalse,
      );
    }

    test('not requested', () {
      expect(
        repo.customerById(linkedCustomer)!.consent,
        DemoConsentState.notRequested,
      );
      expectWithheld();
    });

    test('pending', () {
      repo.requestConsent(linkedCustomer);
      expect(
        repo.customerById(linkedCustomer)!.consent,
        DemoConsentState.pending,
      );
      expectWithheld();
    });

    test('rejected', () {
      repo.requestConsent(linkedCustomer);
      repo.respondToAccessRequest(linkedCustomer, approve: false);
      expect(
        repo.customerById(linkedCustomer)!.consent,
        DemoConsentState.rejected,
      );
      expectWithheld();
    });

    test('later approval does not backfill earlier invoices', () {
      final first = repo.createInvoice(mixedDraft());
      approveAccess(linkedCustomer);
      expect(
        repo.historyOf(DemoIds.bmw).any((r) => r.invoiceId == first.invoice.id),
        isFalse,
      );
      final second = repo.createInvoice(mixedDraft(draftId: 'draft-2'));
      expect(second.history, HistoryOutcome.added);
    });
  });

  test('customer without an AutoTeil account gets no history entry', () {
    final before = repo.historyOf(DemoIds.mercedes).length;
    final result = repo.createInvoice(
      mixedDraft(
        customerId: unlinkedCustomer,
        vehicleId: DemoIds.mercedes,
        mileage: 92000,
      ),
    );
    expect(result.historyAdded, isFalse);
    expect(result.history, HistoryOutcome.notApplicable);
    expect(repo.historyOf(DemoIds.mercedes).length, before);
  });

  test('products-only invoice adds no history entry', () {
    approveAccess(linkedCustomer);
    final before = repo.historyOf(DemoIds.bmw).length;
    final result = repo.createInvoice(
      InvoiceDraft(
        draftId: 'parts-only',
        businessId: apex,
        customerId: linkedCustomer,
        customerName: const LocalizedText.same('Youssef Adel'),
        vehicleId: DemoIds.bmw,
        mileageKm: 69000,
        lines: [productLine('prd-apex-filter', 1)],
      ),
    );
    expect(result.historyAdded, isFalse);
    expect(repo.historyOf(DemoIds.bmw).length, before);
  });

  test('vehicle mileage is updated from the invoice', () {
    repo.createInvoice(mixedDraft(mileage: 70100));
    final bmw = repo.vehicleById(DemoIds.bmw)!;
    expect(bmw.mileageKm, 70100);
    expect(bmw.mileageUpdatedAt, today);
  });

  test('confirming the same draft twice creates exactly one invoice', () {
    approveAccess(linkedCustomer);
    final before = repo.invoicesOf(apex).length;
    final oil = stock('prd-apex-oil');
    final first = repo.createInvoice(mixedDraft());
    final second = repo.createInvoice(mixedDraft());

    expect(identical(first, second), isTrue);
    expect(repo.invoicesOf(apex).length, before + 1);
    expect(stock('prd-apex-oil'), oil - 2);
    expect(
      repo.historyOf(DemoIds.bmw).where((r) => r.invoiceId != null).length,
      2, // one seed record + one new
    );
  });

  test('insufficient stock is rejected and nothing changes', () {
    final invoices = repo.invoicesOf(apex).length;
    final oil = stock('prd-apex-oil');
    final history = repo.historyOf(DemoIds.bmw).length;
    final mileage = repo.vehicleById(DemoIds.bmw)!.mileageKm;

    expect(
      () => repo.createInvoice(mixedDraft(oilQty: oil + 1)),
      throwsA(
        isA<InvoiceRejected>().having(
          (e) => e.issues,
          'issues',
          contains(
            const InvoiceIssue(
              InvoiceIssueType.insufficientStock,
              itemId: 'prd-apex-oil',
            ),
          ),
        ),
      ),
    );
    expect(repo.invoicesOf(apex).length, invoices);
    expect(stock('prd-apex-oil'), oil);
    expect(repo.historyOf(DemoIds.bmw).length, history);
    expect(repo.vehicleById(DemoIds.bmw)!.mileageKm, mileage);
  });

  test('stock can reach exactly zero but never below', () {
    final link = stock('prd-apex-link'); // 2 in seed
    final result = repo.createInvoice(
      InvoiceDraft(
        draftId: 'all-links',
        businessId: apex,
        customerName: const LocalizedText.same('Walk-in'),
        lines: [productLine('prd-apex-link', link)],
      ),
    );
    expect(stock('prd-apex-link'), 0);
    expect(repo.productById('prd-apex-link')!.isOutOfStock, isTrue);
    expect(result.invoice.customerId, isNull);
    expect(
      () => repo.createInvoice(
        InvoiceDraft(
          draftId: 'one-more',
          businessId: apex,
          customerName: const LocalizedText.same('Walk-in'),
          lines: [
            InvoiceLineDraft(
              type: InvoiceLineType.product,
              itemId: 'prd-apex-link',
              description: const LocalizedText.same('link'),
              quantity: 1,
              unitPrice: const Money.egp(1),
            ),
          ],
        ),
      ),
      throwsA(isA<InvoiceRejected>()),
    );
  });

  test('mileage below the recorded value is rejected', () {
    expect(
      () => repo.createInvoice(mixedDraft(mileage: 60000)),
      throwsA(isA<InvoiceRejected>()),
    );
  });

  test('products of another business cannot be invoiced', () {
    expect(
      () => repo.createInvoice(
        InvoiceDraft(
          draftId: 'other-store',
          businessId: apex,
          customerName: const LocalizedText.same('Walk-in'),
          lines: [productLine('prd-autohub-oil', 1)],
        ),
      ),
      throwsA(isA<InvoiceRejected>()),
    );
  });

  test('a vehicle that does not belong to the customer is rejected', () {
    expect(
      () => repo.createInvoice(mixedDraft(vehicleId: DemoIds.mercedes)),
      throwsArgumentError,
    );
  });

  test('reset restores stock, invoices, history and mileage', () {
    final fresh = buildDemoSeed(today);
    approveAccess(linkedCustomer);
    repo.createInvoice(mixedDraft());
    repo.reset();

    expect(stock('prd-apex-oil'), 14);
    expect(
      repo.invoicesOf(apex).length,
      fresh.invoices.where((i) => i.businessId == apex).length,
    );
    expect(repo.historyOf(DemoIds.bmw).length, 3);
    expect(repo.vehicleById(DemoIds.bmw)!.mileageKm, 68450);
    expect(
      repo.customerById(linkedCustomer)!.consent,
      DemoConsentState.notRequested,
    );
    // Numbering and idempotency start over after reset.
    expect(repo.createInvoice(mixedDraft()).invoice.number, 'DEMO-APX-0007');
  });

  test('product lines keep a cost snapshot for gross profit', () {
    final result = repo.createInvoice(mixedDraft());
    final productLines = result.invoice.lines.where(
      (l) => l.type == InvoiceLineType.product,
    );
    expect(
      productLines.single.unitCost,
      repo.productById('prd-apex-oil')!.purchaseCost,
    );
  });

  test('ProductCondition labels exist for every seed product', () {
    expect(repo.productsOf(apex).map((p) => p.condition).toSet(), {
      ProductCondition.newPart,
      ProductCondition.imported,
    });
  });
}
