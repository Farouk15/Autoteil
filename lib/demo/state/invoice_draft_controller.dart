import 'package:flutter/foundation.dart';

import '../../core/format/money.dart';
import '../logic/invoice_logic.dart';
import '../models/demo_catalog.dart';
import '../models/demo_invoice.dart';
import '../models/demo_people.dart';
import '../models/localized_text.dart';
import 'demo_controller.dart';

/// Holds an unconfirmed invoice. Nothing touches demo data until [submit]
/// succeeds, so cancelling leaves stock, sales and history unchanged.
class InvoiceDraftController extends ChangeNotifier {
  InvoiceDraftController({
    required this.demo,
    required this.businessId,
    required this._draftId,
    String? initialCustomerId,
  }) {
    if (initialCustomerId != null) selectCustomer(initialCustomerId);
  }

  final DemoController demo;
  final String businessId;
  final String _draftId;

  String? _customerId;
  String _walkInName = '';
  String? _vehicleId;
  int? _mileageKm;
  final List<InvoiceLineDraft> _lines = [];
  bool _saving = false;
  InvoiceResult? _result;

  String? get customerId => _customerId;
  String get walkInName => _walkInName;
  String? get vehicleId => _vehicleId;
  int? get mileageKm => _mileageKm;
  List<InvoiceLineDraft> get lines => List.unmodifiable(_lines);
  bool get isSaving => _saving;
  bool get hasChanges =>
      _lines.isNotEmpty || _customerId != null || _walkInName.isNotEmpty;

  DemoCustomer? get customer =>
      _customerId == null ? null : demo.data.customerById(_customerId!);

  Money get total => InvoiceCalculator.totalOfDrafts(_lines);

  int get itemCount => _lines.fold(0, (sum, l) => sum + l.quantity);

  /// Selecting a customer clears the vehicle; pass null for walk-in.
  void selectCustomer(String? customerId) {
    _customerId = customerId;
    _vehicleId = null;
    _mileageKm = null;
    notifyListeners();
  }

  void setWalkInName(String name) {
    _walkInName = name;
    notifyListeners();
  }

  void selectVehicle(String? vehicleId) {
    _vehicleId = vehicleId;
    _mileageKm = null;
    notifyListeners();
  }

  void setMileage(int? km) {
    _mileageKm = km;
    notifyListeners();
  }

  void addService(DemoService service) {
    final index = _lines.indexWhere(
      (l) => l.type == InvoiceLineType.service && l.itemId == service.id,
    );
    if (index >= 0) {
      _lines[index] = _lines[index].copyWith(
        quantity: _lines[index].quantity + 1,
      );
    } else {
      _lines.add(
        InvoiceLineDraft(
          type: InvoiceLineType.service,
          itemId: service.id,
          description: service.name,
          quantity: 1,
          unitPrice: service.indicativePrice,
          priceEditable: service.pricingType == PricingType.variable,
          isMaintenance: service.isMaintenance,
        ),
      );
    }
    notifyListeners();
  }

  /// Adds one unit of [product]; returns false if no more stock is free.
  bool addProduct(DemoProduct product) {
    final index = _lines.indexWhere(
      (l) => l.type == InvoiceLineType.product && l.itemId == product.id,
    );
    final current = index >= 0 ? _lines[index].quantity : 0;
    if (current + 1 > product.quantity) return false;
    if (index >= 0) {
      _lines[index] = _lines[index].copyWith(quantity: current + 1);
    } else {
      _lines.add(
        InvoiceLineDraft(
          type: InvoiceLineType.product,
          itemId: product.id,
          description: product.name,
          quantity: 1,
          unitPrice: product.sellingPrice,
          unitCost: product.purchaseCost,
        ),
      );
    }
    notifyListeners();
    return true;
  }

  /// Available stock for a product line, or null for services.
  int? stockLimit(InvoiceLineDraft line) => line.type == InvoiceLineType.product
      ? demo.data.productById(line.itemId)?.quantity ?? 0
      : null;

  /// Sets a line quantity, clamped to at least 1 and to available stock.
  void setQuantity(int index, int quantity) {
    final line = _lines[index];
    final limit = stockLimit(line);
    var value = quantity < 1 ? 1 : quantity;
    if (limit != null && value > limit) value = limit;
    _lines[index] = line.copyWith(quantity: value);
    notifyListeners();
  }

  /// Only variable-price service lines accept a new price.
  void setUnitPrice(int index, Money price) {
    final line = _lines[index];
    if (!line.priceEditable) return;
    _lines[index] = line.copyWith(unitPrice: price);
    notifyListeners();
  }

  void removeLine(int index) {
    _lines.removeAt(index);
    notifyListeners();
  }

  InvoiceDraft toDraft() {
    final selected = customer;
    final walkIn = _walkInName.trim();
    return InvoiceDraft(
      draftId: _draftId,
      businessId: businessId,
      customerId: selected?.id,
      customerName: selected?.name ?? LocalizedText.same(walkIn),
      vehicleId: _vehicleId,
      mileageKm: _mileageKm,
      lines: List.unmodifiable(_lines),
    );
  }

  List<InvoiceIssue> validate() {
    final vehicle = _vehicleId == null
        ? null
        : demo.data.vehicleById(_vehicleId!);
    return InvoiceValidator.validate(
      toDraft(),
      stockOf: (id) {
        final product = demo.data.productById(id);
        return product?.businessId == businessId ? product!.quantity : null;
      },
      recordedMileage: vehicle?.mileageKm,
    );
  }

  /// Confirms the invoice once. Repeated calls while saving, or after
  /// success, never create a second invoice. Throws [InvoiceRejected].
  InvoiceResult? submit() {
    if (_result != null) return _result;
    if (_saving) return null;
    _saving = true;
    notifyListeners();
    try {
      _result = demo.createInvoice(toDraft());
      return _result;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
