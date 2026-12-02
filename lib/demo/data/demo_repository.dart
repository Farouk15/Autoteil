import '../logic/demo_inputs.dart';
import '../logic/invoice_logic.dart';
import '../models/demo_business.dart';
import '../models/demo_catalog.dart';
import '../models/demo_invoice.dart';
import '../models/demo_maintenance.dart';
import '../models/demo_people.dart';
import '../models/demo_vehicle.dart';

/// Read-only view of the demo data used by the UI.
///
/// Screens depend on this interface rather than on seed data, so a
/// production data source can replace the demo implementation later without
/// rewriting the UI (DEMO_SCOPE.md §2, §11).
abstract interface class DemoDataView {
  /// Current time used for dates and reporting periods.
  DateTime now();

  DemoCarOwner get carOwner;

  List<DemoVehicle> vehiclesOfOwner(String ownerId);
  DemoVehicle? vehicleById(String id);

  /// The car owner's currently selected vehicle id.
  String get selectedVehicleId;

  List<DemoBusiness> businesses({BusinessType? type});
  DemoBusiness? businessById(String id);

  List<DemoCustomer> customersOf(String businessId);
  DemoCustomer? customerById(String id);

  /// Pending service-history access requests for the car owner's linked
  /// customer records (one per requesting center).
  List<DemoCustomer> pendingAccessRequests(String ownerId);

  List<DemoProduct> productsOf(String businessId);
  List<DemoProduct> get allProducts;
  DemoProduct? productById(String id);

  List<DemoService> servicesOf(String businessId);
  DemoService? serviceById(String id);

  /// Invoices of a business, newest first.
  List<DemoInvoice> invoicesOf(String businessId);
  DemoInvoice? invoiceById(String id);

  /// Manual stock adjustments of a business, newest first.
  List<DemoStockAdjustment> stockAdjustmentsOf(String businessId);

  /// Service history for a vehicle, newest first.
  List<DemoMaintenanceRecord> historyOf(String vehicleId);
  List<DemoMaintenanceItem> trackerOf(String vehicleId);
  List<DemoNotification> get notifications;
}

/// Read and write access to the local demo data.
///
/// All writes are local and in-memory. Each write validates its input and
/// either applies completely or throws without changing anything — the demo
/// analogue of a database transaction. It is NOT a security boundary.
abstract interface class DemoRepository implements DemoDataView {
  /// Selects which of the car owner's vehicles is active.
  void selectVehicle(String vehicleId);

  /// Confirms a demo invoice: saves it, deducts product stock, updates the
  /// vehicle mileage and, for linked customers with maintenance work, adds a
  /// service-history entry. Idempotent per [InvoiceDraft.draftId].
  ///
  /// Throws [InvoiceRejected] when the draft is invalid.
  InvoiceResult createInvoice(InvoiceDraft draft);

  /// Manual stock correction with a required reason.
  ///
  /// Throws [StockAdjustmentRejected] if stock would become negative.
  DemoStockAdjustment adjustStock({
    required String productId,
    required int quantityDelta,
    required String reason,
  });

  DemoProduct addProduct(String businessId, ProductInput input);
  DemoProduct updateProduct(String productId, ProductInput input);

  DemoService addService(String businessId, ServiceInput input);
  DemoService updateService(String serviceId, ServiceInput input);

  /// Records a vehicle presented for service; returns the customer.
  DemoCustomer recordIntake(IntakeInput input);

  /// A service center asks a linked customer for access (state: pending).
  /// Only the customer can answer, via [respondToAccessRequest].
  void requestConsent(String customerId);

  /// The car owner answers a PENDING access request. Approval lets the center
  /// view the history and add future invoices; earlier invoices are never
  /// backfilled. Rejection keeps the history private.
  void respondToAccessRequest(String customerId, {required bool approve});

  // ------------------------------------------------- car owner (P2)

  /// Adds a vehicle to the car owner's garage; returns it.
  DemoVehicle addOwnerVehicle(VehicleInput input);

  /// Edits an owner vehicle's details (not its mileage).
  DemoVehicle updateOwnerVehicle(String vehicleId, VehicleInput input);

  /// Records a new mileage reading. Throws [MileageRejected] if lower than
  /// the recorded value.
  DemoVehicle updateMileage(String vehicleId, int mileageKm);

  /// Adds a manual historical service to an owner vehicle. Optionally
  /// resets a tracked maintenance item and raises the vehicle mileage when
  /// the entry is newer than the recorded reading.
  DemoMaintenanceRecord addManualService(ManualServiceInput input);

  /// Marks all sample notifications as read.
  void markNotificationsRead();

  /// Restores the exact initial fixture state.
  void reset();
}
