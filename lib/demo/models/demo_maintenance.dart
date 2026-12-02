import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import 'localized_text.dart';

enum MaintenanceRecordSource { customerManual, businessInvoice }

/// One entry in a vehicle's service history.
@immutable
class DemoMaintenanceRecord {
  const DemoMaintenanceRecord({
    required this.id,
    required this.vehicleId,
    required this.performedAt,
    required this.mileageKm,
    required this.title,
    required this.source,
    this.providerName,
    this.amount,
    this.invoiceId,
    this.notes,
    this.partsReplaced,
  });

  final String id;
  final String vehicleId;
  final DateTime performedAt;
  final int mileageKm;
  final LocalizedText title;
  final MaintenanceRecordSource source;

  /// Null when the provider is unknown (manual historical entries).
  final String? providerName;

  /// Null when the amount is unknown.
  final Money? amount;
  final String? invoiceId;
  final String? notes;

  /// Free-text list of replaced parts for manual entries; invoice-based
  /// entries show the parts from the linked invoice instead.
  final String? partsReplaced;
}

/// Status of a tracked maintenance item. Always an estimate (PRD §6.3).
enum MaintenanceStatus { ok, upcoming, due, overdue, unknown }

/// A tracked maintenance item with a provider-configured interval.
@immutable
class DemoMaintenanceItem {
  const DemoMaintenanceItem({
    required this.id,
    required this.vehicleId,
    required this.name,
    required this.lastServiceDate,
    required this.lastServiceKm,
    this.intervalKm,
    this.intervalDays,
  });

  final String id;
  final String vehicleId;
  final LocalizedText name;
  final DateTime lastServiceDate;
  final int lastServiceKm;
  final int? intervalKm;
  final int? intervalDays;

  DemoMaintenanceItem copyWith({
    DateTime? lastServiceDate,
    int? lastServiceKm,
  }) {
    return DemoMaintenanceItem(
      id: id,
      vehicleId: vehicleId,
      name: name,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      lastServiceKm: lastServiceKm ?? this.lastServiceKm,
      intervalKm: intervalKm,
      intervalDays: intervalDays,
    );
  }
}

/// A sample in-app reminder for the car owner (no real push delivery).
@immutable
class DemoNotification {
  const DemoNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText body;
  final DateTime createdAt;
  final bool isRead;

  DemoNotification markRead() => DemoNotification(
    id: id,
    title: title,
    body: body,
    createdAt: createdAt,
    isRead: true,
  );
}
