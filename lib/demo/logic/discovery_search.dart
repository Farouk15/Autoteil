import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../models/demo_business.dart';
import '../models/demo_catalog.dart';
import '../models/demo_vehicle.dart';
import '../models/localized_text.dart';

/// Matches free-text fitment labels against a garage vehicle.
///
/// Supported label format: "Make Model" optionally followed by
/// "(fromYear–toYear)", e.g. "BMW 320i (2016–2022)". An empty fitment list
/// means universal fitment. Demo heuristic only — production fitment needs
/// structured catalog data.
abstract final class VehicleFitment {
  static final _pattern = RegExp(r'^(.+?)\s*\((\d{4})\s*[–-]\s*(\d{4})\)\s*$');

  static bool fits(String label, DemoVehicle vehicle) {
    final match = _pattern.firstMatch(label.trim());
    final name = (match?.group(1) ?? label).trim().toLowerCase();
    if (name != vehicle.displayName.toLowerCase()) return false;
    if (match == null) return true;
    final from = int.parse(match.group(2)!);
    final to = int.parse(match.group(3)!);
    return vehicle.year >= from && vehicle.year <= to;
  }

  static bool productFits(DemoProduct product, DemoVehicle vehicle) =>
      product.isUniversal ||
      product.compatibleVehicles.any((label) => fits(label, vehicle));
}

/// Indicative price bands for the customer parts filter.
enum PriceBand {
  any,
  under1000,
  from1000To2000,
  over2000;

  static const lowLimit = Money.egp(1000);
  static const highLimit = Money.egp(2000);

  bool contains(Money price) => switch (this) {
    PriceBand.any => true,
    PriceBand.under1000 => price < lowLimit,
    PriceBand.from1000To2000 => !(price < lowLimit) && !(price > highLimit),
    PriceBand.over2000 => price > highLimit,
  };
}

/// Customer-side spare-parts search. SEARCH AND FILTER ONLY: no comparison,
/// cart or ordering (owner decision for P2).
@immutable
class PartsQuery {
  const PartsQuery({
    this.text = '',
    this.priceBand = PriceBand.any,
    this.conditions = const {},
    this.brand,
    this.category,
    this.fitsVehicle = false,
  });

  final String text;
  final PriceBand priceBand;

  /// Empty means any condition.
  final Set<ProductCondition> conditions;
  final String? brand;
  final LocalizedText? category;

  /// Only show parts that fit the selected vehicle (or are universal).
  final bool fitsVehicle;

  /// Number of active filters, excluding the text and the vehicle toggle.
  int get activeFilterCount =>
      (priceBand == PriceBand.any ? 0 : 1) +
      (conditions.isEmpty ? 0 : 1) +
      (brand == null ? 0 : 1) +
      (category == null ? 0 : 1);

  PartsQuery copyWith({
    String? text,
    PriceBand? priceBand,
    Set<ProductCondition>? conditions,
    String? Function()? brand,
    LocalizedText? Function()? category,
    bool? fitsVehicle,
  }) => PartsQuery(
    text: text ?? this.text,
    priceBand: priceBand ?? this.priceBand,
    conditions: conditions ?? this.conditions,
    brand: brand == null ? this.brand : brand(),
    category: category == null ? this.category : category(),
    fitsVehicle: fitsVehicle ?? this.fitsVehicle,
  );

  /// Clears the sheet filters but keeps the text and vehicle toggle.
  PartsQuery clearFilters() => PartsQuery(text: text, fitsVehicle: fitsVehicle);
}

abstract final class PartsSearch {
  /// Filters [products] (already limited to parts stores). Results are
  /// ordered by name, then store, never ranked by price.
  static List<DemoProduct> apply(
    Iterable<DemoProduct> products,
    PartsQuery query, {
    DemoVehicle? vehicle,
    String Function(DemoProduct)? storeName,
  }) {
    final text = query.text.trim().toLowerCase();
    final results = products.where((p) {
      if (text.isNotEmpty &&
          !p.name.matches(text) &&
          !p.category.matches(text) &&
          !p.brand.toLowerCase().contains(text)) {
        return false;
      }
      if (!query.priceBand.contains(p.sellingPrice)) return false;
      if (query.conditions.isNotEmpty &&
          !query.conditions.contains(p.condition)) {
        return false;
      }
      if (query.brand != null && p.brand != query.brand) return false;
      if (query.category != null && p.category != query.category) {
        return false;
      }
      if (query.fitsVehicle &&
          vehicle != null &&
          !VehicleFitment.productFits(p, vehicle)) {
        return false;
      }
      return true;
    }).toList();
    results.sort((a, b) {
      final byName = a.name.en.compareTo(b.name.en);
      if (byName != 0 || storeName == null) return byName;
      return storeName(a).compareTo(storeName(b));
    });
    return results;
  }
}

/// Customer-side service-center search and filters.
abstract final class CenterSearch {
  static List<DemoBusiness> apply(
    Iterable<DemoBusiness> centers, {
    String text = '',
    String? make,
    LocalizedText? specialty,
  }) {
    final q = text.trim().toLowerCase();
    return centers.where((c) {
      if (q.isNotEmpty &&
          !c.name.toLowerCase().contains(q) &&
          !c.area.matches(q) &&
          !c.supportedMakes.any((m) => m.toLowerCase().contains(q)) &&
          !c.specialties.any((s) => s.matches(q))) {
        return false;
      }
      if (make != null && !c.supportedMakes.contains(make)) return false;
      if (specialty != null && !c.specialties.contains(specialty)) {
        return false;
      }
      return true;
    }).toList();
  }
}
