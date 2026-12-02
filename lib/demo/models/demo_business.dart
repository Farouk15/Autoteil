import 'package:flutter/foundation.dart';

import 'localized_text.dart';

enum BusinessType { serviceCenter, partsStore }

/// A fictional service center or spare-parts store.
@immutable
class DemoBusiness {
  const DemoBusiness({
    required this.id,
    required this.type,
    required this.name,
    required this.area,
    required this.rating,
    required this.openingHours,
    required this.phonePlaceholder,
    required this.invoicePrefix,
    this.supportedMakes = const [],
    this.specialties = const [],
    this.description,
  });

  final String id;
  final BusinessType type;

  /// Brand name; kept Latin in both languages.
  final String name;
  final LocalizedText area;

  /// Fictional rating on a 0–5 scale, one decimal.
  final double rating;
  final LocalizedText openingHours;

  /// Masked placeholder; never a dialable real number.
  final String phonePlaceholder;

  /// Used in demo invoice numbers, e.g. "DEMO-APX-0007".
  final String invoicePrefix;
  final List<String> supportedMakes;
  final List<LocalizedText> specialties;
  final LocalizedText? description;
}
