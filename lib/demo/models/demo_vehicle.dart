import 'package:flutter/foundation.dart';

/// A fictional vehicle. Plates are placeholders, never real registrations.
@immutable
class DemoVehicle {
  const DemoVehicle({
    required this.id,
    required this.ownerId,
    required this.make,
    required this.model,
    required this.year,
    required this.engineDisplacement,
    required this.mileageKm,
    required this.plate,
    required this.mileageUpdatedAt,
    this.engineCode,
  });

  final String id;

  /// Car-owner profile id or business-customer id that owns this vehicle.
  final String ownerId;
  final String make;
  final String model;
  final int year;

  /// For example "2.0L".
  final String engineDisplacement;
  final String? engineCode;
  final int mileageKm;
  final String plate;
  final DateTime mileageUpdatedAt;

  String get displayName => '$make $model';

  DemoVehicle copyWith({
    String? make,
    String? model,
    int? year,
    String? engineDisplacement,
    String? engineCode,
    int? mileageKm,
    DateTime? mileageUpdatedAt,
  }) {
    return DemoVehicle(
      id: id,
      ownerId: ownerId,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      engineDisplacement: engineDisplacement ?? this.engineDisplacement,
      engineCode: engineCode ?? this.engineCode,
      mileageKm: mileageKm ?? this.mileageKm,
      plate: plate,
      mileageUpdatedAt: mileageUpdatedAt ?? this.mileageUpdatedAt,
    );
  }
}
