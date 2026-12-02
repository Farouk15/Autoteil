import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import 'localized_text.dart';

/// Business-facing condition labels (PRD §6.5). Shown exactly as labelled;
/// the Imported-vs-New overlap is an open product decision.
enum ProductCondition { newPart, imported, used }

/// A product stocked by one business. No SKU/part number is required.
@immutable
class DemoProduct {
  const DemoProduct({
    required this.id,
    required this.businessId,
    required this.catalogKey,
    required this.name,
    required this.brand,
    required this.category,
    required this.condition,
    required this.purchaseCost,
    required this.sellingPrice,
    required this.quantity,
    required this.lowStockThreshold,
    this.compatibleVehicles = const [],
  });

  final String id;
  final String businessId;

  /// Groups "the same product" across stores for price comparison.
  final String catalogKey;
  final LocalizedText name;
  final String brand;
  final LocalizedText category;
  final ProductCondition condition;
  final Money purchaseCost;
  final Money sellingPrice;
  final int quantity;
  final int lowStockThreshold;

  /// Empty means universal fitment.
  final List<String> compatibleVehicles;

  bool get isUniversal => compatibleVehicles.isEmpty;
  bool get isLowStock => quantity <= lowStockThreshold;

  bool get isOutOfStock => quantity == 0;

  DemoProduct copyWith({
    LocalizedText? name,
    String? brand,
    LocalizedText? category,
    ProductCondition? condition,
    int? quantity,
    Money? sellingPrice,
    Money? purchaseCost,
    int? lowStockThreshold,
    List<String>? compatibleVehicles,
  }) {
    return DemoProduct(
      id: id,
      businessId: businessId,
      catalogKey: catalogKey,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      compatibleVehicles: compatibleVehicles ?? this.compatibleVehicles,
    );
  }
}

enum PricingType { fixed, variable }

/// A service offered by a service center.
@immutable
class DemoService {
  const DemoService({
    required this.id,
    required this.businessId,
    required this.name,
    required this.pricingType,
    required this.indicativePrice,
    this.isMaintenance = true,
  });

  final String id;
  final String businessId;
  final LocalizedText name;
  final PricingType pricingType;

  /// Fixed price, or the "from" price for variable services.
  final Money indicativePrice;

  /// Whether invoicing this service creates a vehicle service-history entry.
  final bool isMaintenance;

  DemoService copyWith({
    LocalizedText? name,
    PricingType? pricingType,
    Money? indicativePrice,
  }) {
    return DemoService(
      id: id,
      businessId: businessId,
      name: name ?? this.name,
      pricingType: pricingType ?? this.pricingType,
      indicativePrice: indicativePrice ?? this.indicativePrice,
      isMaintenance: isMaintenance,
    );
  }
}

/// A manual stock correction; a reason is always required (PRD §7.4).
@immutable
class DemoStockAdjustment {
  const DemoStockAdjustment({
    required this.id,
    required this.productId,
    required this.quantityDelta,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final int quantityDelta;
  final String reason;
  final DateTime createdAt;
}
