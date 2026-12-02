import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_catalog.dart';
import '../models/localized_text.dart';

/// Fields for adding or editing a product. Quantity changes after creation
/// go through stock adjustments only.
@immutable
class ProductInput {
  const ProductInput({
    required this.name,
    required this.brand,
    required this.category,
    required this.condition,
    required this.purchaseCost,
    required this.sellingPrice,
    required this.lowStockThreshold,
    this.initialQuantity = 0,
    this.compatibleVehicles = const [],
  });

  final LocalizedText name;
  final String brand;
  final LocalizedText category;
  final ProductCondition condition;
  final Money purchaseCost;
  final Money sellingPrice;
  final int lowStockThreshold;
  final int initialQuantity;
  final List<String> compatibleVehicles;
}

@immutable
class ServiceInput {
  const ServiceInput({
    required this.name,
    required this.pricingType,
    required this.indicativePrice,
  });

  final LocalizedText name;
  final PricingType pricingType;
  final Money indicativePrice;
}

/// Quick vehicle intake: an existing or new customer plus a vehicle.
@immutable
class IntakeInput {
  const IntakeInput({
    required this.businessId,
    required this.make,
    required this.model,
    required this.year,
    required this.engineDisplacement,
    required this.mileageKm,
    this.existingCustomerId,
    this.newCustomerName,
  });

  final String businessId;
  final String? existingCustomerId;
  final String? newCustomerName;
  final String make;
  final String model;
  final int year;
  final String engineDisplacement;
  final int mileageKm;
}

/// Stock adjustment rejected (e.g. it would make stock negative). Nothing is
/// changed when this is thrown.
class StockAdjustmentRejected implements Exception {
  const StockAdjustmentRejected(this.available);

  final int available;

  @override
  String toString() => 'StockAdjustmentRejected(available: $available)';
}

/// Car-owner vehicle details for add/edit. Mileage changes go through
/// [DemoRepository.updateMileage]; [mileageKm] is used only when adding.
@immutable
class VehicleInput {
  const VehicleInput({
    required this.make,
    required this.model,
    required this.year,
    required this.engineDisplacement,
    this.engineCode,
    this.mileageKm = 0,
  });

  final String make;
  final String model;
  final int year;
  final String engineDisplacement;
  final String? engineCode;
  final int mileageKm;
}

/// A service the car owner records manually (done before AutoTeil or at a
/// provider that does not use AutoTeil).
@immutable
class ManualServiceInput {
  const ManualServiceInput({
    required this.vehicleId,
    required this.performedAt,
    required this.mileageKm,
    required this.title,
    this.providerName,
    this.amount,
    this.partsReplaced,
    this.notes,
    this.trackerItemId,
  });

  final String vehicleId;
  final DateTime performedAt;
  final int mileageKm;
  final String title;
  final String? providerName;
  final Money? amount;
  final String? partsReplaced;
  final String? notes;

  /// Optional tracked item this service resets (e.g. "Engine oil").
  final String? trackerItemId;
}

/// Thrown when a new mileage reading is lower than the recorded one.
class MileageRejected implements Exception {
  const MileageRejected(this.recordedKm);

  final int recordedKm;
}

/// Shared validation limits for demo forms and repository checks.
abstract final class DemoLimits {
  static const minVehicleYear = 1950;
}
