import '../logic/demo_inputs.dart';
import '../logic/invoice_logic.dart';
import '../models/demo_business.dart';
import '../models/demo_catalog.dart';
import '../models/demo_invoice.dart';
import '../models/demo_maintenance.dart';
import '../models/demo_people.dart';
import '../models/demo_vehicle.dart';
import '../models/localized_text.dart';
import 'demo_repository.dart';
import 'demo_seed_data.dart';

/// In-memory demo repository. Data lives only for the app session.
class InMemoryDemoRepository implements DemoRepository {
  /// [clock] supplies the current time (injectable for tests). The seed is
  /// anchored to the time at construction, so [reset] restores exactly the
  /// same fixture state.
  InMemoryDemoRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _seedDay = _clock();
    _load();
  }

  final DateTime Function() _clock;
  late final DateTime _seedDay;

  late DemoCarOwner _carOwner;
  late List<DemoVehicle> _vehicles;
  late List<DemoBusiness> _businesses;
  late List<DemoCustomer> _customers;
  late List<DemoProduct> _products;
  late List<DemoService> _services;
  late List<DemoInvoice> _invoices;
  late List<DemoStockAdjustment> _adjustments;
  late List<DemoMaintenanceRecord> _records;
  late List<DemoMaintenanceItem> _trackerItems;
  late List<DemoNotification> _notifications;
  late String _selectedVehicleId;
  late Map<String, InvoiceResult> _resultsByDraft;
  late int _idCounter;

  void _load() {
    final seed = buildDemoSeed(_seedDay);
    _carOwner = seed.carOwner;
    _vehicles = [...seed.vehicles];
    _businesses = [...seed.businesses];
    _customers = [...seed.customers];
    _products = [...seed.products];
    _services = [...seed.services];
    _invoices = [...seed.invoices];
    _adjustments = [];
    _records = [...seed.maintenanceRecords];
    _trackerItems = [...seed.maintenanceItems];
    _notifications = [...seed.notifications];
    _selectedVehicleId = seed.initialSelectedVehicleId;
    _resultsByDraft = {};
    _idCounter = 0;
  }

  String _newId(String prefix) => '$prefix-new-${++_idCounter}';

  // ------------------------------------------------------------------ reads

  @override
  DateTime now() => _clock();

  @override
  DemoCarOwner get carOwner => _carOwner;

  @override
  List<DemoVehicle> vehiclesOfOwner(String ownerId) =>
      List.unmodifiable(_vehicles.where((v) => v.ownerId == ownerId));

  @override
  DemoVehicle? vehicleById(String id) => _find(_vehicles, (v) => v.id == id);

  @override
  String get selectedVehicleId => _selectedVehicleId;

  @override
  List<DemoBusiness> businesses({BusinessType? type}) => List.unmodifiable(
    type == null ? _businesses : _businesses.where((b) => b.type == type),
  );

  @override
  DemoBusiness? businessById(String id) =>
      _find(_businesses, (b) => b.id == id);

  @override
  List<DemoCustomer> customersOf(String businessId) =>
      List.unmodifiable(_customers.where((c) => c.businessId == businessId));

  @override
  DemoCustomer? customerById(String id) => _find(_customers, (c) => c.id == id);

  @override
  List<DemoCustomer> pendingAccessRequests(String ownerId) => List.unmodifiable(
    _customers.where(
      (c) =>
          c.linkedCarOwnerId == ownerId &&
          c.consent == DemoConsentState.pending,
    ),
  );

  @override
  List<DemoProduct> productsOf(String businessId) =>
      List.unmodifiable(_products.where((p) => p.businessId == businessId));

  @override
  List<DemoProduct> get allProducts => List.unmodifiable(_products);

  @override
  DemoProduct? productById(String id) => _find(_products, (p) => p.id == id);

  @override
  List<DemoService> servicesOf(String businessId) =>
      List.unmodifiable(_services.where((s) => s.businessId == businessId));

  @override
  DemoService? serviceById(String id) => _find(_services, (s) => s.id == id);

  @override
  List<DemoInvoice> invoicesOf(String businessId) {
    final invoices = _invoices.where((i) => i.businessId == businessId).toList()
      ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
    return List.unmodifiable(invoices);
  }

  @override
  DemoInvoice? invoiceById(String id) => _find(_invoices, (i) => i.id == id);

  @override
  List<DemoStockAdjustment> stockAdjustmentsOf(String businessId) {
    final ids = productsOf(businessId).map((p) => p.id).toSet();
    return List.unmodifiable(
      _adjustments.where((a) => ids.contains(a.productId)).toList().reversed,
    );
  }

  @override
  List<DemoMaintenanceRecord> historyOf(String vehicleId) {
    final records = _records.where((r) => r.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.performedAt.compareTo(a.performedAt));
    return List.unmodifiable(records);
  }

  @override
  List<DemoMaintenanceItem> trackerOf(String vehicleId) =>
      List.unmodifiable(_trackerItems.where((t) => t.vehicleId == vehicleId));

  @override
  List<DemoNotification> get notifications => List.unmodifiable(_notifications);

  // ----------------------------------------------------------------- writes

  @override
  void selectVehicle(String vehicleId) {
    final vehicle = vehicleById(vehicleId);
    if (vehicle == null || vehicle.ownerId != _carOwner.id) {
      throw ArgumentError.value(vehicleId, 'vehicleId', 'Not an owner vehicle');
    }
    _selectedVehicleId = vehicleId;
  }

  @override
  InvoiceResult createInvoice(InvoiceDraft draft) {
    // Idempotency: confirming the same draft again returns the first result.
    final previous = _resultsByDraft[draft.draftId];
    if (previous != null) return previous;

    final business = businessById(draft.businessId);
    if (business == null) {
      throw ArgumentError.value(draft.businessId, 'businessId');
    }
    // Parts stores sell products only and have no vehicle work (DEMO_SCOPE
    // §6); the UI never offers these, so reaching here is a programming error.
    if (business.type == BusinessType.partsStore &&
        (draft.vehicleId != null ||
            draft.lines.any((l) => l.type == InvoiceLineType.service))) {
      throw ArgumentError.value(
        draft.businessId,
        'businessId',
        'Parts-store invoices are products-only',
      );
    }
    final customer = draft.customerId == null
        ? null
        : customerById(draft.customerId!);
    final vehicle = draft.vehicleId == null
        ? null
        : vehicleById(draft.vehicleId!);

    final issues = InvoiceValidator.validate(
      draft,
      stockOf: (id) {
        final product = productById(id);
        return product?.businessId == business.id ? product!.quantity : null;
      },
      recordedMileage: vehicle?.mileageKm,
    );
    if (draft.customerId != null &&
        (customer == null || customer.businessId != business.id)) {
      issues.add(const InvoiceIssue(InvoiceIssueType.missingCustomer));
    }
    if (draft.vehicleId != null &&
        (vehicle == null ||
            customer == null ||
            !customer.vehicleIds.contains(vehicle.id))) {
      throw ArgumentError.value(draft.vehicleId, 'vehicleId');
    }
    if (issues.isNotEmpty) throw InvoiceRejected(issues);

    // --- All checks passed; apply every change together. -----------------
    final now = _clock();
    final sequence = _invoices.where((i) => i.businessId == business.id).length;
    final invoice = DemoInvoice(
      id: _newId('inv'),
      number:
          'DEMO-${business.invoicePrefix}-'
          '${(sequence + 1).toString().padLeft(4, '0')}',
      businessId: business.id,
      customerId: customer?.id,
      customerName: customer?.name ?? draft.customerName,
      vehicleId: vehicle?.id,
      mileageKm: draft.mileageKm,
      issuedAt: now,
      lines: [for (final line in draft.lines) line.toLine()],
    );
    _invoices.add(invoice);

    InvoiceCalculator.productQuantities(draft.lines).forEach((id, quantity) {
      _replaceProduct(
        productById(id)!
            .copyWith(quantity: productById(id)!.quantity - quantity),
      );
    });

    if (vehicle != null && draft.mileageKm! > vehicle.mileageKm) {
      _replaceVehicle(
        vehicle.copyWith(mileageKm: draft.mileageKm, mileageUpdatedAt: now),
      );
    }

    // The invoice always stays in the center's records. It reaches the
    // customer-owned vehicle history only with approved consent (PRD §7.2).
    var history = HistoryOutcome.notApplicable;
    final maintenance = draft.lines.where((l) => l.isMaintenance).toList();
    if (vehicle != null &&
        customer != null &&
        customer.hasAutoTeilAccount &&
        maintenance.isNotEmpty) {
      if (customer.consent == DemoConsentState.approved) {
        _records.add(
          DemoMaintenanceRecord(
            id: _newId('rec'),
            vehicleId: vehicle.id,
            performedAt: now,
            mileageKm: draft.mileageKm!,
            title: LocalizedText(
              maintenance.map((l) => l.description.en).join(', '),
              maintenance.map((l) => l.description.ar).join('، '),
            ),
            source: MaintenanceRecordSource.businessInvoice,
            providerName: business.name,
            amount: InvoiceCalculator.totalOf(invoice),
            invoiceId: invoice.id,
          ),
        );
        history = HistoryOutcome.added;
      } else {
        history = HistoryOutcome.withheldNoConsent;
      }
    }

    final result = InvoiceResult(invoice: invoice, history: history);
    _resultsByDraft[draft.draftId] = result;
    return result;
  }

  @override
  DemoStockAdjustment adjustStock({
    required String productId,
    required int quantityDelta,
    required String reason,
  }) {
    final product = productById(productId);
    if (product == null) throw ArgumentError.value(productId, 'productId');
    if (quantityDelta == 0) {
      throw ArgumentError.value(quantityDelta, 'quantityDelta');
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'A reason is required');
    }
    if (product.quantity + quantityDelta < 0) {
      throw StockAdjustmentRejected(product.quantity);
    }
    final adjustment = DemoStockAdjustment(
      id: _newId('adj'),
      productId: productId,
      quantityDelta: quantityDelta,
      reason: reason.trim(),
      createdAt: _clock(),
    );
    _adjustments.add(adjustment);
    _replaceProduct(
      product.copyWith(quantity: product.quantity + quantityDelta),
    );
    return adjustment;
  }

  @override
  DemoProduct addProduct(String businessId, ProductInput input) {
    if (businessById(businessId) == null) {
      throw ArgumentError.value(businessId, 'businessId');
    }
    _validateProduct(input);
    if (input.initialQuantity < 0) {
      throw ArgumentError.value(input.initialQuantity, 'initialQuantity');
    }
    final id = _newId('prd');
    final product = DemoProduct(
      id: id,
      businessId: businessId,
      catalogKey: id,
      name: input.name,
      brand: input.brand.trim(),
      category: input.category,
      condition: input.condition,
      purchaseCost: input.purchaseCost,
      sellingPrice: input.sellingPrice,
      quantity: input.initialQuantity,
      lowStockThreshold: input.lowStockThreshold,
      compatibleVehicles: input.compatibleVehicles,
    );
    _products.add(product);
    return product;
  }

  @override
  DemoProduct updateProduct(String productId, ProductInput input) {
    final product = productById(productId);
    if (product == null) throw ArgumentError.value(productId, 'productId');
    _validateProduct(input);
    final updated = product.copyWith(
      name: input.name,
      brand: input.brand.trim(),
      category: input.category,
      condition: input.condition,
      purchaseCost: input.purchaseCost,
      sellingPrice: input.sellingPrice,
      lowStockThreshold: input.lowStockThreshold,
      compatibleVehicles: input.compatibleVehicles,
    );
    _replaceProduct(updated);
    return updated;
  }

  @override
  DemoService addService(String businessId, ServiceInput input) {
    if (businessById(businessId) == null) {
      throw ArgumentError.value(businessId, 'businessId');
    }
    _validateService(input);
    final service = DemoService(
      id: _newId('svc'),
      businessId: businessId,
      name: input.name,
      pricingType: input.pricingType,
      indicativePrice: input.indicativePrice,
    );
    _services.add(service);
    return service;
  }

  @override
  DemoService updateService(String serviceId, ServiceInput input) {
    final index = _services.indexWhere((s) => s.id == serviceId);
    if (index < 0) throw ArgumentError.value(serviceId, 'serviceId');
    _validateService(input);
    final updated = _services[index].copyWith(
      name: input.name,
      pricingType: input.pricingType,
      indicativePrice: input.indicativePrice,
    );
    _services[index] = updated;
    return updated;
  }

  @override
  DemoCustomer recordIntake(IntakeInput input) {
    if (businessById(input.businessId) == null) {
      throw ArgumentError.value(input.businessId, 'businessId');
    }
    final maxYear = _clock().year + 1;
    if (input.make.trim().isEmpty ||
        input.model.trim().isEmpty ||
        input.engineDisplacement.trim().isEmpty ||
        input.year < DemoLimits.minVehicleYear ||
        input.year > maxYear ||
        input.mileageKm < 0) {
      throw ArgumentError('Invalid vehicle details');
    }

    DemoCustomer customer;
    if (input.existingCustomerId != null) {
      final existing = customerById(input.existingCustomerId!);
      if (existing == null || existing.businessId != input.businessId) {
        throw ArgumentError.value(input.existingCustomerId, 'customerId');
      }
      customer = existing;
    } else {
      final name = input.newCustomerName?.trim() ?? '';
      if (name.isEmpty) throw ArgumentError('A customer name is required');
      customer = DemoCustomer(
        id: _newId('cust'),
        businessId: input.businessId,
        name: LocalizedText.same(name),
        phonePlaceholder:
            '01X-XXXX-${(_customers.length + 1).toString().padLeft(4, '0')}',
        vehicleIds: const [],
      );
      _customers.add(customer);
    }

    final vehicle = DemoVehicle(
      id: _newId('veh'),
      ownerId: customer.id,
      make: input.make.trim(),
      model: input.model.trim(),
      year: input.year,
      engineDisplacement: input.engineDisplacement.trim(),
      mileageKm: input.mileageKm,
      plate: 'DEMO-${(_vehicles.length + 1).toString().padLeft(4, '0')}',
      mileageUpdatedAt: _clock(),
    );
    _vehicles.add(vehicle);
    final updated = customer.copyWith(
      vehicleIds: [...customer.vehicleIds, vehicle.id],
    );
    _replaceCustomer(updated);
    return updated;
  }

  @override
  void requestConsent(String customerId) =>
      _setConsent(customerId, DemoConsentState.pending);

  @override
  void respondToAccessRequest(String customerId, {required bool approve}) {
    final customer = customerById(customerId);
    if (customer == null ||
        customer.linkedCarOwnerId != _carOwner.id ||
        customer.consent != DemoConsentState.pending) {
      throw ArgumentError.value(customerId, 'customerId', 'No pending request');
    }
    // Only the consent state changes: existing history is not exposed by
    // rejection, and approval does not backfill earlier invoices.
    _replaceCustomer(
      customer.copyWith(
        consent: approve
            ? DemoConsentState.approved
            : DemoConsentState.rejected,
      ),
    );
  }

  /// Consent only exists for customers who have an AutoTeil account.
  void _setConsent(String customerId, DemoConsentState state) {
    final customer = customerById(customerId);
    if (customer == null || !customer.hasAutoTeilAccount) {
      throw ArgumentError.value(customerId, 'customerId');
    }
    _replaceCustomer(customer.copyWith(consent: state));
  }

  // ------------------------------------------------- car owner (P2)

  DemoVehicle _ownerVehicle(String vehicleId) {
    final vehicle = vehicleById(vehicleId);
    if (vehicle == null || vehicle.ownerId != _carOwner.id) {
      throw ArgumentError.value(vehicleId, 'vehicleId', 'Not an owner vehicle');
    }
    return vehicle;
  }

  void _validateVehicle(VehicleInput input) {
    final maxYear = _clock().year + 1;
    if (input.make.trim().isEmpty ||
        input.model.trim().isEmpty ||
        input.engineDisplacement.trim().isEmpty ||
        input.year < DemoLimits.minVehicleYear ||
        input.year > maxYear ||
        input.mileageKm < 0) {
      throw ArgumentError('Invalid vehicle details');
    }
  }

  String? _optional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  DemoVehicle addOwnerVehicle(VehicleInput input) {
    _validateVehicle(input);
    final vehicle = DemoVehicle(
      id: _newId('veh'),
      ownerId: _carOwner.id,
      make: input.make.trim(),
      model: input.model.trim(),
      year: input.year,
      engineDisplacement: input.engineDisplacement.trim(),
      engineCode: _optional(input.engineCode),
      mileageKm: input.mileageKm,
      plate: 'DEMO-${(_vehicles.length + 1).toString().padLeft(4, '0')}',
      mileageUpdatedAt: _clock(),
    );
    _vehicles.add(vehicle);
    return vehicle;
  }

  @override
  DemoVehicle updateOwnerVehicle(String vehicleId, VehicleInput input) {
    final vehicle = _ownerVehicle(vehicleId);
    _validateVehicle(input);
    final updated = DemoVehicle(
      id: vehicle.id,
      ownerId: vehicle.ownerId,
      make: input.make.trim(),
      model: input.model.trim(),
      year: input.year,
      engineDisplacement: input.engineDisplacement.trim(),
      engineCode: _optional(input.engineCode),
      mileageKm: vehicle.mileageKm,
      plate: vehicle.plate,
      mileageUpdatedAt: vehicle.mileageUpdatedAt,
    );
    _replaceVehicle(updated);
    return updated;
  }

  @override
  DemoVehicle updateMileage(String vehicleId, int mileageKm) {
    final vehicle = _ownerVehicle(vehicleId);
    if (mileageKm < vehicle.mileageKm) {
      throw MileageRejected(vehicle.mileageKm);
    }
    final updated = vehicle.copyWith(
      mileageKm: mileageKm,
      mileageUpdatedAt: _clock(),
    );
    _replaceVehicle(updated);
    return updated;
  }

  @override
  DemoMaintenanceRecord addManualService(ManualServiceInput input) {
    final vehicle = _ownerVehicle(input.vehicleId);
    final now = _clock();
    if (input.title.trim().isEmpty ||
        input.mileageKm < 0 ||
        !input.performedAt.isBefore(
          DateTime(now.year, now.month, now.day + 1),
        ) ||
        (input.amount != null && !(input.amount!.piastres > 0))) {
      throw ArgumentError('Invalid service entry');
    }
    DemoMaintenanceItem? tracked;
    if (input.trackerItemId != null) {
      tracked = _find(_trackerItems, (t) => t.id == input.trackerItemId);
      if (tracked == null || tracked.vehicleId != vehicle.id) {
        throw ArgumentError.value(input.trackerItemId, 'trackerItemId');
      }
    }

    final record = DemoMaintenanceRecord(
      id: _newId('rec'),
      vehicleId: vehicle.id,
      performedAt: input.performedAt,
      mileageKm: input.mileageKm,
      title: LocalizedText.same(input.title.trim()),
      source: MaintenanceRecordSource.customerManual,
      providerName: _optional(input.providerName),
      amount: input.amount,
      partsReplaced: _optional(input.partsReplaced),
      notes: _optional(input.notes),
    );
    _records.add(record);

    // Only a newer service resets the tracked item.
    if (tracked != null &&
        input.performedAt.isAfter(tracked.lastServiceDate) &&
        input.mileageKm >= tracked.lastServiceKm) {
      final index = _trackerItems.indexWhere((t) => t.id == tracked!.id);
      _trackerItems[index] = tracked.copyWith(
        lastServiceDate: input.performedAt,
        lastServiceKm: input.mileageKm,
      );
    }
    if (input.mileageKm > vehicle.mileageKm) {
      _replaceVehicle(
        vehicle.copyWith(mileageKm: input.mileageKm, mileageUpdatedAt: now),
      );
    }
    return record;
  }

  @override
  void markNotificationsRead() {
    _notifications = [for (final n in _notifications) n.markRead()];
  }

  @override
  void reset() => _load();

  // ---------------------------------------------------------------- helpers

  void _validateProduct(ProductInput input) {
    if (input.name.en.trim().isEmpty ||
        input.brand.trim().isEmpty ||
        input.category.en.trim().isEmpty) {
      throw ArgumentError('Product name, brand and category are required');
    }
    if (input.purchaseCost.isNegative || !(input.sellingPrice.piastres > 0)) {
      throw ArgumentError('Invalid product prices');
    }
    if (input.lowStockThreshold < 0) {
      throw ArgumentError.value(input.lowStockThreshold, 'lowStockThreshold');
    }
  }

  void _validateService(ServiceInput input) {
    if (input.name.en.trim().isEmpty || !(input.indicativePrice.piastres > 0)) {
      throw ArgumentError('Invalid service');
    }
  }

  void _replaceProduct(DemoProduct product) {
    _products[_products.indexWhere((p) => p.id == product.id)] = product;
  }

  void _replaceVehicle(DemoVehicle vehicle) {
    _vehicles[_vehicles.indexWhere((v) => v.id == vehicle.id)] = vehicle;
  }

  void _replaceCustomer(DemoCustomer customer) {
    _customers[_customers.indexWhere((c) => c.id == customer.id)] = customer;
  }

  static T? _find<T>(List<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
