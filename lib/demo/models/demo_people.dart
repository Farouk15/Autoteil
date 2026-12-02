import 'package:flutter/foundation.dart';

import 'localized_text.dart';

/// The fictional car owner used by the Car Owner demo role.
@immutable
class DemoCarOwner {
  const DemoCarOwner({
    required this.id,
    required this.name,
    required this.joinedAt,
  });

  final String id;
  final LocalizedText name;
  final DateTime joinedAt;
}

/// Simulated consent state for viewing a customer's protected history.
///
/// Demo only: this does NOT represent real authorization (PRD §7.2).
enum DemoConsentState { notRequested, pending, approved, rejected }

/// A customer record kept by a business (service center or parts store).
@immutable
class DemoCustomer {
  const DemoCustomer({
    required this.id,
    required this.businessId,
    required this.name,
    required this.phonePlaceholder,
    required this.vehicleIds,
    this.linkedCarOwnerId,
    this.consent = DemoConsentState.notRequested,
  });

  final String id;
  final String businessId;
  final LocalizedText name;

  /// Masked placeholder; never a dialable real number.
  final String phonePlaceholder;
  final List<String> vehicleIds;

  /// Set when this customer is also the demo car-owner account, so invoices
  /// can appear in that owner's service history.
  final String? linkedCarOwnerId;
  final DemoConsentState consent;

  bool get hasAutoTeilAccount => linkedCarOwnerId != null;

  DemoCustomer copyWith({List<String>? vehicleIds, DemoConsentState? consent}) {
    return DemoCustomer(
      id: id,
      businessId: businessId,
      name: name,
      phonePlaceholder: phonePlaceholder,
      vehicleIds: vehicleIds ?? this.vehicleIds,
      linkedCarOwnerId: linkedCarOwnerId,
      consent: consent ?? this.consent,
    );
  }
}
