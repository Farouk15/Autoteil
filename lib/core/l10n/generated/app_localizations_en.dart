// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AutoTeil';

  @override
  String get demoModeLabel => 'Demo mode';

  @override
  String get demoModeExplanation =>
      'All data is fictional and stays on this device for this session only. Nothing is sent to a server or to real people.';

  @override
  String get roleSelectorTitle => 'Choose a demo experience';

  @override
  String get roleSelectorSubtitle =>
      'Demo shortcut — this is not a real sign-in.';

  @override
  String get heroEyebrow => 'AUTOTEIL · CAIRO & GIZA';

  @override
  String get heroTitle => 'Precision care for the car you love.';

  @override
  String get heroSubtitle =>
      'Your garage, service history and trusted workshops — engineered into one place.';

  @override
  String get heroCta => 'Get started';

  @override
  String get heroImageLabel => 'Red sports car on a desert road';

  @override
  String get roleCarOwnerTitle => 'Car Owner';

  @override
  String get roleCarOwnerDescription =>
      'Garage, maintenance history, service centers and spare parts.';

  @override
  String get roleServiceCenterTitle => 'Service Center';

  @override
  String get roleServiceCenterDescription =>
      'Customers, services, inventory, invoices and reports.';

  @override
  String get rolePartsStoreTitle => 'Spare Parts Store';

  @override
  String get rolePartsStoreDescription =>
      'Products, stock, sales invoices and storefront.';

  @override
  String roleEnterSemantics(String role) {
    return 'Enter the $role demo';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navCenters => 'Centers';

  @override
  String get navParts => 'Parts';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navInvoices => 'Invoices';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navProducts => 'Products';

  @override
  String get navStorefront => 'Storefront';

  @override
  String get navMore => 'More';

  @override
  String get navServices => 'Services';

  @override
  String get navReports => 'Reports';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get changeLanguageTooltip => 'Change language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get settingsDemoSection => 'Demo';

  @override
  String get switchRole => 'Switch demo role';

  @override
  String get switchRoleSubtitle => 'Return to the demo role selector';

  @override
  String get resetDemoData => 'Reset demo data';

  @override
  String get resetDemoDataSubtitle =>
      'Restore all sample data to its original state';

  @override
  String get resetDemoConfirmTitle => 'Reset demo data?';

  @override
  String get resetDemoConfirmBody =>
      'All changes made during this demo session will be discarded. Language and theme settings are kept.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionReset => 'Reset';

  @override
  String get resetDemoDone => 'Demo data has been reset.';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get selectedVehicle => 'Selected vehicle';

  @override
  String vehicleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registered vehicles',
      one: '1 registered vehicle',
    );
    return '$_temp0';
  }

  @override
  String get labelMileage => 'Mileage';

  @override
  String get labelEngine => 'Engine';

  @override
  String get labelYear => 'Year';

  @override
  String get labelPlate => 'Plate';

  @override
  String mileageValue(String value) {
    return '$value km';
  }

  @override
  String moneyValue(String amount) {
    return 'EGP $amount';
  }

  @override
  String get labelBranch => 'Branch';

  @override
  String get demoBranchName => 'Main Branch (demo)';

  @override
  String get metricProducts => 'Products';

  @override
  String get metricCustomers => 'Customers';

  @override
  String get metricLowStock => 'Low stock';

  @override
  String get demoUserNote => 'Fictional demo account';

  @override
  String get statusOk => 'OK';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusDue => 'Due soon';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get indicativeDemoPrice => 'Indicative demo price';

  @override
  String get leaveRoleTitle => 'Leave this demo role?';

  @override
  String get leaveRoleBody =>
      'You will return to the demo role selector. Demo data is kept.';

  @override
  String get actionLeave => 'Leave';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDone => 'Done';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get actionRemove => 'Remove';

  @override
  String get viewAll => 'View all';

  @override
  String get validationRequired => 'Required';

  @override
  String get validationPositiveAmount => 'Enter an amount greater than zero';

  @override
  String get validationAmount => 'Enter a valid amount (e.g. 1250 or 1250.50)';

  @override
  String get validationWholeNumber => 'Enter a whole number';

  @override
  String get validationPositiveWholeNumber =>
      'Enter a whole number greater than zero';

  @override
  String validationYear(int min, int max) {
    return 'Enter a year between $min and $max';
  }

  @override
  String get noResultsTitle => 'No matching results';

  @override
  String get noResultsBody => 'Try a different search or filter.';

  @override
  String get periodLast30Days => '30 days';

  @override
  String get periodLast90Days => '90 days';

  @override
  String get periodThisYear => 'This year';

  @override
  String get metricGrossSales => 'Gross sales';

  @override
  String get metricInvoices => 'Invoices';

  @override
  String get grossSalesNote =>
      'Gross sales are invoice totals before any costs — not profit.';

  @override
  String get lowStockAlerts => 'Low-stock alerts';

  @override
  String get noLowStock => 'All products are above their low-stock level.';

  @override
  String get recentInvoices => 'Recent invoices';

  @override
  String get noInvoicesTitle => 'No invoices yet';

  @override
  String get noInvoicesBody => 'Create a demo invoice to see it here.';

  @override
  String get newDemoInvoice => 'New demo invoice';

  @override
  String chartSemantics(String summary) {
    return 'Bar chart: $summary';
  }

  @override
  String get customersSearchHint => 'Search by name, phone or vehicle';

  @override
  String get vehicleIntake => 'Vehicle intake';

  @override
  String get customerVehicles => 'Vehicles';

  @override
  String get customerInvoices => 'Invoices at this center';

  @override
  String get noCustomerInvoices => 'No invoices for this customer yet.';

  @override
  String get customerNoVehicles => 'No vehicles recorded.';

  @override
  String get labelPhone => 'Phone';

  @override
  String get phonePlaceholderNote => 'Demo placeholder — not a real number.';

  @override
  String get noCustomersTitle => 'No customers yet';

  @override
  String get noCustomersBody => 'Record a vehicle intake to add a customer.';

  @override
  String get protectedHistoryTitle => 'AutoTeil service history';

  @override
  String get protectedHistoryLocked =>
      'This history belongs to the customer and is private. The customer must approve access first.';

  @override
  String get requestAccess => 'Request access';

  @override
  String get consentApproved => 'Access approved (simulated)';

  @override
  String get accessRequestSent =>
      'Access request sent. The customer can approve or reject it in their AutoTeil notifications.';

  @override
  String get accessRequestAwaiting =>
      'Waiting for the customer to approve or reject this request in AutoTeil.';

  @override
  String get consentPending =>
      'Access requested — awaiting customer (simulated)';

  @override
  String get consentRejected => 'Customer declined access (simulated)';

  @override
  String get noAutoTeilAccount =>
      'This customer has no linked AutoTeil account. Only this center\'s invoices are shown.';

  @override
  String get noHistoryRecords => 'No service records yet.';

  @override
  String get recordedByOwner => 'Added by owner';

  @override
  String get recordedByCenter => 'Recorded by service center';

  @override
  String get providerUnknown => 'Provider unknown';

  @override
  String get createInvoiceForCustomer => 'Create invoice for this customer';

  @override
  String get intakeCustomerSection => 'Customer';

  @override
  String get intakeExistingCustomer => 'Existing customer';

  @override
  String get intakeNewCustomer => 'New customer';

  @override
  String get fieldCustomerName => 'Customer name';

  @override
  String get fieldSelectCustomer => 'Select customer';

  @override
  String get intakeVehicleSection => 'Vehicle';

  @override
  String get fieldMake => 'Make';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldYear => 'Model year';

  @override
  String get fieldEngine => 'Engine (e.g. 1.6L)';

  @override
  String get fieldMileage => 'Current mileage (km)';

  @override
  String get intakeSave => 'Save intake';

  @override
  String get intakeSaved => 'Vehicle intake saved.';

  @override
  String get addService => 'Add service';

  @override
  String get editService => 'Edit service';

  @override
  String get fieldServiceName => 'Service name';

  @override
  String get fieldPricingType => 'Pricing type';

  @override
  String get pricingFixed => 'Fixed price';

  @override
  String get pricingVariable => 'Variable price';

  @override
  String get fieldPrice => 'Price (EGP)';

  @override
  String get fieldStartingPrice => 'Starting price (EGP)';

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String get serviceSaved => 'Service saved.';

  @override
  String get noServicesTitle => 'No services yet';

  @override
  String get noServicesBody => 'Add the services this center offers.';

  @override
  String get noBookingNote =>
      'Services are listed for pricing and invoicing only. AutoTeil has no appointment booking.';

  @override
  String get inventorySearchHint => 'Search products or brands';

  @override
  String get filterAll => 'All';

  @override
  String get filterLowStock => 'Low stock';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get fieldProductName => 'Product name';

  @override
  String get fieldBrand => 'Manufacturer / brand';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldCondition => 'Condition';

  @override
  String get fieldPurchaseCost => 'Purchase cost (EGP)';

  @override
  String get fieldSellingPrice => 'Selling price (EGP)';

  @override
  String get fieldInitialQuantity => 'Initial quantity';

  @override
  String get fieldLowStockThreshold => 'Low-stock level';

  @override
  String get fieldCompatibility => 'Compatible vehicles (optional)';

  @override
  String get compatibilityHelper =>
      'Separate with commas, e.g. BMW 320i (2016–2022). Leave empty for universal products.';

  @override
  String get conditionNew => 'New';

  @override
  String get conditionImported => 'Imported';

  @override
  String get conditionUsed => 'Used';

  @override
  String get labelBrand => 'Brand';

  @override
  String get labelCategory => 'Category';

  @override
  String get labelCondition => 'Condition';

  @override
  String get labelPurchaseCost => 'Purchase cost';

  @override
  String get labelSellingPrice => 'Selling price';

  @override
  String get labelLowStockThreshold => 'Low-stock level';

  @override
  String get labelCompatibility => 'Compatibility';

  @override
  String get universalFit => 'Universal fit';

  @override
  String get stockBadgeLow => 'Low stock';

  @override
  String get stockBadgeOut => 'Out of stock';

  @override
  String get stockBadgeOk => 'In stock';

  @override
  String quantityInStock(String count) {
    return '$count in stock';
  }

  @override
  String get productSaved => 'Product saved.';

  @override
  String get noProductsTitle => 'No products yet';

  @override
  String get noProductsBody => 'Add a product to start tracking stock.';

  @override
  String get adjustStock => 'Adjust stock';

  @override
  String get adjustAdd => 'Add';

  @override
  String get adjustRemove => 'Remove';

  @override
  String get fieldAdjustQuantity => 'Quantity';

  @override
  String get fieldReason => 'Reason (required)';

  @override
  String get reasonCountCorrection => 'Stock count correction';

  @override
  String get reasonDamaged => 'Damaged item';

  @override
  String get reasonSoldOutside => 'Sold outside AutoTeil';

  @override
  String get reasonReceived => 'Received from supplier';

  @override
  String stockWouldBeNegative(String count) {
    return 'Stock cannot go below zero (available: $count).';
  }

  @override
  String get stockAdjusted => 'Stock updated.';

  @override
  String get stockAdjustments => 'Manual stock adjustments';

  @override
  String get noStockAdjustments => 'No manual adjustments yet.';

  @override
  String get invoicesSearchHint => 'Search by invoice number or customer';

  @override
  String get labelInvoiceNumber => 'Invoice no.';

  @override
  String get labelDate => 'Date';

  @override
  String get labelCustomer => 'Customer';

  @override
  String get labelVehicle => 'Vehicle';

  @override
  String get labelMileageAtService => 'Mileage at service';

  @override
  String get demoInvoiceBanner => 'Demo Invoice — Not a Tax Invoice';

  @override
  String get demoInvoiceFootnote =>
      'Simulated preview for demonstration only. Not a legally compliant tax invoice; no PDF has been issued or sent.';

  @override
  String get createInvoiceTitle => 'New demo invoice';

  @override
  String get invoiceWalkIn => 'Walk-in / other customer';

  @override
  String get invoiceNoVehicle => 'No vehicle';

  @override
  String get fieldCurrentMileage => 'Current mileage (km)';

  @override
  String lastRecordedMileage(String value) {
    return 'Last recorded: $value';
  }

  @override
  String get invoiceItemsSection => 'Items';

  @override
  String get addServiceLine => 'Add service';

  @override
  String get addPartLine => 'Add part';

  @override
  String get noLinesYet => 'No items yet. Add services or parts.';

  @override
  String get lineTypeService => 'Service';

  @override
  String get lineTypePart => 'Part';

  @override
  String get fieldUnitPrice => 'Unit price (EGP)';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String quantityLabel(String count) {
    return 'Quantity $count';
  }

  @override
  String availableCount(String count) {
    return '$count available';
  }

  @override
  String get invoiceSummary => 'Summary';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get invoiceTotal => 'Total';

  @override
  String get createDemoInvoice => 'Create Demo Invoice';

  @override
  String get creatingInvoice => 'Creating…';

  @override
  String get discardInvoiceTitle => 'Discard this invoice?';

  @override
  String get discardInvoiceBody =>
      'Nothing has been saved. Stock, sales and history stay unchanged.';

  @override
  String get issueMissingCustomer => 'Select a customer or enter a name.';

  @override
  String get issueNoLines => 'Add at least one service or part.';

  @override
  String get issueInvalidQuantity => 'Quantities must be at least 1.';

  @override
  String get issueInvalidPrice => 'Prices must be greater than zero.';

  @override
  String get issueMissingMileage =>
      'Enter the current mileage for the selected vehicle.';

  @override
  String issueMileageBelow(String value) {
    return 'Mileage cannot be lower than the last recorded $value.';
  }

  @override
  String issueInsufficientStock(String name) {
    return 'Not enough stock for $name.';
  }

  @override
  String get issueUnknownItem => 'An item is no longer available.';

  @override
  String get invoiceCreatedTitle => 'Demo invoice created';

  @override
  String get invoiceCreatedBody =>
      'Sales, the invoice list and stock were updated locally.';

  @override
  String get historyEntryAdded =>
      'A service entry was added to the customer\'s AutoTeil vehicle history (demo).';

  @override
  String get historyWithheldNoConsent =>
      'Saved in this center\'s records only. It was not added to the customer\'s AutoTeil vehicle history because the customer has not approved access.';

  @override
  String get sellingBelowCostWarning =>
      'Selling price is below the purchase cost. Saving is still allowed.';

  @override
  String lineBelowCostWarning(String cost) {
    return 'Below purchase cost ($cost). This line sells at a loss; saving is still allowed.';
  }

  @override
  String get selectServiceTitle => 'Select a service';

  @override
  String get selectPartTitle => 'Select a part';

  @override
  String get searchServicesHint => 'Search services';

  @override
  String get searchPartsHint => 'Search parts';

  @override
  String get noMoreStock => 'No more stock available for this part.';

  @override
  String get reportsNote =>
      'All figures are calculated from the demo invoices and stock adjustments.';

  @override
  String get reportGrossSalesByMonth => 'Gross sales by month';

  @override
  String get reportTotalSixMonths => 'Total, last 6 months';

  @override
  String get reportPartsGrossProfit => 'Gross profit on parts';

  @override
  String get reportPartsRevenue => 'Parts revenue';

  @override
  String get reportPartsCost => 'Parts purchase cost';

  @override
  String get reportServiceRevenue => 'Service revenue (not included)';

  @override
  String get reportGrossProfitExplanation =>
      'Gross profit on parts = parts revenue − parts purchase cost. Service labour has no recorded cost, so it is excluded. This is not net profit: rent, salaries and other expenses are not included.';

  @override
  String get reportProductMovement => 'Product sales & stock movement';

  @override
  String get reportSold => 'Sold';

  @override
  String get reportAdjusted => 'Adjusted';

  @override
  String get reportInStock => 'In stock';

  @override
  String get reportTopServices => 'Most frequent services';

  @override
  String get reportTopProducts => 'Top-selling parts';

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String unitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get noReportData => 'No sales yet.';

  @override
  String get homeSpendingThisYear => 'Spent this year';

  @override
  String get homeSpendingSinceJoining => 'Since joining AutoTeil';

  @override
  String get spendingNote =>
      'Totals of the amounts recorded in your service history (demo figures).';

  @override
  String get homeMaintenanceTitle => 'Upcoming maintenance';

  @override
  String get homeAllGood =>
      'Nothing needs attention right now for this vehicle.';

  @override
  String get estimatesNote =>
      'Due dates and mileage are estimates based on service intervals and your last recorded mileage.';

  @override
  String get shortcutsTitle => 'Shortcuts';

  @override
  String get shortcutHistory => 'Service history';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
      zero: 'No unread notifications',
    );
    return '$_temp0';
  }

  @override
  String get notificationsDemoNote =>
      'Sample reminders shown inside the demo. No real push notifications are sent.';

  @override
  String get noNotifications => 'No notifications.';

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String get editVehicle => 'Edit vehicle';

  @override
  String get vehicleSelectedBadge => 'Selected';

  @override
  String get setAsSelected => 'Set as selected vehicle';

  @override
  String vehicleSelectedDone(String name) {
    return '$name is now your selected vehicle.';
  }

  @override
  String get vehicleSaved => 'Vehicle saved.';

  @override
  String get fieldEngineCode => 'Engine code (optional)';

  @override
  String get labelEngineCode => 'Engine code';

  @override
  String get updateMileage => 'Update mileage';

  @override
  String get fieldNewMileage => 'New mileage (km)';

  @override
  String get mileageUpdated => 'Mileage updated.';

  @override
  String mileageLastUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get platePlaceholderNote =>
      'Demo plate placeholder — not a real registration.';

  @override
  String get vehicleMaintenance => 'Maintenance & history';

  @override
  String get noVehiclesTitle => 'No vehicles yet';

  @override
  String get noVehiclesBody =>
      'Add your first vehicle to track its maintenance.';

  @override
  String get maintenanceTitle => 'Maintenance';

  @override
  String get remindersTitle => 'Maintenance reminders';

  @override
  String get historyTitle => 'Service history';

  @override
  String get addPastService => 'Add past service';

  @override
  String dueAtKm(String km) {
    return 'Due at $km';
  }

  @override
  String dueByDate(String date) {
    return 'Due by $date';
  }

  @override
  String kmLeft(String km) {
    return '$km left';
  }

  @override
  String kmOverdue(String km) {
    return '$km overdue';
  }

  @override
  String reminderLastDone(String date, String km) {
    return 'Last done $date at $km';
  }

  @override
  String get noReminders => 'No tracked maintenance items for this vehicle.';

  @override
  String get recordDetailTitle => 'Service details';

  @override
  String get labelProvider => 'Service center';

  @override
  String get labelAmount => 'Amount';

  @override
  String get labelPartsReplaced => 'Parts replaced';

  @override
  String get labelNotes => 'Notes';

  @override
  String get labelServicesDone => 'Services';

  @override
  String get labelRecordedBy => 'Recorded by';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String invoiceReference(String number) {
    return 'From demo invoice $number';
  }

  @override
  String get fieldServiceTitle => 'Service performed';

  @override
  String get fieldServiceDate => 'Service date';

  @override
  String get fieldServiceMileage => 'Mileage at service (km)';

  @override
  String get fieldProviderOptional => 'Service center (optional)';

  @override
  String get fieldAmountOptional => 'Amount (EGP, optional)';

  @override
  String get fieldPartsOptional => 'Parts replaced (optional)';

  @override
  String get fieldNotesOptional => 'Notes (optional)';

  @override
  String get fieldTrackerItem => 'Resets reminder (optional)';

  @override
  String get trackerNone => 'None';

  @override
  String get changeDate => 'Change date';

  @override
  String get manualServiceSaved => 'Service added to your history.';

  @override
  String get historyPrivateNote =>
      'Your service history is private. Service centers can see it only after you approve their access.';

  @override
  String get centersSearchHint => 'Search centers, areas or brands';

  @override
  String get filterMake => 'Brand';

  @override
  String get filterSpecialty => 'Specialty';

  @override
  String get filterAny => 'Any';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String demoRating(String rating) {
    return '$rating demo rating';
  }

  @override
  String get labelSupportedMakes => 'Supported brands';

  @override
  String get labelSpecialties => 'Specialties';

  @override
  String get labelOpeningHours => 'Opening hours';

  @override
  String get labelArea => 'Area';

  @override
  String get centerServicesTitle => 'Services and indicative prices';

  @override
  String get noCenterServices => 'No services listed yet.';

  @override
  String get contactAction => 'Contact';

  @override
  String contactSheetTitle(String name) {
    return 'Contact $name';
  }

  @override
  String get contactSheetNote =>
      'Demo only: this is a placeholder number. No call or message is made.';

  @override
  String get actionClose => 'Close';

  @override
  String get locationNote =>
      'Shown by area only. The demo has no map or distance information.';

  @override
  String get partsSearchHint => 'Search parts, brands or categories';

  @override
  String get filtersButton => 'Filters';

  @override
  String filtersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String fitsMyVehicle(String name) {
    return 'Fits my $name';
  }

  @override
  String get filterPrice => 'Price';

  @override
  String get priceAny => 'Any price';

  @override
  String priceUnder(String amount) {
    return 'Under $amount';
  }

  @override
  String priceBetween(String low, String high) {
    return '$low – $high';
  }

  @override
  String priceOver(String amount) {
    return 'Over $amount';
  }

  @override
  String get filterAllBrands => 'All brands';

  @override
  String get filterAllCategories => 'All categories';

  @override
  String get showResults => 'Show results';

  @override
  String partsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts found',
      one: '1 part found',
    );
    return '$_temp0';
  }

  @override
  String get partsSearchOnlyNote =>
      'Search and browse only. Contact the store directly — AutoTeil has no cart or ordering.';

  @override
  String get availabilityIn => 'In stock';

  @override
  String get availabilityLimited => 'Limited stock';

  @override
  String get availabilityOut => 'Out of stock';

  @override
  String fitsYourVehicle(String name) {
    return 'Fits your $name';
  }

  @override
  String notListedForVehicle(String name) {
    return 'Not listed for your $name';
  }

  @override
  String get labelStore => 'Store';

  @override
  String get storeProductsTitle => 'Products from this store';

  @override
  String get noStoreProducts => 'No products listed yet.';

  @override
  String get accessRequestsTitle => 'Service history access requests';

  @override
  String accessRequestBody(String center, String vehicles) {
    return '$center asks to view your service history for: $vehicles';
  }

  @override
  String get accessRequestExplain =>
      'Approve to let this center see your service history and add future services to it. Earlier invoices are not added. Reject to keep your history private.';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionReject => 'Reject';

  @override
  String accessApprovedDone(String center) {
    return '$center can now see your service history.';
  }

  @override
  String accessRejectedDone(String center) {
    return 'Request from $center rejected. Your history stays private.';
  }

  @override
  String get storefrontPreviewNote =>
      'Preview: this is how car owners see your store and products in AutoTeil. Price, stock and compatibility changes appear here and in customer search immediately.';

  @override
  String compatibleWith(String vehicles) {
    return 'Compatible with: $vehicles';
  }

  @override
  String get perfTitle => 'Gross sales & gross profit';

  @override
  String get perfPrev30 => 'the previous 30 days';

  @override
  String get perfPrev90 => 'the previous 90 days';

  @override
  String get perfPrevYear => 'the same period last year';

  @override
  String perfVs(String period) {
    return 'vs $period';
  }

  @override
  String perfUp(String percent) {
    return 'Up $percent';
  }

  @override
  String perfDown(String percent) {
    return 'Down $percent';
  }

  @override
  String get perfNoChange => 'No change';

  @override
  String get perfNoBaseline => 'No earlier data';

  @override
  String perfSummaryUp(String percent, String period) {
    return 'Gross sales are up $percent compared with $period.';
  }

  @override
  String perfSummaryDown(String percent, String period) {
    return 'Gross sales are down $percent compared with $period.';
  }

  @override
  String perfSummaryFlat(String period) {
    return 'Gross sales are unchanged compared with $period.';
  }

  @override
  String perfSummaryNoBaseline(String period) {
    return 'No sales were recorded in $period, so there is nothing to compare yet.';
  }

  @override
  String get perfChartTitle => 'Last 6 months';

  @override
  String get perfPrevMonth => 'the previous month';

  @override
  String get perfNoSalesPrevMonth => 'No sales in the previous month';

  @override
  String get perfShowTable => 'Show as table';

  @override
  String get perfShowChart => 'Show as chart';

  @override
  String get perfMonth => 'Month';

  @override
  String get myGarage => 'My Garage';

  @override
  String get mapViewButton => 'Map view';

  @override
  String get mapTitle => 'Centers map';

  @override
  String get mapListView => 'List view';

  @override
  String get mapLocating => 'Finding your location…';

  @override
  String get mapLocationShown => 'Your approximate location is shown in blue.';

  @override
  String get mapLocationDenied =>
      'Location permission was not given, so your position isn\'t shown. You can still browse all centers on the map.';

  @override
  String get mapLocationUnavailable =>
      'Your location is unavailable right now, so your position isn\'t shown. You can still browse all centers on the map.';

  @override
  String get mapYourLocation => 'Your location';

  @override
  String get mapGoToMyLocation => 'Go to my location';

  @override
  String get mapShowAllCenters => 'Show all centers';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapViewCenterDetails => 'View center details';

  @override
  String get mapCloseCard => 'Close';

  @override
  String mapCenterMarker(String name, String area) {
    return '$name, $area. Tap for details';
  }

  @override
  String get mapDemoLocationsNote =>
      'Demo map positions are fictional and approximate.';

  @override
  String get mapAttribution => '© OpenStreetMap contributors';

  @override
  String get loadingRideReady => 'Getting your ride ready…';
}
