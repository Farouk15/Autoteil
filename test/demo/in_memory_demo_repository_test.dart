import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/models/demo_business.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 15);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  group('seed data matches DEMO_SCOPE.md §9', () {
    test('car owner has the BMW 320i and Hyundai Elantra', () {
      final vehicles = repo.vehiclesOfOwner(DemoIds.carOwner);
      expect(vehicles, hasLength(2));

      final bmw = repo.vehicleById(DemoIds.bmw)!;
      expect(bmw.displayName, 'BMW 320i');
      expect(bmw.year, 2019);
      expect(bmw.engineDisplacement, '2.0L');
      expect(bmw.mileageKm, 68450);

      final elantra = repo.vehicleById(DemoIds.elantra)!;
      expect(elantra.displayName, 'Hyundai Elantra');
      expect(elantra.year, 2021);
      expect(elantra.engineDisplacement, '1.6L');
      expect(elantra.mileageKm, 42100);
    });

    test('has three service centers and three parts stores', () {
      expect(
        repo.businesses(type: BusinessType.serviceCenter).map((b) => b.name),
        ['Apex German Auto', 'Nile Motor Works', 'Prime Garage'],
      );
      expect(
        repo.businesses(type: BusinessType.partsStore).map((b) => b.name),
        ['AutoHub Parts', 'GearBox Spare Parts', 'MotorLine Store'],
      );
    });

    test('demo service center offers the five example services', () {
      final names = repo
          .servicesOf(DemoIds.demoServiceCenter)
          .map((s) => s.name.en);
      expect(names, [
        'Periodic maintenance',
        'Brake inspection',
        'Brake pad replacement',
        'Engine oil and filter change',
        'Suspension inspection',
      ]);
    });

    test('fixed and variable pricing are both represented', () {
      final types = repo
          .servicesOf(DemoIds.demoServiceCenter)
          .map((s) => s.pricingType)
          .toSet();
      expect(types, {PricingType.fixed, PricingType.variable});
    });

    test('scope example products: link Imported, the rest New', () {
      const scopeKeys = {
        DemoCatalogKeys.frontBrakePads,
        DemoCatalogKeys.engineOil5w40,
        DemoCatalogKeys.oilFilter,
        DemoCatalogKeys.frontSuspensionLink,
      };
      for (final p in repo.allProducts.where(
        (p) => scopeKeys.contains(p.catalogKey),
      )) {
        final expected = p.catalogKey == DemoCatalogKeys.frontSuspensionLink
            ? ProductCondition.imported
            : ProductCondition.newPart;
        expect(p.condition, expected, reason: p.id);
      }
    });

    test('same product is carried by several stores', () {
      final stores = repo.allProducts
          .where((p) => p.catalogKey == DemoCatalogKeys.frontBrakePads)
          .map((p) => p.businessId)
          .toSet();
      expect(stores.length, greaterThanOrEqualTo(3));
    });

    test('all product prices and stock are valid', () {
      for (final p in repo.allProducts) {
        expect(p.quantity, greaterThanOrEqualTo(0), reason: p.id);
        expect(p.sellingPrice.isNegative, isFalse, reason: p.id);
        expect(p.purchaseCost.isNegative, isFalse, reason: p.id);
      }
    });

    test('seed history record for the Apex invoice matches its lines', () {
      final invoice = repo
          .invoicesOf(DemoIds.apex)
          .firstWhere((i) => i.id == 'inv-apex-1');
      final total = Money.sum(
        invoice.lines.map((l) => l.unitPrice * l.quantity),
      );
      final record = repo
          .historyOf(DemoIds.bmw)
          .firstWhere((r) => r.invoiceId == invoice.id);
      expect(record.amount, total);
    });

    test('invoice lines reference products of the same business', () {
      for (final business in repo.businesses()) {
        final productIds = repo
            .productsOf(business.id)
            .map((p) => p.id)
            .toSet();
        for (final invoice in repo.invoicesOf(business.id)) {
          for (final line in invoice.lines) {
            if (line.type == InvoiceLineType.product) {
              expect(productIds, contains(line.itemId), reason: invoice.id);
            }
          }
        }
      }
    });

    test('phone placeholders are masked, never dialable numbers', () {
      for (final b in repo.businesses()) {
        expect(b.phonePlaceholder, contains('X'), reason: b.name);
      }
      for (final b in repo.businesses()) {
        for (final c in repo.customersOf(b.id)) {
          expect(c.phonePlaceholder, contains('X'), reason: c.id);
        }
      }
    });
  });

  group('reads', () {
    test('history is sorted newest first', () {
      final history = repo.historyOf(DemoIds.bmw);
      for (var i = 1; i < history.length; i++) {
        expect(
          history[i - 1].performedAt.isAfter(history[i].performedAt),
          isTrue,
        );
      }
    });

    test('returned lists cannot be modified by callers', () {
      expect(() => repo.allProducts.clear(), throwsUnsupportedError);
      expect(
        () => repo.vehiclesOfOwner(DemoIds.carOwner).clear(),
        throwsUnsupportedError,
      );
    });
  });

  group('selected vehicle', () {
    test('defaults to the BMW', () {
      expect(repo.selectedVehicleId, DemoIds.bmw);
    });

    test('can switch to another owner vehicle', () {
      repo.selectVehicle(DemoIds.elantra);
      expect(repo.selectedVehicleId, DemoIds.elantra);
    });

    test('rejects vehicles that do not belong to the car owner', () {
      expect(() => repo.selectVehicle(DemoIds.mercedes), throwsArgumentError);
      expect(() => repo.selectVehicle('missing'), throwsArgumentError);
      expect(repo.selectedVehicleId, DemoIds.bmw);
    });
  });

  group('reset', () {
    test('restores the exact initial fixture state', () {
      final fresh = buildDemoSeed(today);
      repo.selectVehicle(DemoIds.elantra);

      repo.reset();

      expect(repo.selectedVehicleId, fresh.initialSelectedVehicleId);
      expect(
        repo.allProducts.map((p) => (p.id, p.quantity, p.sellingPrice)),
        fresh.products.map((p) => (p.id, p.quantity, p.sellingPrice)),
      );
      expect(
        repo.vehiclesOfOwner(DemoIds.carOwner).map((v) => (v.id, v.mileageKm)),
        fresh.vehicles
            .where((v) => v.ownerId == DemoIds.carOwner)
            .map((v) => (v.id, v.mileageKm)),
      );
      expect(
        repo.invoicesOf(DemoIds.apex).length,
        fresh.invoices.where((i) => i.businessId == DemoIds.apex).length,
      );
      expect(
        repo.historyOf(DemoIds.bmw).length,
        fresh.maintenanceRecords
            .where((r) => r.vehicleId == DemoIds.bmw)
            .length,
      );
    });
  });
}
