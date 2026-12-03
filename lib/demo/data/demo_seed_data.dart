// AutoTeil DEMO seed data — FICTIONAL ONLY.
//
// Every demo name, price, quantity and figure lives in this file so it can be
// adjusted before a presentation. All businesses, people, brands, plates and
// phone placeholders are invented. Prices are illustrative EGP amounts, not
// market quotations, and must be shown with an "Indicative demo price" label.
//
// Never migrate this data into production (DEMO_SCOPE.md §11).

import '../../core/format/money.dart';
import '../models/demo_business.dart';
import '../models/demo_catalog.dart';
import '../models/demo_invoice.dart';
import '../models/demo_maintenance.dart';
import '../models/demo_people.dart';
import '../models/demo_vehicle.dart';
import '../models/localized_text.dart';

/// Stable ids referenced across the demo (role entry points, tests).
abstract final class DemoIds {
  static const carOwner = 'owner-1';

  static const bmw = 'veh-bmw-320i';
  static const elantra = 'veh-hyundai-elantra';
  static const mercedes = 'veh-mercedes-c200';
  static const golf = 'veh-vw-golf';
  static const bmwX1 = 'veh-bmw-x1';

  static const apex = 'biz-apex-german-auto';
  static const nile = 'biz-nile-motor-works';
  static const prime = 'biz-prime-garage';
  static const autoHub = 'biz-autohub-parts';
  static const gearBox = 'biz-gearbox-spare-parts';
  static const motorLine = 'biz-motorline-store';

  /// Business used by the Service Center demo role.
  static const demoServiceCenter = apex;

  /// Business used by the Spare Parts Store demo role.
  static const demoPartsStore = autoHub;
}

/// Catalog keys that identify the same product across stores.
abstract final class DemoCatalogKeys {
  static const frontBrakePads = 'front-brake-pads';
  static const engineOil5w40 = 'engine-oil-5w40-4l';
  static const oilFilter = 'oil-filter';
  static const frontSuspensionLink = 'front-suspension-link';
  static const airFilter = 'engine-air-filter';
  static const sparkPlugs = 'spark-plugs-set';
  static const alternator = 'alternator';
  static const wiperBlades = 'wiper-blades';
}

/// Immutable snapshot of the full demo data set.
class DemoSeed {
  const DemoSeed({
    required this.carOwner,
    required this.vehicles,
    required this.businesses,
    required this.customers,
    required this.products,
    required this.services,
    required this.invoices,
    required this.maintenanceRecords,
    required this.maintenanceItems,
    required this.notifications,
    required this.initialSelectedVehicleId,
  });

  final DemoCarOwner carOwner;
  final List<DemoVehicle> vehicles;
  final List<DemoBusiness> businesses;
  final List<DemoCustomer> customers;
  final List<DemoProduct> products;
  final List<DemoService> services;
  final List<DemoInvoice> invoices;
  final List<DemoMaintenanceRecord> maintenanceRecords;
  final List<DemoMaintenanceItem> maintenanceItems;
  final List<DemoNotification> notifications;
  final String initialSelectedVehicleId;
}

/// Builds the seed relative to [today] so dates stay realistic ("this
/// year", "due soon") whenever the demo is presented. The same [today]
/// always produces exactly the same data, which makes reset deterministic.
DemoSeed buildDemoSeed(DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  // Calendar arithmetic (not Duration) so DST changes cannot shift dates.
  DateTime daysAgo(int days) => DateTime(day.year, day.month, day.day - days);

  // ---------------------------------------------------------------- people
  final carOwner = DemoCarOwner(
    id: DemoIds.carOwner,
    name: const LocalizedText('Youssef Adel', 'يوسف عادل'),
    joinedAt: daysAgo(400),
  );

  // -------------------------------------------------------------- vehicles
  final vehicles = [
    DemoVehicle(
      id: DemoIds.bmw,
      ownerId: DemoIds.carOwner,
      make: 'BMW',
      model: '320i',
      year: 2019,
      engineDisplacement: '2.0L',
      engineCode: 'B48',
      mileageKm: 68450,
      plate: 'DEMO-0001',
      mileageUpdatedAt: daysAgo(3),
    ),
    DemoVehicle(
      id: DemoIds.elantra,
      ownerId: DemoIds.carOwner,
      make: 'Hyundai',
      model: 'Elantra',
      year: 2021,
      engineDisplacement: '1.6L',
      mileageKm: 42100,
      plate: 'DEMO-0002',
      mileageUpdatedAt: daysAgo(45),
    ),
    DemoVehicle(
      id: DemoIds.mercedes,
      ownerId: 'cust-apex-2',
      make: 'Mercedes-Benz',
      model: 'C200',
      year: 2018,
      engineDisplacement: '1.5L',
      mileageKm: 91300,
      plate: 'DEMO-0003',
      mileageUpdatedAt: daysAgo(20),
    ),
    DemoVehicle(
      id: DemoIds.golf,
      ownerId: 'cust-apex-3',
      make: 'Volkswagen',
      model: 'Golf',
      year: 2020,
      engineDisplacement: '1.4L',
      mileageKm: 55800,
      plate: 'DEMO-0004',
      mileageUpdatedAt: daysAgo(60),
    ),
    DemoVehicle(
      id: DemoIds.bmwX1,
      ownerId: 'cust-apex-4',
      make: 'BMW',
      model: 'X1',
      year: 2017,
      engineDisplacement: '2.0L',
      mileageKm: 120400,
      plate: 'DEMO-0005',
      mileageUpdatedAt: daysAgo(15),
    ),
  ];

  // ------------------------------------------------------------ businesses
  const germanCars = LocalizedText('German cars', 'السيارات الألمانية');
  const brakes = LocalizedText('Brakes', 'الفرامل');
  const diagnostics = LocalizedText('Engine diagnostics', 'فحص المحرك');
  const suspension = LocalizedText('Suspension', 'نظام التعليق');
  const generalMaintenance = LocalizedText('General maintenance', 'صيانة عامة');
  const airConditioning = LocalizedText('Air conditioning', 'التكييف');
  const electrical = LocalizedText('Electrical', 'الكهرباء');

  const weekdayHours = LocalizedText(
    'Sat–Thu, 9:00 AM – 9:00 PM',
    'السبت–الخميس، ٩ ص – ٩ م',
  );
  const storeHours = LocalizedText(
    'Daily, 10:00 AM – 10:00 PM',
    'يوميًا، ١٠ ص – ١٠ م',
  );

  final businesses = [
    const DemoBusiness(
      id: DemoIds.apex,
      type: BusinessType.serviceCenter,
      name: 'Apex German Auto',
      area: LocalizedText('New Cairo', 'القاهرة الجديدة'),
      rating: 4.7,
      openingHours: weekdayHours,
      phonePlaceholder: '01X-XXXX-1001',
      invoicePrefix: 'APX',
      supportedMakes: ['BMW', 'Mercedes-Benz', 'Audi', 'Volkswagen'],
      specialties: [germanCars, brakes, diagnostics],
      location: GeoPoint(30.0262, 31.4705), // fictional, New Cairo
    ),
    const DemoBusiness(
      id: DemoIds.nile,
      type: BusinessType.serviceCenter,
      name: 'Nile Motor Works',
      area: LocalizedText('Nasr City', 'مدينة نصر'),
      rating: 4.5,
      openingHours: weekdayHours,
      phonePlaceholder: '01X-XXXX-1002',
      invoicePrefix: 'NMW',
      supportedMakes: ['Hyundai', 'Kia', 'Toyota', 'Nissan'],
      specialties: [suspension, generalMaintenance],
      location: GeoPoint(30.0561, 31.3402), // fictional, Nasr City
    ),
    const DemoBusiness(
      id: DemoIds.prime,
      type: BusinessType.serviceCenter,
      name: 'Prime Garage',
      area: LocalizedText('Sheikh Zayed', 'الشيخ زايد'),
      rating: 4.3,
      openingHours: weekdayHours,
      phonePlaceholder: '01X-XXXX-1003',
      invoicePrefix: 'PRG',
      supportedMakes: ['Toyota', 'Hyundai', 'BMW', 'Chevrolet'],
      specialties: [airConditioning, electrical, generalMaintenance],
      location: GeoPoint(30.0408, 30.9822), // fictional, Sheikh Zayed
    ),
    const DemoBusiness(
      id: DemoIds.autoHub,
      type: BusinessType.partsStore,
      name: 'AutoHub Parts',
      area: LocalizedText('Nasr City', 'مدينة نصر'),
      rating: 4.6,
      openingHours: storeHours,
      phonePlaceholder: '01X-XXXX-2001',
      invoicePrefix: 'AHP',
    ),
    const DemoBusiness(
      id: DemoIds.gearBox,
      type: BusinessType.partsStore,
      name: 'GearBox Spare Parts',
      area: LocalizedText('Faisal', 'فيصل'),
      rating: 4.4,
      openingHours: storeHours,
      phonePlaceholder: '01X-XXXX-2002',
      invoicePrefix: 'GBX',
    ),
    const DemoBusiness(
      id: DemoIds.motorLine,
      type: BusinessType.partsStore,
      name: 'MotorLine Store',
      area: LocalizedText('6th of October', 'السادس من أكتوبر'),
      rating: 4.2,
      openingHours: storeHours,
      phonePlaceholder: '01X-XXXX-2003',
      invoicePrefix: 'MLS',
    ),
  ];

  // ------------------------------------------------------------- customers
  const customers = [
    DemoCustomer(
      id: 'cust-apex-1',
      businessId: DemoIds.apex,
      name: LocalizedText('Youssef Adel', 'يوسف عادل'),
      phonePlaceholder: '01X-XXXX-0101',
      vehicleIds: [DemoIds.bmw],
      linkedCarOwnerId: DemoIds.carOwner,
    ),
    DemoCustomer(
      id: 'cust-apex-2',
      businessId: DemoIds.apex,
      name: LocalizedText('Mariam Hassan', 'مريم حسن'),
      phonePlaceholder: '01X-XXXX-0102',
      vehicleIds: [DemoIds.mercedes],
    ),
    DemoCustomer(
      id: 'cust-apex-3',
      businessId: DemoIds.apex,
      name: LocalizedText('Ahmed Samir', 'أحمد سمير'),
      phonePlaceholder: '01X-XXXX-0103',
      vehicleIds: [DemoIds.golf],
    ),
    DemoCustomer(
      id: 'cust-apex-4',
      businessId: DemoIds.apex,
      name: LocalizedText('Nour El-Din Fathy', 'نور الدين فتحي'),
      phonePlaceholder: '01X-XXXX-0104',
      vehicleIds: [DemoIds.bmwX1],
    ),
  ];

  // -------------------------------------------------------------- products
  // Brands are illustrative, not real manufacturers.
  const brakePadsName = LocalizedText('Front brake pads', 'تيل فرامل أمامي');
  const oilName = LocalizedText(
    'Engine oil 5W-40 (4L)',
    'زيت محرك 5W-40 (٤ لتر)',
  );
  const filterName = LocalizedText('Oil filter', 'فلتر زيت');
  const linkName = LocalizedText('Front suspension link', 'ذراع تعليق أمامي');
  const brakesCategory = LocalizedText('Brakes', 'الفرامل');
  const oilsCategory = LocalizedText('Oils & fluids', 'الزيوت والسوائل');
  const filtersCategory = LocalizedText('Filters', 'الفلاتر');
  const suspensionCategory = LocalizedText('Suspension', 'نظام التعليق');
  // Fitment format: "Make Model (fromYear–toYear)" so it can be matched
  // against a garage vehicle (see VehicleFitment).
  const bmw3Series = 'BMW 320i (2016–2022)';
  const elantra = 'Hyundai Elantra (2019–2023)';

  DemoProduct brakePads(String id, String biz, int cost, int price, int qty) =>
      DemoProduct(
        id: id,
        businessId: biz,
        catalogKey: DemoCatalogKeys.frontBrakePads,
        name: brakePadsName,
        brand: 'Stoppa (illustrative)',
        category: brakesCategory,
        condition: ProductCondition.newPart,
        purchaseCost: Money.egp(cost),
        sellingPrice: Money.egp(price),
        quantity: qty,
        lowStockThreshold: 3,
        compatibleVehicles: const [bmw3Series],
      );

  DemoProduct engineOil(String id, String biz, int cost, int price, int qty) =>
      DemoProduct(
        id: id,
        businessId: biz,
        catalogKey: DemoCatalogKeys.engineOil5w40,
        name: oilName,
        brand: 'Lubrix (illustrative)',
        category: oilsCategory,
        condition: ProductCondition.newPart,
        purchaseCost: Money.egp(cost),
        sellingPrice: Money.egp(price),
        quantity: qty,
        lowStockThreshold: 5,
      );

  DemoProduct oilFilter(String id, String biz, int cost, int price, int qty) =>
      DemoProduct(
        id: id,
        businessId: biz,
        catalogKey: DemoCatalogKeys.oilFilter,
        name: filterName,
        brand: 'Filtera (illustrative)',
        category: filtersCategory,
        condition: ProductCondition.newPart,
        purchaseCost: Money.egp(cost),
        sellingPrice: Money.egp(price),
        quantity: qty,
        lowStockThreshold: 5,
        compatibleVehicles: const [bmw3Series, elantra],
      );

  DemoProduct suspensionLink(
    String id,
    String biz,
    int cost,
    int price,
    int qty,
  ) => DemoProduct(
    id: id,
    businessId: biz,
    catalogKey: DemoCatalogKeys.frontSuspensionLink,
    name: linkName,
    brand: 'Axion (illustrative)',
    category: suspensionCategory,
    condition: ProductCondition.imported,
    purchaseCost: Money.egp(cost),
    sellingPrice: Money.egp(price),
    quantity: qty,
    lowStockThreshold: 3,
    compatibleVehicles: const [bmw3Series],
  );

  final products = [
    // Apex German Auto (service-center inventory).
    brakePads('prd-apex-pads', DemoIds.apex, 1450, 2100, 8),
    engineOil('prd-apex-oil', DemoIds.apex, 1150, 1600, 14),
    oilFilter('prd-apex-filter', DemoIds.apex, 220, 380, 11),
    suspensionLink('prd-apex-link', DemoIds.apex, 2100, 2900, 2),
    // AutoHub Parts.
    brakePads('prd-autohub-pads', DemoIds.autoHub, 1400, 1850, 12),
    engineOil('prd-autohub-oil', DemoIds.autoHub, 1100, 1450, 20),
    oilFilter('prd-autohub-filter', DemoIds.autoHub, 210, 320, 4),
    suspensionLink('prd-autohub-link', DemoIds.autoHub, 2000, 2600, 6),
    // GearBox Spare Parts.
    brakePads('prd-gearbox-pads', DemoIds.gearBox, 1480, 1950, 7),
    engineOil('prd-gearbox-oil', DemoIds.gearBox, 1150, 1520, 15),
    oilFilter('prd-gearbox-filter', DemoIds.gearBox, 200, 300, 18),
    // MotorLine Store.
    brakePads('prd-motorline-pads', DemoIds.motorLine, 1350, 1780, 9),
    engineOil('prd-motorline-oil', DemoIds.motorLine, 1080, 1400, 10),
    suspensionLink('prd-motorline-link', DemoIds.motorLine, 1900, 2450, 5),
    // Extra illustrative listings so customer search and filters have variety.
    DemoProduct(
      id: 'prd-gearbox-air-filter',
      businessId: DemoIds.gearBox,
      catalogKey: DemoCatalogKeys.airFilter,
      name: const LocalizedText('Engine air filter', 'فلتر هواء المحرك'),
      brand: 'Filtera (illustrative)',
      category: filtersCategory,
      condition: ProductCondition.newPart,
      purchaseCost: Money.egp(260),
      sellingPrice: Money.egp(420),
      quantity: 9,
      lowStockThreshold: 3,
      compatibleVehicles: const [elantra],
    ),
    DemoProduct(
      id: 'prd-motorline-plugs',
      businessId: DemoIds.motorLine,
      catalogKey: DemoCatalogKeys.sparkPlugs,
      name: const LocalizedText(
        'Spark plugs (set of 4)',
        'شمعات إشعال (طقم ٤)',
      ),
      brand: 'Ignis (illustrative)',
      category: const LocalizedText('Ignition', 'الإشعال'),
      condition: ProductCondition.imported,
      purchaseCost: Money.egp(640),
      sellingPrice: Money.egp(890),
      quantity: 6,
      lowStockThreshold: 2,
      compatibleVehicles: const [elantra],
    ),
    DemoProduct(
      id: 'prd-gearbox-alternator',
      businessId: DemoIds.gearBox,
      catalogKey: DemoCatalogKeys.alternator,
      name: const LocalizedText('Alternator', 'الدينامو'),
      brand: 'Voltex (illustrative)',
      category: const LocalizedText('Electrical', 'الكهرباء'),
      condition: ProductCondition.used,
      purchaseCost: Money.egp(3200),
      sellingPrice: Money.egp(4500),
      quantity: 1,
      lowStockThreshold: 1,
      compatibleVehicles: const [bmw3Series],
    ),
    DemoProduct(
      id: 'prd-motorline-wipers',
      businessId: DemoIds.motorLine,
      catalogKey: DemoCatalogKeys.wiperBlades,
      name: const LocalizedText('Wiper blades (pair)', 'مساحات زجاج (زوج)'),
      brand: 'ClearView (illustrative)',
      category: const LocalizedText('Accessories', 'الإكسسوارات'),
      condition: ProductCondition.newPart,
      purchaseCost: Money.egp(180),
      sellingPrice: Money.egp(290),
      quantity: 0,
      lowStockThreshold: 4,
    ),
  ];

  // -------------------------------------------------------------- services
  const periodic = LocalizedText('Periodic maintenance', 'صيانة دورية');
  const brakeInspection = LocalizedText('Brake inspection', 'فحص الفرامل');
  const padReplacement = LocalizedText(
    'Brake pad replacement',
    'تغيير تيل الفرامل',
  );
  const oilChange = LocalizedText(
    'Engine oil and filter change',
    'تغيير زيت المحرك والفلتر',
  );
  const suspensionInspection = LocalizedText(
    'Suspension inspection',
    'فحص نظام التعليق',
  );

  final services = [
    DemoService(
      id: 'svc-apex-periodic',
      businessId: DemoIds.apex,
      name: periodic,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(2500),
    ),
    DemoService(
      id: 'svc-apex-brake-inspection',
      businessId: DemoIds.apex,
      name: brakeInspection,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(350),
    ),
    DemoService(
      id: 'svc-apex-pad-replacement',
      businessId: DemoIds.apex,
      name: padReplacement,
      pricingType: PricingType.variable,
      indicativePrice: Money.egp(600),
    ),
    DemoService(
      id: 'svc-apex-oil-change',
      businessId: DemoIds.apex,
      name: oilChange,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(450),
    ),
    DemoService(
      id: 'svc-apex-suspension',
      businessId: DemoIds.apex,
      name: suspensionInspection,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(400),
    ),
    DemoService(
      id: 'svc-nile-periodic',
      businessId: DemoIds.nile,
      name: periodic,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(2200),
    ),
    DemoService(
      id: 'svc-nile-brake-inspection',
      businessId: DemoIds.nile,
      name: brakeInspection,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(300),
    ),
    DemoService(
      id: 'svc-nile-oil-change',
      businessId: DemoIds.nile,
      name: oilChange,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(400),
    ),
    DemoService(
      id: 'svc-nile-suspension',
      businessId: DemoIds.nile,
      name: suspensionInspection,
      pricingType: PricingType.variable,
      indicativePrice: Money.egp(350),
    ),
    DemoService(
      id: 'svc-prime-periodic',
      businessId: DemoIds.prime,
      name: periodic,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(2400),
    ),
    DemoService(
      id: 'svc-prime-pad-replacement',
      businessId: DemoIds.prime,
      name: padReplacement,
      pricingType: PricingType.variable,
      indicativePrice: Money.egp(550),
    ),
    DemoService(
      id: 'svc-prime-oil-change',
      businessId: DemoIds.prime,
      name: oilChange,
      pricingType: PricingType.fixed,
      indicativePrice: Money.egp(420),
    ),
  ];

  // -------------------------------------------------------------- invoices
  DemoInvoiceLine serviceLine(String id, LocalizedText name, int price) =>
      DemoInvoiceLine(
        type: InvoiceLineType.service,
        itemId: id,
        description: name,
        quantity: 1,
        unitPrice: Money.egp(price),
      );

  DemoInvoiceLine productLine(
    String id,
    LocalizedText name,
    int qty,
    int price,
    int cost,
  ) => DemoInvoiceLine(
    type: InvoiceLineType.product,
    itemId: id,
    description: name,
    quantity: qty,
    unitPrice: Money.egp(price),
    unitCost: Money.egp(cost),
  );

  const walkIn = LocalizedText('Walk-in customer', 'عميل مباشر');

  final invoices = [
    // Apex German Auto.
    DemoInvoice(
      id: 'inv-apex-1',
      number: 'DEMO-APX-0001',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-1',
      customerName: customers[0].name,
      vehicleId: DemoIds.bmw,
      mileageKm: 62000,
      issuedAt: daysAgo(120),
      lines: [
        serviceLine('svc-apex-periodic', periodic, 2500),
        productLine('prd-apex-oil', oilName, 1, 1600, 1150),
        productLine('prd-apex-filter', filterName, 1, 380, 220),
      ],
    ),
    DemoInvoice(
      id: 'inv-apex-2',
      number: 'DEMO-APX-0002',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-2',
      customerName: customers[1].name,
      vehicleId: DemoIds.mercedes,
      mileageKm: 89900,
      issuedAt: daysAgo(95),
      lines: [
        serviceLine('svc-apex-pad-replacement', padReplacement, 700),
        productLine('prd-apex-pads', brakePadsName, 1, 2100, 1450),
      ],
    ),
    DemoInvoice(
      id: 'inv-apex-3',
      number: 'DEMO-APX-0003',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-3',
      customerName: customers[2].name,
      vehicleId: DemoIds.golf,
      mileageKm: 54200,
      issuedAt: daysAgo(64),
      lines: [
        serviceLine('svc-apex-oil-change', oilChange, 450),
        productLine('prd-apex-oil', oilName, 1, 1600, 1150),
        productLine('prd-apex-filter', filterName, 1, 380, 220),
      ],
    ),
    DemoInvoice(
      id: 'inv-apex-4',
      number: 'DEMO-APX-0004',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-4',
      customerName: customers[3].name,
      vehicleId: DemoIds.bmwX1,
      mileageKm: 119800,
      issuedAt: daysAgo(33),
      lines: [
        serviceLine('svc-apex-suspension', suspensionInspection, 400),
        productLine('prd-apex-link', linkName, 2, 2900, 2100),
      ],
    ),
    DemoInvoice(
      id: 'inv-apex-5',
      number: 'DEMO-APX-0005',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-2',
      customerName: customers[1].name,
      vehicleId: DemoIds.mercedes,
      mileageKm: 91300,
      issuedAt: daysAgo(12),
      lines: [serviceLine('svc-apex-brake-inspection', brakeInspection, 350)],
    ),
    DemoInvoice(
      id: 'inv-apex-6',
      number: 'DEMO-APX-0006',
      businessId: DemoIds.apex,
      customerId: 'cust-apex-3',
      customerName: customers[2].name,
      vehicleId: DemoIds.golf,
      mileageKm: 55800,
      issuedAt: daysAgo(4),
      lines: [
        serviceLine('svc-apex-periodic', periodic, 2500),
        productLine('prd-apex-filter', filterName, 1, 380, 220),
      ],
    ),
    // AutoHub Parts (product-only sales).
    DemoInvoice(
      id: 'inv-autohub-1',
      number: 'DEMO-AHP-0001',
      businessId: DemoIds.autoHub,
      customerName: walkIn,
      issuedAt: daysAgo(110),
      lines: [productLine('prd-autohub-oil', oilName, 2, 1450, 1100)],
    ),
    DemoInvoice(
      id: 'inv-autohub-2',
      number: 'DEMO-AHP-0002',
      businessId: DemoIds.autoHub,
      customerName: walkIn,
      issuedAt: daysAgo(72),
      lines: [
        productLine('prd-autohub-pads', brakePadsName, 1, 1850, 1400),
        productLine('prd-autohub-filter', filterName, 2, 320, 210),
      ],
    ),
    DemoInvoice(
      id: 'inv-autohub-3',
      number: 'DEMO-AHP-0003',
      businessId: DemoIds.autoHub,
      customerName: walkIn,
      issuedAt: daysAgo(40),
      lines: [productLine('prd-autohub-link', linkName, 1, 2600, 2000)],
    ),
    DemoInvoice(
      id: 'inv-autohub-4',
      number: 'DEMO-AHP-0004',
      businessId: DemoIds.autoHub,
      customerName: walkIn,
      issuedAt: daysAgo(9),
      lines: [
        productLine('prd-autohub-oil', oilName, 1, 1450, 1100),
        productLine('prd-autohub-filter', filterName, 1, 320, 210),
      ],
    ),
  ];

  // ---------------------------------------------------- maintenance history
  final maintenanceRecords = [
    DemoMaintenanceRecord(
      id: 'rec-bmw-1',
      vehicleId: DemoIds.bmw,
      performedAt: daysAgo(540),
      mileageKm: 52000,
      title: const LocalizedText(
        'Front brake pads replaced',
        'تغيير تيل الفرامل الأمامي',
      ),
      source: MaintenanceRecordSource.customerManual,
      partsReplaced: 'Front brake pads',
      amount: Money.egp(3800),
    ),
    DemoMaintenanceRecord(
      id: 'rec-bmw-2',
      vehicleId: DemoIds.bmw,
      performedAt: daysAgo(120),
      mileageKm: 62000,
      title: periodic,
      source: MaintenanceRecordSource.businessInvoice,
      providerName: 'Apex German Auto',
      amount: Money.egp(4480),
      invoiceId: 'inv-apex-1',
    ),
    DemoMaintenanceRecord(
      id: 'rec-bmw-3',
      vehicleId: DemoIds.bmw,
      performedAt: daysAgo(30),
      mileageKm: 66900,
      title: const LocalizedText('Tyre rotation', 'تبديل الإطارات'),
      source: MaintenanceRecordSource.customerManual,
      amount: Money.egp(250),
    ),
    DemoMaintenanceRecord(
      id: 'rec-elantra-1',
      vehicleId: DemoIds.elantra,
      performedAt: daysAgo(200),
      mileageKm: 38000,
      title: oilChange,
      source: MaintenanceRecordSource.customerManual,
      providerName: 'Nile Motor Works',
      amount: Money.egp(1950),
    ),
  ];

  // ------------------------------------------------- maintenance tracker
  final maintenanceItems = [
    DemoMaintenanceItem(
      id: 'trk-bmw-oil',
      vehicleId: DemoIds.bmw,
      name: const LocalizedText('Engine oil', 'زيت المحرك'),
      lastServiceDate: daysAgo(120),
      lastServiceKm: 62000,
      intervalKm: 10000,
      intervalDays: 365,
    ),
    DemoMaintenanceItem(
      id: 'trk-bmw-pads',
      vehicleId: DemoIds.bmw,
      name: brakePadsName,
      lastServiceDate: daysAgo(540),
      lastServiceKm: 52000,
      intervalKm: 25000,
    ),
    DemoMaintenanceItem(
      id: 'trk-bmw-air-filter',
      vehicleId: DemoIds.bmw,
      name: const LocalizedText('Air filter', 'فلتر الهواء'),
      lastServiceDate: daysAgo(760),
      lastServiceKm: 47000,
      intervalKm: 20000,
      intervalDays: 730,
    ),
    DemoMaintenanceItem(
      id: 'trk-elantra-oil',
      vehicleId: DemoIds.elantra,
      name: const LocalizedText('Engine oil', 'زيت المحرك'),
      lastServiceDate: daysAgo(200),
      lastServiceKm: 38000,
      intervalKm: 5000,
      intervalDays: 365,
    ),
    DemoMaintenanceItem(
      id: 'trk-elantra-plugs',
      vehicleId: DemoIds.elantra,
      name: const LocalizedText('Spark plugs', 'شمعات الإشعال'),
      lastServiceDate: daysAgo(700),
      lastServiceKm: 20000,
      intervalKm: 30000,
    ),
  ];

  // --------------------------------------------------------- notifications
  final notifications = [
    DemoNotification(
      id: 'ntf-1',
      title: const LocalizedText('Air filter due', 'موعد تغيير فلتر الهواء'),
      body: const LocalizedText(
        'Your BMW 320i air filter is estimated to be due.',
        'يُقدَّر أن فلتر الهواء في BMW 320i مستحق التغيير.',
      ),
      createdAt: daysAgo(1),
    ),
    DemoNotification(
      id: 'ntf-2',
      title: const LocalizedText(
        'Oil change due soon',
        'اقتراب موعد تغيير الزيت',
      ),
      body: const LocalizedText(
        'Your Hyundai Elantra engine oil is estimated to be due soon.',
        'يُقدَّر أن زيت محرك Hyundai Elantra سيستحق التغيير قريبًا.',
      ),
      createdAt: daysAgo(5),
    ),
    DemoNotification(
      id: 'ntf-3',
      title: const LocalizedText('Update your mileage', 'حدّث عداد المسافة'),
      body: const LocalizedText(
        'Your Hyundai Elantra mileage was last updated over a month ago.',
        'آخر تحديث لعداد Hyundai Elantra كان منذ أكثر من شهر.',
      ),
      createdAt: daysAgo(14),
      isRead: true,
    ),
  ];

  return DemoSeed(
    carOwner: carOwner,
    vehicles: vehicles,
    businesses: businesses,
    customers: customers,
    products: products,
    services: services,
    invoices: invoices,
    maintenanceRecords: maintenanceRecords,
    maintenanceItems: maintenanceItems,
    notifications: notifications,
    initialSelectedVehicleId: DemoIds.bmw,
  );
}
