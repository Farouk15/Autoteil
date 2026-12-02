import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/logic/invoice_logic.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:autoteil/demo/state/invoice_draft_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoController demo;
  late InvoiceDraftController draft;

  setUp(() {
    demo = DemoController(
      InMemoryDemoRepository(clock: () => DateTime(2026, 6, 15)),
    );
    draft = InvoiceDraftController(
      demo: demo,
      businessId: DemoIds.apex,
      draftId: 'draft-test',
    );
  });

  tearDown(() {
    draft.dispose();
    demo.dispose();
  });

  int invoiceCount() => demo.data.invoicesOf(DemoIds.apex).length;

  test('adding the same item twice increases quantity', () {
    final service = demo.data.serviceById('svc-apex-brake-inspection')!;
    draft.addService(service);
    draft.addService(service);
    expect(draft.lines.single.quantity, 2);
    expect(draft.total, const Money.egp(700));
  });

  test('product quantity cannot exceed available stock', () {
    final link = demo.data.productById('prd-apex-link')!; // 2 in stock
    expect(draft.addProduct(link), isTrue);
    expect(draft.addProduct(link), isTrue);
    expect(draft.addProduct(link), isFalse);
    draft.setQuantity(0, 10);
    expect(draft.lines.single.quantity, 2);
    draft.setQuantity(0, 0);
    expect(draft.lines.single.quantity, 1);
  });

  test('only variable-price services accept a new price', () {
    draft.addService(demo.data.serviceById('svc-apex-periodic')!); // fixed
    draft.addService(demo.data.serviceById('svc-apex-pad-replacement')!);
    draft.setUnitPrice(0, const Money.egp(1));
    draft.setUnitPrice(1, const Money.egp(750));
    expect(draft.lines[0].unitPrice, const Money.egp(2500));
    expect(draft.lines[1].unitPrice, const Money.egp(750));
    expect(draft.total, const Money.egp(3250));
  });

  test('a product sold below cost is flagged and still submits', () {
    final p = demo.addProduct(
      DemoIds.apex,
      const ProductInput(
        name: LocalizedText.same('Clearance part'),
        brand: 'Demo',
        category: LocalizedText('Filters', 'الفلاتر'),
        condition: ProductCondition.newPart,
        purchaseCost: Money.egp(500),
        sellingPrice: Money.egp(400),
        lowStockThreshold: 1,
        initialQuantity: 3,
      ),
    );
    draft.setWalkInName('Walk-in');
    draft.addProduct(p);
    expect(draft.lines.single.isBelowCost, isTrue);
    expect(draft.validate(), isEmpty);
    final result = draft.submit()!;
    expect(InvoiceCalculator.totalOf(result.invoice), const Money.egp(400));
    expect(demo.data.productById(p.id)!.quantity, 2);
  });

  test('adding and removing lines updates the summary', () {
    draft.addService(demo.data.serviceById('svc-apex-periodic')!);
    draft.addProduct(demo.data.productById('prd-apex-oil')!);
    expect(draft.itemCount, 2);
    expect(draft.total, const Money.egp(4100));
    draft.removeLine(0);
    expect(draft.itemCount, 1);
    expect(draft.total, const Money.egp(1600));
  });

  test('selecting a vehicle requires mileage', () {
    draft.selectCustomer('cust-apex-1');
    draft.selectVehicle(DemoIds.bmw);
    draft.addService(demo.data.serviceById('svc-apex-periodic')!);
    expect(
      draft.validate().map((i) => i.type),
      contains(InvoiceIssueType.missingMileage),
    );
    draft.setMileage(69000);
    expect(draft.validate(), isEmpty);
  });

  test('changing customer clears vehicle and mileage', () {
    draft.selectCustomer('cust-apex-1');
    draft.selectVehicle(DemoIds.bmw);
    draft.setMileage(69000);
    draft.selectCustomer('cust-apex-2');
    expect(draft.vehicleId, isNull);
    expect(draft.mileageKm, isNull);
  });

  test('cancelling (never submitting) changes no demo data', () {
    final before = invoiceCount();
    final oil = demo.data.productById('prd-apex-oil')!.quantity;
    draft.selectCustomer('cust-apex-1');
    draft.addProduct(demo.data.productById('prd-apex-oil')!);
    draft.dispose();
    draft = InvoiceDraftController(
      demo: demo,
      businessId: DemoIds.apex,
      draftId: 'unused',
    );
    expect(invoiceCount(), before);
    expect(demo.data.productById('prd-apex-oil')!.quantity, oil);
  });

  test('submitting twice creates one invoice', () {
    final before = invoiceCount();
    draft.setWalkInName('Walk-in test');
    draft.addService(demo.data.serviceById('svc-apex-brake-inspection')!);
    final first = draft.submit();
    final second = draft.submit();
    expect(first, isNotNull);
    expect(identical(first, second), isTrue);
    expect(invoiceCount(), before + 1);
    expect(first!.invoice.customerName.en, 'Walk-in test');
  });

  test('submit surfaces validation errors without saving', () {
    final before = invoiceCount();
    expect(() => draft.submit(), throwsA(isA<InvoiceRejected>()));
    expect(invoiceCount(), before);
    expect(draft.isSaving, isFalse);
  });
}
