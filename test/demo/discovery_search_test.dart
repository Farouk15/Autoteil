import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/discovery_search.dart';
import 'package:autoteil/demo/models/demo_business.dart';
import 'package:autoteil/demo/models/demo_catalog.dart';
import 'package:autoteil/demo/models/demo_vehicle.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repo = InMemoryDemoRepository(clock: () => DateTime(2026, 6, 15));
  final bmw = repo.vehicleById(DemoIds.bmw)!;
  final elantra = repo.vehicleById(DemoIds.elantra)!;
  final stores = {
    for (final b in repo.businesses(type: BusinessType.partsStore)) b.id: b,
  };
  final listed = repo.allProducts
      .where((p) => stores.containsKey(p.businessId))
      .toList();

  List<String> search(PartsQuery q, {DemoVehicle? vehicle}) =>
      PartsSearch.apply(
        listed,
        q,
        vehicle: vehicle,
        storeName: (p) => stores[p.businessId]!.name,
      ).map((p) => p.id).toList();

  group('VehicleFitment', () {
    test('matches make, model and year range', () {
      expect(VehicleFitment.fits('BMW 320i (2016–2022)', bmw), isTrue);
      expect(VehicleFitment.fits('bmw 320I (2016-2022)', bmw), isTrue);
      expect(VehicleFitment.fits('BMW 320i (2020–2022)', bmw), isFalse);
      expect(VehicleFitment.fits('BMW 320i', bmw), isTrue);
      expect(VehicleFitment.fits('BMW X1 (2016–2022)', bmw), isFalse);
      expect(
        VehicleFitment.fits('Hyundai Elantra (2019–2023)', elantra),
        isTrue,
      );
    });

    test('universal products fit every vehicle', () {
      final oil = repo.productById('prd-autohub-oil')!;
      expect(oil.isUniversal, isTrue);
      expect(VehicleFitment.productFits(oil, elantra), isTrue);
    });
  });

  group('PartsSearch', () {
    test('only parts-store listings are searched', () {
      expect(listed.any((p) => p.businessId == DemoIds.apex), isFalse);
    });

    test('text search matches name, brand and category', () {
      expect(search(const PartsQuery(text: 'brake pads')), [
        'prd-autohub-pads',
        'prd-gearbox-pads',
        'prd-motorline-pads',
      ], reason: 'ordered by name, then store — never by price');
      expect(search(const PartsQuery(text: 'filtera')), hasLength(3));
      expect(search(const PartsQuery(text: 'الفلاتر')), hasLength(3));
    });

    test('fits-my-vehicle keeps compatible and universal parts', () {
      final ids = search(const PartsQuery(fitsVehicle: true), vehicle: bmw);
      expect(ids, contains('prd-gearbox-alternator'));
      expect(ids, contains('prd-autohub-oil'), reason: 'universal');
      expect(ids, isNot(contains('prd-motorline-plugs')), reason: 'Elantra');
      expect(ids, isNot(contains('prd-gearbox-air-filter')));
    });

    test('price bands', () {
      expect(PriceBand.under1000.contains(const Money.egp(999)), isTrue);
      expect(PriceBand.under1000.contains(const Money.egp(1000)), isFalse);
      expect(PriceBand.from1000To2000.contains(const Money.egp(2000)), isTrue);
      expect(PriceBand.over2000.contains(const Money.egp(2000)), isFalse);
      final cheap = search(const PartsQuery(priceBand: PriceBand.under1000));
      for (final id in cheap) {
        expect(repo.productById(id)!.sellingPrice < PriceBand.lowLimit, isTrue);
      }
      expect(cheap, contains('prd-motorline-plugs'));
    });

    test('condition, brand and category filters', () {
      expect(search(const PartsQuery(conditions: {ProductCondition.used})), [
        'prd-gearbox-alternator',
      ]);
      expect(
        search(
          const PartsQuery(
            conditions: {ProductCondition.used, ProductCondition.imported},
          ),
        ),
        hasLength(4),
      );
      expect(search(const PartsQuery(brand: 'Ignis (illustrative)')), [
        'prd-motorline-plugs',
      ]);
      expect(
        search(
          const PartsQuery(category: LocalizedText('Electrical', 'الكهرباء')),
        ),
        ['prd-gearbox-alternator'],
      );
    });

    test('filters combine', () {
      expect(
        search(
          const PartsQuery(
            text: 'filter',
            priceBand: PriceBand.under1000,
            fitsVehicle: true,
          ),
          vehicle: elantra,
        ),
        ['prd-gearbox-air-filter', 'prd-autohub-filter', 'prd-gearbox-filter'],
      );
    });

    test('active filter count and clearing', () {
      const q = PartsQuery(
        text: 'oil',
        fitsVehicle: true,
        priceBand: PriceBand.over2000,
        brand: 'X',
      );
      expect(q.activeFilterCount, 2);
      final cleared = q.clearFilters();
      expect(cleared.activeFilterCount, 0);
      expect(cleared.text, 'oil');
      expect(cleared.fitsVehicle, isTrue);
    });
  });

  group('CenterSearch', () {
    final centers = repo.businesses(type: BusinessType.serviceCenter);
    List<String> names({
      String text = '',
      String? make,
      LocalizedText? specialty,
    }) => CenterSearch.apply(
      centers,
      text: text,
      make: make,
      specialty: specialty,
    ).map((c) => c.name).toList();

    test('search by name, area, brand or specialty', () {
      expect(names(text: 'prime'), ['Prime Garage']);
      expect(names(text: 'Nasr'), ['Nile Motor Works']);
      expect(names(text: 'bmw'), ['Apex German Auto', 'Prime Garage']);
      expect(names(text: 'التكييف'), ['Prime Garage']);
    });

    test('brand and specialty filters', () {
      expect(names(make: 'Hyundai'), ['Nile Motor Works', 'Prime Garage']);
      expect(names(specialty: const LocalizedText('Brakes', 'الفرامل')), [
        'Apex German Auto',
      ]);
      expect(
        names(
          make: 'Toyota',
          specialty: const LocalizedText('Electrical', 'الكهرباء'),
        ),
        ['Prime Garage'],
      );
      expect(names(text: 'zzz'), isEmpty);
    });
  });
}
