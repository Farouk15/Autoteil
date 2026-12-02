import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/demo_people.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 15);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  ProductInput productInput({
    String name = 'Cabin air filter',
    int cost = 150,
    int price = 260,
    int quantity = 5,
  }) => ProductInput(
    name: LocalizedText.same(name),
    brand: 'Demo brand',
    category: const LocalizedText('Filters', 'الفلاتر'),
    condition: ProductCondition.newPart,
    purchaseCost: Money.egp(cost),
    sellingPrice: Money.egp(price),
    lowStockThreshold: 2,
    initialQuantity: quantity,
  );

  group('stock adjustments', () {
    test('add and remove with a reason update quantity and history', () {
      repo.adjustStock(
        productId: 'prd-apex-oil',
        quantityDelta: 5,
        reason: 'Received from supplier',
      );
      repo.adjustStock(
        productId: 'prd-apex-oil',
        quantityDelta: -2,
        reason: 'Damaged item',
      );
      expect(repo.productById('prd-apex-oil')!.quantity, 17);
      final history = repo.stockAdjustmentsOf(DemoIds.apex);
      expect(history.map((a) => a.quantityDelta), [-2, 5]); // newest first
    });

    test('a reason is required', () {
      expect(
        () => repo.adjustStock(
          productId: 'prd-apex-oil',
          quantityDelta: 1,
          reason: '  ',
        ),
        throwsArgumentError,
      );
      expect(repo.productById('prd-apex-oil')!.quantity, 14);
    });

    test('stock cannot go negative', () {
      expect(
        () => repo.adjustStock(
          productId: 'prd-apex-link',
          quantityDelta: -3,
          reason: 'Stock count correction',
        ),
        throwsA(
          isA<StockAdjustmentRejected>().having(
            (e) => e.available,
            'available',
            2,
          ),
        ),
      );
      expect(repo.productById('prd-apex-link')!.quantity, 2);
      expect(repo.stockAdjustmentsOf(DemoIds.apex), isEmpty);
    });

    test('adjustments do not leak between businesses', () {
      repo.adjustStock(
        productId: 'prd-autohub-oil',
        quantityDelta: 1,
        reason: 'Stock count correction',
      );
      expect(repo.stockAdjustmentsOf(DemoIds.apex), isEmpty);
      expect(repo.stockAdjustmentsOf(DemoIds.autoHub), hasLength(1));
    });
  });

  group('products', () {
    test('add a product without SKU; universal when no compatibility', () {
      final p = repo.addProduct(DemoIds.apex, productInput());
      expect(repo.productsOf(DemoIds.apex), contains(p));
      expect(p.quantity, 5);
      expect(p.isUniversal, isTrue);
    });

    test('edit keeps quantity unchanged', () {
      repo.updateProduct(
        'prd-apex-oil',
        productInput(name: 'Engine oil', price: 1700, quantity: 99),
      );
      final p = repo.productById('prd-apex-oil')!;
      expect(p.sellingPrice, const Money.egp(1700));
      expect(p.quantity, 14);
    });

    test('invalid product input is rejected', () {
      expect(
        () => repo.addProduct(DemoIds.apex, productInput(name: '')),
        throwsArgumentError,
      );
      expect(
        () => repo.addProduct(DemoIds.apex, productInput(price: 0)),
        throwsArgumentError,
      );
    });
  });

  group('services', () {
    test('add and edit fixed/variable services', () {
      final s = repo.addService(
        DemoIds.apex,
        const ServiceInput(
          name: LocalizedText.same('AC check'),
          pricingType: PricingType.variable,
          indicativePrice: Money.egp(300),
        ),
      );
      expect(repo.servicesOf(DemoIds.apex), contains(s));
      final updated = repo.updateService(
        s.id,
        const ServiceInput(
          name: LocalizedText.same('AC check'),
          pricingType: PricingType.fixed,
          indicativePrice: Money.egp(350),
        ),
      );
      expect(updated.pricingType, PricingType.fixed);
      expect(repo.serviceById(s.id)!.indicativePrice, const Money.egp(350));
    });
  });

  group('vehicle intake', () {
    IntakeInput intake({String? existing, String? name}) => IntakeInput(
      businessId: DemoIds.apex,
      existingCustomerId: existing,
      newCustomerName: name,
      make: 'Kia',
      model: 'Sportage',
      year: 2022,
      engineDisplacement: '1.6L',
      mileageKm: 30500,
    );

    test('new customer with vehicle', () {
      final before = repo.customersOf(DemoIds.apex).length;
      final customer = repo.recordIntake(intake(name: 'Salma Nabil'));
      expect(repo.customersOf(DemoIds.apex).length, before + 1);
      final vehicle = repo.vehicleById(customer.vehicleIds.single)!;
      expect(vehicle.displayName, 'Kia Sportage');
      expect(vehicle.mileageKm, 30500);
      expect(vehicle.plate, startsWith('DEMO-'));
      expect(customer.hasAutoTeilAccount, isFalse);
    });

    test('existing customer gets an extra vehicle', () {
      final customer = repo.recordIntake(intake(existing: 'cust-apex-3'));
      expect(customer.vehicleIds, hasLength(2));
    });

    test('invalid intake is rejected', () {
      expect(() => repo.recordIntake(intake()), throwsArgumentError);
    });
  });

  group('consent', () {
    test('the center can only request; the customer answers', () {
      expect(
        repo.customerById('cust-apex-1')!.consent,
        DemoConsentState.notRequested,
      );
      repo.requestConsent('cust-apex-1');
      expect(
        repo.customerById('cust-apex-1')!.consent,
        DemoConsentState.pending,
      );
      repo.respondToAccessRequest('cust-apex-1', approve: true);
      expect(
        repo.customerById('cust-apex-1')!.consent,
        DemoConsentState.approved,
      );
    });

    test('customers without an AutoTeil account cannot be asked', () {
      expect(() => repo.requestConsent('cust-apex-2'), throwsArgumentError);
      expect(
        () => repo.respondToAccessRequest('cust-apex-2', approve: true),
        throwsArgumentError,
      );
    });

    test('a product priced below cost can be saved', () {
      final p = repo.addProduct(
        DemoIds.apex,
        productInput(cost: 500, price: 400),
      );
      expect(p.sellingPrice < p.purchaseCost, isTrue);
    });
  });

  test('reset clears every P1 write', () {
    repo.addProduct(DemoIds.apex, productInput());
    repo.adjustStock(
      productId: 'prd-apex-oil',
      quantityDelta: -1,
      reason: 'Damaged item',
    );
    repo.requestConsent('cust-apex-1');
    repo.respondToAccessRequest('cust-apex-1', approve: true);
    repo.recordIntake(
      const IntakeInput(
        businessId: DemoIds.apex,
        newCustomerName: 'Temp',
        make: 'Kia',
        model: 'Rio',
        year: 2020,
        engineDisplacement: '1.4L',
        mileageKm: 1,
      ),
    );

    repo.reset();

    expect(repo.productsOf(DemoIds.apex), hasLength(4));
    expect(repo.productById('prd-apex-oil')!.quantity, 14);
    expect(repo.stockAdjustmentsOf(DemoIds.apex), isEmpty);
    expect(repo.customersOf(DemoIds.apex), hasLength(4));
    expect(
      repo.customerById('cust-apex-1')!.consent,
      DemoConsentState.notRequested,
    );
  });
}
