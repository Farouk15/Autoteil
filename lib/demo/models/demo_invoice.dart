import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import 'localized_text.dart';

enum InvoiceLineType { service, product }

/// Snapshot of one invoice line (later catalog edits do not change it).
@immutable
class DemoInvoiceLine {
  const DemoInvoiceLine({
    required this.type,
    required this.itemId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.unitCost,
  });

  final InvoiceLineType type;

  /// Product or service id.
  final String itemId;
  final LocalizedText description;
  final int quantity;
  final Money unitPrice;

  /// Purchase cost snapshot for product lines (used for gross profit).
  final Money? unitCost;
}

/// A simulated sales invoice. Demo only — not a tax invoice.
@immutable
class DemoInvoice {
  const DemoInvoice({
    required this.id,
    required this.number,
    required this.businessId,
    required this.customerName,
    required this.issuedAt,
    required this.lines,
    this.customerId,
    this.vehicleId,
    this.mileageKm,
  });

  final String id;
  final String number;
  final String businessId;
  final String? customerId;
  final LocalizedText customerName;
  final String? vehicleId;
  final int? mileageKm;
  final DateTime issuedAt;
  final List<DemoInvoiceLine> lines;
}
