import 'package:flutter/widgets.dart';

import '../data/demo_repository.dart';
import '../logic/demo_inputs.dart';
import '../logic/invoice_logic.dart';
import '../models/demo_catalog.dart';
import '../models/demo_maintenance.dart';
import '../models/demo_people.dart';
import '../models/demo_vehicle.dart';

/// Application-layer entry point for demo data.
///
/// Widgets read through [data] (read-only) and change data only through
/// controller actions, which write to the repository and then notify
/// listeners. Business rules live in `lib/demo/logic`, not in widgets.
class DemoController extends ChangeNotifier {
  DemoController(this._repository);

  final DemoRepository _repository;

  DemoDataView get data => _repository;

  T _write<T>(T Function() action) {
    final result = action();
    notifyListeners();
    return result;
  }

  void selectVehicle(String vehicleId) =>
      _write(() => _repository.selectVehicle(vehicleId));

  /// See [DemoRepository.createInvoice]. Throws [InvoiceRejected].
  InvoiceResult createInvoice(InvoiceDraft draft) =>
      _write(() => _repository.createInvoice(draft));

  /// Throws [StockAdjustmentRejected] when stock would become negative.
  DemoStockAdjustment adjustStock({
    required String productId,
    required int quantityDelta,
    required String reason,
  }) => _write(
    () => _repository.adjustStock(
      productId: productId,
      quantityDelta: quantityDelta,
      reason: reason,
    ),
  );

  DemoProduct addProduct(String businessId, ProductInput input) =>
      _write(() => _repository.addProduct(businessId, input));

  DemoProduct updateProduct(String productId, ProductInput input) =>
      _write(() => _repository.updateProduct(productId, input));

  DemoService addService(String businessId, ServiceInput input) =>
      _write(() => _repository.addService(businessId, input));

  DemoService updateService(String serviceId, ServiceInput input) =>
      _write(() => _repository.updateService(serviceId, input));

  DemoCustomer recordIntake(IntakeInput input) =>
      _write(() => _repository.recordIntake(input));

  // Demo consent only — no real authorization is performed.

  /// Service center: request access. Only the customer can answer.
  void requestConsent(String customerId) =>
      _write(() => _repository.requestConsent(customerId));

  /// Car owner's answer to a pending access request.
  void respondToAccessRequest(String customerId, {required bool approve}) =>
      _write(
        () => _repository.respondToAccessRequest(customerId, approve: approve),
      );

  // ---------------------------------------------------- car owner (P2)

  DemoVehicle addOwnerVehicle(VehicleInput input) =>
      _write(() => _repository.addOwnerVehicle(input));

  DemoVehicle updateOwnerVehicle(String vehicleId, VehicleInput input) =>
      _write(() => _repository.updateOwnerVehicle(vehicleId, input));

  /// Throws [MileageRejected] when lower than the recorded mileage.
  DemoVehicle updateMileage(String vehicleId, int mileageKm) =>
      _write(() => _repository.updateMileage(vehicleId, mileageKm));

  DemoMaintenanceRecord addManualService(ManualServiceInput input) =>
      _write(() => _repository.addManualService(input));

  void markNotificationsRead() => _write(_repository.markNotificationsRead);

  /// Restores the initial demo fixtures (DEMO_SCOPE.md §7).
  void resetDemoData() => _write(_repository.reset);
}

/// Provides [DemoController] to the widget tree.
class DemoScope extends InheritedNotifier<DemoController> {
  const DemoScope({
    super.key,
    required DemoController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Returns the controller and rebuilds the caller when demo data changes.
  static DemoController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoScope>()!.notifier!;

  /// Returns the controller without subscribing (use in callbacks).
  static DemoController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DemoScope>()!.notifier!;
}
