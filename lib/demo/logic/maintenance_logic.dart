import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_maintenance.dart';

/// Thresholds for maintenance reminders. Every result is an ESTIMATE based
/// on the configured interval and the last recorded mileage (PRD §6.3).
abstract final class MaintenanceRules {
  /// Within this many km or days of the due point → "Due soon".
  static const dueSoonKm = 1500;
  static const dueSoonDays = 30;

  /// Within this many km or days of the due point → "Upcoming".
  static const upcomingKm = 5000;
  static const upcomingDays = 90;
}

/// Estimated state of one tracked maintenance item.
@immutable
class MaintenanceEstimate {
  const MaintenanceEstimate({
    required this.item,
    required this.status,
    this.dueKm,
    this.dueDate,
    this.remainingKm,
    this.remainingDays,
  });

  final DemoMaintenanceItem item;
  final MaintenanceStatus status;

  /// Mileage at which the item is estimated to be due (null: no km interval).
  final int? dueKm;

  /// Date at which the item is estimated to be due (null: no time interval).
  final DateTime? dueDate;

  /// Negative when already past the due mileage.
  final int? remainingKm;

  /// Negative when already past the due date.
  final int? remainingDays;
}

abstract final class MaintenanceTracker {
  /// Estimates [item] for a vehicle at [currentKm] on [today]. Whichever of
  /// mileage or time comes first decides the status.
  static MaintenanceEstimate estimate(
    DemoMaintenanceItem item, {
    required int currentKm,
    required DateTime today,
  }) {
    final dueKm = item.intervalKm == null
        ? null
        : item.lastServiceKm + item.intervalKm!;
    final dueDate = item.intervalDays == null
        ? null
        // Calendar arithmetic, not Duration: stays correct across DST.
        : DateTime(
            item.lastServiceDate.year,
            item.lastServiceDate.month,
            item.lastServiceDate.day + item.intervalDays!,
          );
    final remainingKm = dueKm == null ? null : dueKm - currentKm;
    final remainingDays = dueDate == null ? null : _daysBetween(today, dueDate);

    bool within(int? value, int limit) => value != null && value <= limit;

    final MaintenanceStatus status;
    if (dueKm == null && dueDate == null) {
      status = MaintenanceStatus.unknown;
    } else if (within(remainingKm, -1) || within(remainingDays, -1)) {
      status = MaintenanceStatus.overdue;
    } else if (within(remainingKm, MaintenanceRules.dueSoonKm) ||
        within(remainingDays, MaintenanceRules.dueSoonDays)) {
      status = MaintenanceStatus.due;
    } else if (within(remainingKm, MaintenanceRules.upcomingKm) ||
        within(remainingDays, MaintenanceRules.upcomingDays)) {
      status = MaintenanceStatus.upcoming;
    } else {
      status = MaintenanceStatus.ok;
    }

    return MaintenanceEstimate(
      item: item,
      status: status,
      dueKm: dueKm,
      dueDate: dueDate,
      remainingKm: remainingKm,
      remainingDays: remainingDays,
    );
  }

  /// Estimates for all [items], most urgent first.
  static List<MaintenanceEstimate> estimateAll(
    Iterable<DemoMaintenanceItem> items, {
    required int currentKm,
    required DateTime today,
  }) {
    final estimates = [
      for (final item in items)
        estimate(item, currentKm: currentKm, today: today),
    ];
    estimates.sort((a, b) {
      final byStatus = urgency(a.status).compareTo(urgency(b.status));
      if (byStatus != 0) return byStatus;
      return (a.remainingKm ?? 1 << 30).compareTo(b.remainingKm ?? 1 << 30);
    });
    return estimates;
  }

  /// Lower is more urgent.
  static int urgency(MaintenanceStatus status) => switch (status) {
    MaintenanceStatus.overdue => 0,
    MaintenanceStatus.due => 1,
    MaintenanceStatus.upcoming => 2,
    MaintenanceStatus.unknown => 3,
    MaintenanceStatus.ok => 4,
  };

  /// Whether the status needs the owner's attention (shown on Home).
  static bool needsAttention(MaintenanceStatus status) =>
      status == MaintenanceStatus.overdue ||
      status == MaintenanceStatus.due ||
      status == MaintenanceStatus.upcoming;

  /// Whole calendar days from [from] to [to], computed in UTC so a DST
  /// change cannot shorten a day.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}

/// Maintenance spending from the owner's own records. Records without an
/// amount are ignored. These are recorded amounts, not accounting figures.
abstract final class OwnerSpending {
  static Money thisYear(
    Iterable<DemoMaintenanceRecord> records,
    DateTime now,
  ) => Money.sum(
    records
        .where((r) => r.performedAt.year == now.year && r.amount != null)
        .map((r) => r.amount!),
  );

  static Money sinceJoining(
    Iterable<DemoMaintenanceRecord> records,
    DateTime joinedAt,
  ) {
    final start = DateTime(joinedAt.year, joinedAt.month, joinedAt.day);
    return Money.sum(
      records
          .where((r) => !r.performedAt.isBefore(start) && r.amount != null)
          .map((r) => r.amount!),
    );
  }
}
