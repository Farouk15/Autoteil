import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/maintenance_logic.dart';
import 'package:autoteil/demo/models/demo_maintenance.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:flutter_test/flutter_test.dart';

DemoMaintenanceItem _item({
  int lastKm = 10000,
  int? intervalKm = 10000,
  int? intervalDays,
  DateTime? lastDate,
}) => DemoMaintenanceItem(
  id: 't',
  vehicleId: 'v',
  name: const LocalizedText.same('Item'),
  lastServiceDate: lastDate ?? DateTime(2026, 1, 1),
  lastServiceKm: lastKm,
  intervalKm: intervalKm,
  intervalDays: intervalDays,
);

void main() {
  final today = DateTime(2026, 6, 15);

  MaintenanceStatus statusAt(int currentKm, DemoMaintenanceItem item) =>
      MaintenanceTracker.estimate(
        item,
        currentKm: currentKm,
        today: today,
      ).status;

  group('status thresholds (km)', () {
    // Due at 20,000 km.
    final item = _item();
    test('ok, upcoming, due soon and overdue', () {
      expect(statusAt(14999, item), MaintenanceStatus.ok); // 5,001 left
      expect(statusAt(15000, item), MaintenanceStatus.upcoming); // 5,000 left
      expect(statusAt(18499, item), MaintenanceStatus.upcoming); // 1,501
      expect(statusAt(18500, item), MaintenanceStatus.due); // 1,500 left
      expect(statusAt(20000, item), MaintenanceStatus.due); // exactly due
      expect(statusAt(20001, item), MaintenanceStatus.overdue);
    });

    test('remaining and overdue distance', () {
      final e = MaintenanceTracker.estimate(
        item,
        currentKm: 21450,
        today: today,
      );
      expect(e.dueKm, 20000);
      expect(e.remainingKm, -1450);
    });
  });

  test('time interval alone decides when there is no km interval', () {
    final item = _item(
      intervalKm: null,
      intervalDays: 180,
      lastDate: DateTime(2026, 1, 1), // due 30 June 2026
    );
    final e = MaintenanceTracker.estimate(item, currentKm: 0, today: today);
    expect(e.dueDate, DateTime(2026, 6, 30));
    expect(e.remainingDays, 15);
    expect(e.status, MaintenanceStatus.due);
  });

  test('whichever of km or time comes first wins', () {
    final item = _item(intervalDays: 30, lastDate: DateTime(2026, 4, 1));
    // Plenty of km left, but the date passed → overdue.
    expect(statusAt(10500, item), MaintenanceStatus.overdue);
  });

  test('no interval means unknown', () {
    expect(statusAt(1, _item(intervalKm: null)), MaintenanceStatus.unknown);
  });

  group('seed vehicles', () {
    final repo = InMemoryDemoRepository(clock: () => today);

    Map<String, MaintenanceStatus> statuses(String vehicleId) {
      final v = repo.vehicleById(vehicleId)!;
      return {
        for (final e in MaintenanceTracker.estimateAll(
          repo.trackerOf(vehicleId),
          currentKm: v.mileageKm,
          today: today,
        ))
          e.item.name.en: e.status,
      };
    }

    test('BMW shows overdue, upcoming and OK items', () {
      expect(statuses(DemoIds.bmw), {
        'Air filter': MaintenanceStatus.overdue,
        'Engine oil': MaintenanceStatus.upcoming,
        'Front brake pads': MaintenanceStatus.ok,
      });
    });

    test('Elantra shows a due-soon item', () {
      expect(statuses(DemoIds.elantra), {
        'Engine oil': MaintenanceStatus.due,
        'Spark plugs': MaintenanceStatus.ok,
      });
    });

    test('estimates are sorted most urgent first', () {
      final bmw = repo.vehicleById(DemoIds.bmw)!;
      final ordered = MaintenanceTracker.estimateAll(
        repo.trackerOf(DemoIds.bmw),
        currentKm: bmw.mileageKm,
        today: today,
      ).map((e) => e.status);
      expect(ordered, [
        MaintenanceStatus.overdue,
        MaintenanceStatus.upcoming,
        MaintenanceStatus.ok,
      ]);
    });
  });

  group('owner spending', () {
    final repo = InMemoryDemoRepository(clock: () => today);
    final records = [
      ...repo.historyOf(DemoIds.bmw),
      ...repo.historyOf(DemoIds.elantra),
    ];

    test('this year counts only records dated this calendar year', () {
      // BMW: 4,480 (120 days ago) + 250 (30 days ago).
      expect(OwnerSpending.thisYear(records, today), const Money.egp(4730));
    });

    test('since joining excludes services before the join date', () {
      // Adds the Elantra 1,950; the 540-day-old BMW record is excluded.
      expect(
        OwnerSpending.sinceJoining(records, repo.carOwner.joinedAt),
        const Money.egp(6680),
      );
    });
  });
}
