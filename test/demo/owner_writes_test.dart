import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/demo_inputs.dart';
import 'package:autoteil/demo/logic/maintenance_logic.dart';
import 'package:autoteil/demo/models/demo_maintenance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 6, 15, 10);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  const kia = VehicleInput(
    make: 'Kia',
    model: 'Sportage',
    year: 2022,
    engineDisplacement: '1.6L',
    mileageKm: 30500,
  );

  ManualServiceInput service({
    String vehicleId = DemoIds.bmw,
    DateTime? date,
    int km = 68400,
    String title = 'Air filter replaced',
    String? trackerItemId,
    Money? amount = const Money.egp(600),
  }) => ManualServiceInput(
    vehicleId: vehicleId,
    performedAt: date ?? DateTime(2026, 6, 10),
    mileageKm: km,
    title: title,
    providerName: 'Independent garage',
    amount: amount,
    partsReplaced: 'Engine air filter',
    trackerItemId: trackerItemId,
  );

  group('garage', () {
    test('added vehicle appears in the garage', () {
      final before = repo.vehiclesOfOwner(DemoIds.carOwner).length;
      final v = repo.addOwnerVehicle(kia);
      final garage = repo.vehiclesOfOwner(DemoIds.carOwner);
      expect(garage.length, before + 1);
      expect(garage.last.id, v.id);
      expect(v.plate, startsWith('DEMO-'));
      expect(v.mileageKm, 30500);
      expect(repo.selectedVehicleId, DemoIds.bmw, reason: 'not auto-selected');
    });

    test('invalid vehicle details are rejected', () {
      expect(
        () => repo.addOwnerVehicle(
          const VehicleInput(
            make: ' ',
            model: 'X',
            year: 2020,
            engineDisplacement: '1.0L',
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.addOwnerVehicle(
          const VehicleInput(
            make: 'Kia',
            model: 'Rio',
            year: 1900,
            engineDisplacement: '1.4L',
          ),
        ),
        throwsArgumentError,
      );
    });

    test('editing keeps mileage and plate', () {
      final v = repo.updateOwnerVehicle(
        DemoIds.elantra,
        const VehicleInput(
          make: 'Hyundai',
          model: 'Elantra',
          year: 2022,
          engineDisplacement: '1.6L',
          engineCode: 'G4FG',
        ),
      );
      expect(v.year, 2022);
      expect(v.engineCode, 'G4FG');
      expect(v.mileageKm, 42100);
      expect(v.plate, 'DEMO-0002');
    });

    test('vehicles of business customers cannot be changed here', () {
      expect(
        () => repo.updateOwnerVehicle(DemoIds.mercedes, kia),
        throwsArgumentError,
      );
      expect(
        () => repo.updateMileage(DemoIds.mercedes, 999999),
        throwsArgumentError,
      );
    });

    test('switching the selected vehicle', () {
      repo.selectVehicle(DemoIds.elantra);
      expect(repo.selectedVehicleId, DemoIds.elantra);
      expect(() => repo.selectVehicle(DemoIds.mercedes), throwsArgumentError);
    });
  });

  group('mileage', () {
    test('a higher reading updates mileage and its date', () {
      final v = repo.updateMileage(DemoIds.bmw, 69000);
      expect(v.mileageKm, 69000);
      expect(v.mileageUpdatedAt, today);
    });

    test('a lower reading is rejected and nothing changes', () {
      expect(
        () => repo.updateMileage(DemoIds.bmw, 60000),
        throwsA(
          isA<MileageRejected>().having((e) => e.recordedKm, 'km', 68450),
        ),
      );
      expect(repo.vehicleById(DemoIds.bmw)!.mileageKm, 68450);
    });

    test('new mileage changes reminder estimates', () {
      MaintenanceStatus oilStatus() {
        final v = repo.vehicleById(DemoIds.bmw)!;
        return MaintenanceTracker.estimateAll(
          repo.trackerOf(DemoIds.bmw),
          currentKm: v.mileageKm,
          today: today,
        ).firstWhere((e) => e.item.name.en == 'Engine oil').status;
      }

      expect(oilStatus(), MaintenanceStatus.upcoming);
      repo.updateMileage(DemoIds.bmw, 71000); // 1,000 km before 72,000
      expect(oilStatus(), MaintenanceStatus.due);
      repo.updateMileage(DemoIds.bmw, 72500);
      expect(oilStatus(), MaintenanceStatus.overdue);
    });
  });

  group('manual historical service', () {
    test('appears in history with all details', () {
      final before = repo.historyOf(DemoIds.bmw).length;
      final record = repo.addManualService(service());
      final history = repo.historyOf(DemoIds.bmw);
      expect(history.length, before + 1);
      expect(history.first.id, record.id, reason: 'newest first');
      expect(record.source, MaintenanceRecordSource.customerManual);
      expect(record.providerName, 'Independent garage');
      expect(record.partsReplaced, 'Engine air filter');
      expect(record.amount, const Money.egp(600));
    });

    test('updates the spending summary', () {
      List<DemoMaintenanceRecord> all() => [
        ...repo.historyOf(DemoIds.bmw),
        ...repo.historyOf(DemoIds.elantra),
      ];
      final before = OwnerSpending.thisYear(all(), today);
      repo.addManualService(service());
      expect(
        OwnerSpending.thisYear(all(), today),
        before + const Money.egp(600),
      );
    });

    test('resets the chosen reminder', () {
      repo.addManualService(service(trackerItemId: 'trk-bmw-air-filter'));
      final item = repo
          .trackerOf(DemoIds.bmw)
          .firstWhere((t) => t.id == 'trk-bmw-air-filter');
      expect(item.lastServiceKm, 68400);
      expect(
        MaintenanceTracker.estimate(
          item,
          currentKm: 68450,
          today: today,
        ).status,
        MaintenanceStatus.ok,
      );
    });

    test('an older entry does not reset the reminder', () {
      final before = repo
          .trackerOf(DemoIds.bmw)
          .firstWhere((t) => t.id == 'trk-bmw-oil');
      repo.addManualService(
        service(
          date: DateTime(2024, 1, 1),
          km: 40000,
          trackerItemId: 'trk-bmw-oil',
        ),
      );
      final after = repo
          .trackerOf(DemoIds.bmw)
          .firstWhere((t) => t.id == 'trk-bmw-oil');
      expect(after.lastServiceKm, before.lastServiceKm);
    });

    test('a newer mileage reading raises the vehicle mileage', () {
      repo.addManualService(service(km: 69500));
      expect(repo.vehicleById(DemoIds.bmw)!.mileageKm, 69500);
    });

    test('invalid entries are rejected and nothing changes', () {
      final before = repo.historyOf(DemoIds.bmw).length;
      expect(
        () => repo.addManualService(service(title: '  ')),
        throwsArgumentError,
      );
      expect(
        () => repo.addManualService(service(date: DateTime(2026, 6, 16))),
        throwsArgumentError,
        reason: 'future date',
      );
      expect(
        () => repo.addManualService(service(amount: Money.zero)),
        throwsArgumentError,
      );
      expect(
        () => repo.addManualService(service(trackerItemId: 'trk-elantra-oil')),
        throwsArgumentError,
        reason: 'reminder of another vehicle',
      );
      expect(repo.historyOf(DemoIds.bmw).length, before);
    });

    test('amount is optional', () {
      final r = repo.addManualService(service(amount: null));
      expect(r.amount, isNull);
    });
  });

  test('notifications can be marked read', () {
    expect(repo.notifications.where((n) => !n.isRead), hasLength(2));
    repo.markNotificationsRead();
    expect(repo.notifications.where((n) => !n.isRead), isEmpty);
  });

  test('reset restores every P2 change', () {
    repo.addOwnerVehicle(kia);
    repo.updateMileage(DemoIds.bmw, 70000);
    repo.addManualService(service(trackerItemId: 'trk-bmw-air-filter'));
    repo.selectVehicle(DemoIds.elantra);
    repo.markNotificationsRead();

    repo.reset();

    expect(repo.vehiclesOfOwner(DemoIds.carOwner), hasLength(2));
    expect(repo.vehicleById(DemoIds.bmw)!.mileageKm, 68450);
    expect(repo.historyOf(DemoIds.bmw), hasLength(3));
    expect(
      repo
          .trackerOf(DemoIds.bmw)
          .firstWhere((t) => t.id == 'trk-bmw-air-filter')
          .lastServiceKm,
      47000,
    );
    expect(repo.selectedVehicleId, DemoIds.bmw);
    expect(repo.notifications.where((n) => !n.isRead), hasLength(2));
  });
}
