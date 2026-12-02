import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/business_metrics.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/logic/discovery_search.dart';
import 'package:autoteil/demo/logic/invoice_logic.dart';
import 'package:autoteil/demo/models/demo_business.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/demo/models/demo_vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

const store = DemoIds.autoHub;

void main() {
  final today = DateTime(2026, 6, 15, 10);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  InvoiceLineDraft part(String productId, int quantity) {
    final p = repo.productById(productId)!;
    return InvoiceLineDraft(
      type: InvoiceLineType.product,
      itemId: p.id,
      description: p.name,
      quantity: quantity,
      unitPrice: p.sellingPrice,
      unitCost: p.purchaseCost,
    );
  }

  InvoiceDraft sale(
    List<InvoiceLineDraft> lines, {
    String draftId = 'sale-1',
    String? vehicleId,
  }) => InvoiceDraft(
    draftId: draftId,
    businessId: store,
    customerName: const LocalizedText.same('Walk-in buyer'),
    vehicleId: vehicleId,
    mileageKm: vehicleId == null ? null : 70000,
    lines: lines,
  );

  /// The customer Parts search: listings of parts stores only.
  List<DemoProduct> customerSearch([
    PartsQuery query = const PartsQuery(),
    DemoVehicle? vehicle,
  ]) {
    final stores = {
      for (final b in repo.businesses(type: BusinessType.partsStore)) b.id,
    };
    return PartsSearch.apply(
      repo.allProducts.where((p) => stores.contains(p.businessId)),
      query,
      vehicle: vehicle,
    );
  }

  ProductInput input({
    String name = 'Cabin air filter',
    int price = 260,
    int quantity = 7,
    List<String> fits = const ['Hyundai Elantra (2019–2023)'],
  }) => ProductInput(
    name: LocalizedText.same(name),
    brand: 'DemoBrand',
    category: const LocalizedText('Filters', 'فلاتر'),
    condition: ProductCondition.newPart,
    purchaseCost: const Money.egp(150),
    sellingPrice: Money.egp(price),
    lowStockThreshold: 2,
    initialQuantity: quantity,
    compatibleVehicles: fits,
  );

  group('products-only sales invoice', () {
    test('totals, stock deduction, numbering and no history', () {
      final oil = repo.productById('prd-autohub-oil')!.quantity;
      final filter = repo.productById('prd-autohub-filter')!.quantity;
      final history = repo.historyOf(DemoIds.bmw).length;
      final before = repo.invoicesOf(store).length;

      final result = repo.createInvoice(
        sale([part('prd-autohub-oil', 2), part('prd-autohub-filter', 3)]),
      );

      // 2 × 1,450 + 3 × 320.
      expect(InvoiceCalculator.totalOf(result.invoice), const Money.egp(3860));
      expect(
        result.invoice.number,
        'DEMO-AHP-${(before + 1).toString().padLeft(4, '0')}',
      );
      expect(result.history, HistoryOutcome.notApplicable);
      expect(repo.productById('prd-autohub-oil')!.quantity, oil - 2);
      expect(repo.productById('prd-autohub-filter')!.quantity, filter - 3);
      expect(repo.invoicesOf(store).first.id, result.invoice.id);
      expect(repo.historyOf(DemoIds.bmw).length, history);
    });

    test('dashboard metrics are derived from the saved invoice', () {
      Money sales() => BusinessMetrics.grossSales(
        BusinessMetrics.inPeriod(
          repo.invoicesOf(store),
          SalesPeriod.last30Days,
          today,
        ),
      );
      final before = sales();
      repo.createInvoice(sale([part('prd-autohub-pads', 1)]));
      expect(sales(), before + const Money.egp(1850));

      final profit = BusinessMetrics.partsGrossProfit(repo.invoicesOf(store));
      expect(profit.serviceRevenue, Money.zero);
      expect(profit.grossProfit, profit.partsRevenue - profit.partsCost);
    });

    test('a service line is refused and nothing changes', () {
      final before = repo.invoicesOf(store).length;
      final oil = repo.productById('prd-autohub-oil')!.quantity;
      expect(
        () => repo.createInvoice(
          sale([
            part('prd-autohub-oil', 1),
            const InvoiceLineDraft(
              type: InvoiceLineType.service,
              itemId: 'svc-apex-periodic',
              description: LocalizedText.same('Periodic maintenance'),
              quantity: 1,
              unitPrice: Money.egp(2500),
              isMaintenance: true,
            ),
          ]),
        ),
        throwsArgumentError,
      );
      expect(repo.invoicesOf(store).length, before);
      expect(repo.productById('prd-autohub-oil')!.quantity, oil);
    });

    test('a vehicle is refused', () {
      expect(
        () => repo.createInvoice(
          sale([part('prd-autohub-oil', 1)], vehicleId: DemoIds.bmw),
        ),
        throwsArgumentError,
      );
    });

    test('stock cannot go negative; another store\'s product is unknown', () {
      final filter = repo.productById('prd-autohub-filter')!.quantity;
      expect(
        () =>
            repo.createInvoice(sale([part('prd-autohub-filter', filter + 1)])),
        throwsA(isA<InvoiceRejected>()),
      );
      expect(repo.productById('prd-autohub-filter')!.quantity, filter);

      expect(
        () => repo.createInvoice(sale([part('prd-gearbox-oil', 1)])),
        throwsA(
          isA<InvoiceRejected>().having(
            (e) => e.issues.map((i) => i.type),
            'issues',
            contains(InvoiceIssueType.unknownItem),
          ),
        ),
      );
    });

    test('confirming the same draft twice creates one invoice', () {
      final before = repo.invoicesOf(store).length;
      final oil = repo.productById('prd-autohub-oil')!.quantity;
      final draft = sale([part('prd-autohub-oil', 1)]);
      final first = repo.createInvoice(draft);
      final second = repo.createInvoice(draft);
      expect(second.invoice.id, first.invoice.id);
      expect(repo.invoicesOf(store).length, before + 1);
      expect(repo.productById('prd-autohub-oil')!.quantity, oil - 1);
    });
  });

  group('customer listings reflect store changes', () {
    test('a new store product is searchable and fits the right car', () {
      expect(customerSearch(const PartsQuery(text: 'cabin')), isEmpty);
      final added = repo.addProduct(store, input());

      final found = customerSearch(const PartsQuery(text: 'cabin'));
      expect(found.map((p) => p.id), [added.id]);
      final elantra = repo.vehicleById(DemoIds.elantra)!;
      final bmw = repo.vehicleById(DemoIds.bmw)!;
      expect(VehicleFitment.productFits(found.single, elantra), isTrue);
      expect(VehicleFitment.productFits(found.single, bmw), isFalse);
    });

    test('a price edit changes the listed price and price filter', () {
      final added = repo.addProduct(store, input(price: 900));
      bool inBand(PriceBand band) =>
          customerSearch(PartsQuery(text: 'cabin', priceBand: band)).isNotEmpty;
      expect(inBand(PriceBand.under1000), isTrue);

      repo.updateProduct(added.id, input(price: 1200));
      expect(repo.productById(added.id)!.sellingPrice, const Money.egp(1200));
      expect(inBand(PriceBand.under1000), isFalse);
      expect(inBand(PriceBand.from1000To2000), isTrue);
    });

    test('a sale and a stock adjustment change listed availability', () {
      final added = repo.addProduct(store, input(quantity: 3));
      expect(
        customerSearch().firstWhere((p) => p.id == added.id).isLowStock,
        isFalse,
      );

      repo.createInvoice(sale([part(added.id, 1)]));
      final afterSale = customerSearch().firstWhere((p) => p.id == added.id);
      expect(afterSale.quantity, 2);
      expect(afterSale.isLowStock, isTrue);

      repo.adjustStock(
        productId: added.id,
        quantityDelta: -2,
        reason: 'Damaged item',
      );
      final listed = customerSearch().firstWhere((p) => p.id == added.id);
      expect(listed.isOutOfStock, isTrue);
      // Out-of-stock listings stay visible, labelled as such.
      expect(customerSearch(const PartsQuery(text: 'cabin')), hasLength(1));
    });

    test('a name or compatibility edit changes search and fitment', () {
      final added = repo.addProduct(store, input());
      final bmw = repo.vehicleById(DemoIds.bmw)!;
      expect(
        customerSearch(PartsQuery(fitsVehicle: true), bmw),
        isNot(contains(predicate<DemoProduct>((p) => p.id == added.id))),
      );

      repo.updateProduct(
        added.id,
        input(name: 'Pollen filter', fits: const ['BMW 320i (2016–2022)']),
      );
      expect(customerSearch(const PartsQuery(text: 'cabin')), isEmpty);
      expect(
        customerSearch(const PartsQuery(text: 'pollen')).map((p) => p.id),
        [added.id],
      );
      expect(
        customerSearch(PartsQuery(fitsVehicle: true), bmw).map((p) => p.id),
        contains(added.id),
      );
    });

    test('service-center inventory is never listed to customers', () {
      expect(
        customerSearch().where((p) => p.businessId == DemoIds.apex),
        isEmpty,
      );
    });
  });

  test('reset restores the store\'s products, stock and invoices', () {
    final products = repo.productsOf(store).length;
    final invoices = repo.invoicesOf(store).length;
    final oil = repo.productById('prd-autohub-oil')!.quantity;

    repo.addProduct(store, input());
    repo.createInvoice(sale([part('prd-autohub-oil', 3)]));
    repo.adjustStock(
      productId: 'prd-autohub-pads',
      quantityDelta: 4,
      reason: 'Stock count correction',
    );
    repo.reset();

    expect(repo.productsOf(store).length, products);
    expect(repo.invoicesOf(store).length, invoices);
    expect(repo.productById('prd-autohub-oil')!.quantity, oil);
    expect(repo.productById('prd-autohub-pads')!.quantity, 12);
    expect(repo.stockAdjustmentsOf(store), isEmpty);
    expect(customerSearch(const PartsQuery(text: 'cabin')), isEmpty);
  });
}
