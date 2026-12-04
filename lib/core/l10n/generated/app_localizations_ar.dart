// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'AutoTeil';

  @override
  String get demoModeLabel => 'وضع العرض التجريبي';

  @override
  String get demoModeExplanation =>
      'جميع البيانات وهمية وتبقى على هذا الجهاز خلال هذه الجلسة فقط. لا يتم إرسال أي شيء إلى خادم أو إلى أشخاص حقيقيين.';

  @override
  String get roleSelectorTitle => 'اختر تجربة العرض';

  @override
  String get roleSelectorSubtitle =>
      'اختصار للعرض التجريبي — هذا ليس تسجيل دخول حقيقيًا.';

  @override
  String get heroEyebrow => 'AutoTeil · القاهرة والجيزة';

  @override
  String get heroTitle => 'عناية دقيقة بالسيارة التي تحبها.';

  @override
  String get heroSubtitle =>
      'جراجك وسجل الصيانة ومراكز الخدمة الموثوقة — في مكان واحد.';

  @override
  String get heroCta => 'ابدأ الآن';

  @override
  String get heroImageLabel => 'سيارة رياضية حمراء على طريق صحراوي';

  @override
  String get roleCarOwnerTitle => 'مالك السيارة';

  @override
  String get roleCarOwnerDescription =>
      'الجراج وسجل الصيانة ومراكز الخدمة وقطع الغيار.';

  @override
  String get roleServiceCenterTitle => 'مركز الخدمة';

  @override
  String get roleServiceCenterDescription =>
      'العملاء والخدمات والمخزون والفواتير والتقارير.';

  @override
  String get rolePartsStoreTitle => 'متجر قطع الغيار';

  @override
  String get rolePartsStoreDescription =>
      'المنتجات والمخزون وفواتير البيع وواجهة المتجر.';

  @override
  String roleEnterSemantics(String role) {
    return 'الدخول إلى عرض $role';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navCenters => 'المراكز';

  @override
  String get navParts => 'القطع';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navCustomers => 'العملاء';

  @override
  String get navInvoices => 'الفواتير';

  @override
  String get navInventory => 'المخزون';

  @override
  String get navProducts => 'المنتجات';

  @override
  String get navStorefront => 'واجهة المتجر';

  @override
  String get navMore => 'المزيد';

  @override
  String get navServices => 'الخدمات';

  @override
  String get navReports => 'التقارير';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get changeLanguageTooltip => 'تغيير اللغة';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get settingsDemoSection => 'العرض التجريبي';

  @override
  String get switchRole => 'تبديل دور العرض';

  @override
  String get switchRoleSubtitle => 'العودة إلى شاشة اختيار الدور';

  @override
  String get resetDemoData => 'إعادة ضبط بيانات العرض';

  @override
  String get resetDemoDataSubtitle =>
      'استعادة جميع البيانات التجريبية إلى حالتها الأصلية';

  @override
  String get resetDemoConfirmTitle => 'إعادة ضبط بيانات العرض؟';

  @override
  String get resetDemoConfirmBody =>
      'سيتم تجاهل جميع التغييرات التي تمت خلال جلسة العرض هذه. سيتم الاحتفاظ بإعدادات اللغة والسمة.';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionReset => 'إعادة الضبط';

  @override
  String get resetDemoDone => 'تمت إعادة ضبط بيانات العرض.';

  @override
  String greeting(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get selectedVehicle => 'السيارة المختارة';

  @override
  String vehicleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سيارة مسجلة',
      many: '$count سيارة مسجلة',
      few: '$count سيارات مسجلة',
      two: 'سيارتان مسجلتان',
      one: 'سيارة واحدة مسجلة',
      zero: 'لا توجد سيارات مسجلة',
    );
    return '$_temp0';
  }

  @override
  String get labelMileage => 'عداد المسافة';

  @override
  String get labelEngine => 'المحرك';

  @override
  String get labelYear => 'سنة الصنع';

  @override
  String get labelPlate => 'اللوحة';

  @override
  String mileageValue(String value) {
    return '$value كم';
  }

  @override
  String moneyValue(String amount) {
    return '$amount ج.م';
  }

  @override
  String get labelBranch => 'الفرع';

  @override
  String get demoBranchName => 'الفرع الرئيسي (تجريبي)';

  @override
  String get metricProducts => 'المنتجات';

  @override
  String get metricCustomers => 'العملاء';

  @override
  String get metricLowStock => 'مخزون منخفض';

  @override
  String get demoUserNote => 'حساب تجريبي وهمي';

  @override
  String get statusOk => 'سليم';

  @override
  String get statusUpcoming => 'قريبًا';

  @override
  String get statusDue => 'مستحق قريبًا';

  @override
  String get statusOverdue => 'متأخر';

  @override
  String get statusUnknown => 'غير معروف';

  @override
  String get indicativeDemoPrice => 'سعر استرشادي للعرض';

  @override
  String get leaveRoleTitle => 'مغادرة دور العرض هذا؟';

  @override
  String get leaveRoleBody =>
      'ستعود إلى شاشة اختيار الدور. سيتم الاحتفاظ ببيانات العرض.';

  @override
  String get actionLeave => 'مغادرة';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionDone => 'تم';

  @override
  String get actionDiscard => 'تجاهل';

  @override
  String get actionRemove => 'إزالة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get validationRequired => 'مطلوب';

  @override
  String get validationPositiveAmount => 'أدخل مبلغًا أكبر من صفر';

  @override
  String get validationAmount => 'أدخل مبلغًا صحيحًا (مثل 1250 أو 1250.50)';

  @override
  String get validationWholeNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get validationPositiveWholeNumber => 'أدخل رقمًا صحيحًا أكبر من صفر';

  @override
  String validationYear(int min, int max) {
    return 'أدخل سنة بين $min و$max';
  }

  @override
  String get noResultsTitle => 'لا توجد نتائج مطابقة';

  @override
  String get noResultsBody => 'جرّب بحثًا أو عامل تصفية مختلفًا.';

  @override
  String get periodLast30Days => '٣٠ يومًا';

  @override
  String get periodLast90Days => '٩٠ يومًا';

  @override
  String get periodThisYear => 'هذا العام';

  @override
  String get metricGrossSales => 'إجمالي المبيعات';

  @override
  String get metricInvoices => 'الفواتير';

  @override
  String get grossSalesNote =>
      'إجمالي المبيعات هو مجموع الفواتير قبل أي تكاليف — وليس ربحًا.';

  @override
  String get lowStockAlerts => 'تنبيهات المخزون المنخفض';

  @override
  String get noLowStock => 'جميع المنتجات أعلى من حد المخزون المنخفض.';

  @override
  String get recentInvoices => 'أحدث الفواتير';

  @override
  String get noInvoicesTitle => 'لا توجد فواتير بعد';

  @override
  String get noInvoicesBody => 'أنشئ فاتورة تجريبية لتظهر هنا.';

  @override
  String get newDemoInvoice => 'فاتورة تجريبية جديدة';

  @override
  String chartSemantics(String summary) {
    return 'رسم بياني بالأعمدة: $summary';
  }

  @override
  String get customersSearchHint => 'ابحث بالاسم أو الهاتف أو السيارة';

  @override
  String get vehicleIntake => 'استقبال سيارة';

  @override
  String get customerVehicles => 'السيارات';

  @override
  String get customerInvoices => 'الفواتير في هذا المركز';

  @override
  String get noCustomerInvoices => 'لا توجد فواتير لهذا العميل بعد.';

  @override
  String get customerNoVehicles => 'لا توجد سيارات مسجلة.';

  @override
  String get labelPhone => 'الهاتف';

  @override
  String get phonePlaceholderNote => 'رقم تجريبي — ليس رقمًا حقيقيًا.';

  @override
  String get noCustomersTitle => 'لا يوجد عملاء بعد';

  @override
  String get noCustomersBody => 'سجّل استقبال سيارة لإضافة عميل.';

  @override
  String get protectedHistoryTitle => 'سجل الخدمة في AutoTeil';

  @override
  String get protectedHistoryLocked =>
      'هذا السجل ملك للعميل وهو خاص. يجب أن يوافق العميل على الوصول أولًا.';

  @override
  String get requestAccess => 'طلب الوصول';

  @override
  String get consentApproved => 'تمت الموافقة على الوصول (محاكاة)';

  @override
  String get accessRequestSent =>
      'تم إرسال طلب الوصول. يمكن للعميل الموافقة عليه أو رفضه من إشعارات AutoTeil.';

  @override
  String get accessRequestAwaiting =>
      'بانتظار موافقة العميل على هذا الطلب أو رفضه في AutoTeil.';

  @override
  String get consentPending => 'تم طلب الوصول — بانتظار العميل (محاكاة)';

  @override
  String get consentRejected => 'رفض العميل الوصول (محاكاة)';

  @override
  String get noAutoTeilAccount =>
      'هذا العميل ليس لديه حساب AutoTeil مرتبط. تظهر فواتير هذا المركز فقط.';

  @override
  String get noHistoryRecords => 'لا توجد سجلات خدمة بعد.';

  @override
  String get recordedByOwner => 'أضافه المالك';

  @override
  String get recordedByCenter => 'سجّله مركز الخدمة';

  @override
  String get providerUnknown => 'مقدم الخدمة غير معروف';

  @override
  String get createInvoiceForCustomer => 'إنشاء فاتورة لهذا العميل';

  @override
  String get intakeCustomerSection => 'العميل';

  @override
  String get intakeExistingCustomer => 'عميل حالي';

  @override
  String get intakeNewCustomer => 'عميل جديد';

  @override
  String get fieldCustomerName => 'اسم العميل';

  @override
  String get fieldSelectCustomer => 'اختر العميل';

  @override
  String get intakeVehicleSection => 'السيارة';

  @override
  String get fieldMake => 'الماركة';

  @override
  String get fieldModel => 'الطراز';

  @override
  String get fieldYear => 'سنة الصنع';

  @override
  String get fieldEngine => 'المحرك (مثل 1.6L)';

  @override
  String get fieldMileage => 'قراءة العداد الحالية (كم)';

  @override
  String get intakeSave => 'حفظ الاستقبال';

  @override
  String get intakeSaved => 'تم حفظ استقبال السيارة.';

  @override
  String get addService => 'إضافة خدمة';

  @override
  String get editService => 'تعديل الخدمة';

  @override
  String get fieldServiceName => 'اسم الخدمة';

  @override
  String get fieldPricingType => 'نوع التسعير';

  @override
  String get pricingFixed => 'سعر ثابت';

  @override
  String get pricingVariable => 'سعر متغير';

  @override
  String get fieldPrice => 'السعر (ج.م)';

  @override
  String get fieldStartingPrice => 'السعر المبدئي (ج.م)';

  @override
  String priceFrom(String price) {
    return 'ابتداءً من $price';
  }

  @override
  String get serviceSaved => 'تم حفظ الخدمة.';

  @override
  String get noServicesTitle => 'لا توجد خدمات بعد';

  @override
  String get noServicesBody => 'أضف الخدمات التي يقدمها هذا المركز.';

  @override
  String get noBookingNote =>
      'الخدمات معروضة للتسعير والفوترة فقط. لا يوفر AutoTeil حجز المواعيد.';

  @override
  String get inventorySearchHint => 'ابحث عن منتجات أو ماركات';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterLowStock => 'مخزون منخفض';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get editProduct => 'تعديل المنتج';

  @override
  String get fieldProductName => 'اسم المنتج';

  @override
  String get fieldBrand => 'الشركة المصنعة / الماركة';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldCondition => 'الحالة';

  @override
  String get fieldPurchaseCost => 'تكلفة الشراء (ج.م)';

  @override
  String get fieldSellingPrice => 'سعر البيع (ج.م)';

  @override
  String get fieldInitialQuantity => 'الكمية المبدئية';

  @override
  String get fieldLowStockThreshold => 'حد المخزون المنخفض';

  @override
  String get fieldCompatibility => 'السيارات المتوافقة (اختياري)';

  @override
  String get compatibilityHelper =>
      'افصل بينها بفواصل، مثل BMW 320i (2016–2022). اتركه فارغًا للمنتجات المناسبة لكل السيارات.';

  @override
  String get conditionNew => 'جديد';

  @override
  String get conditionImported => 'مستورد';

  @override
  String get conditionUsed => 'مستعمل';

  @override
  String get labelBrand => 'الماركة';

  @override
  String get labelCategory => 'الفئة';

  @override
  String get labelCondition => 'الحالة';

  @override
  String get labelPurchaseCost => 'تكلفة الشراء';

  @override
  String get labelSellingPrice => 'سعر البيع';

  @override
  String get labelLowStockThreshold => 'حد المخزون المنخفض';

  @override
  String get labelCompatibility => 'التوافق';

  @override
  String get universalFit => 'يناسب جميع السيارات';

  @override
  String get stockBadgeLow => 'مخزون منخفض';

  @override
  String get stockBadgeOut => 'نفد المخزون';

  @override
  String get stockBadgeOk => 'متوفر';

  @override
  String quantityInStock(String count) {
    return '$count في المخزون';
  }

  @override
  String get productSaved => 'تم حفظ المنتج.';

  @override
  String get noProductsTitle => 'لا توجد منتجات بعد';

  @override
  String get noProductsBody => 'أضف منتجًا لبدء تتبع المخزون.';

  @override
  String get adjustStock => 'تعديل المخزون';

  @override
  String get adjustAdd => 'إضافة';

  @override
  String get adjustRemove => 'خصم';

  @override
  String get fieldAdjustQuantity => 'الكمية';

  @override
  String get fieldReason => 'السبب (مطلوب)';

  @override
  String get reasonCountCorrection => 'تصحيح جرد المخزون';

  @override
  String get reasonDamaged => 'قطعة تالفة';

  @override
  String get reasonSoldOutside => 'بيع خارج AutoTeil';

  @override
  String get reasonReceived => 'استلام من المورد';

  @override
  String stockWouldBeNegative(String count) {
    return 'لا يمكن أن يقل المخزون عن صفر (المتوفر: $count).';
  }

  @override
  String get stockAdjusted => 'تم تحديث المخزون.';

  @override
  String get stockAdjustments => 'تعديلات المخزون اليدوية';

  @override
  String get noStockAdjustments => 'لا توجد تعديلات يدوية بعد.';

  @override
  String get invoicesSearchHint => 'ابحث برقم الفاتورة أو اسم العميل';

  @override
  String get labelInvoiceNumber => 'رقم الفاتورة';

  @override
  String get labelDate => 'التاريخ';

  @override
  String get labelCustomer => 'العميل';

  @override
  String get labelVehicle => 'السيارة';

  @override
  String get labelMileageAtService => 'قراءة العداد عند الخدمة';

  @override
  String get demoInvoiceBanner => 'فاتورة تجريبية — ليست فاتورة ضريبية';

  @override
  String get demoInvoiceFootnote =>
      'معاينة محاكاة لأغراض العرض فقط. ليست فاتورة ضريبية متوافقة قانونيًا؛ لم يتم إصدار أو إرسال أي ملف PDF.';

  @override
  String get createInvoiceTitle => 'فاتورة تجريبية جديدة';

  @override
  String get invoiceWalkIn => 'عميل مباشر / عميل آخر';

  @override
  String get invoiceNoVehicle => 'بدون سيارة';

  @override
  String get fieldCurrentMileage => 'قراءة العداد الحالية (كم)';

  @override
  String lastRecordedMileage(String value) {
    return 'آخر قراءة مسجلة: $value';
  }

  @override
  String get invoiceItemsSection => 'البنود';

  @override
  String get addServiceLine => 'إضافة خدمة';

  @override
  String get addPartLine => 'إضافة قطعة';

  @override
  String get noLinesYet => 'لا توجد بنود بعد. أضف خدمات أو قطعًا.';

  @override
  String get lineTypeService => 'خدمة';

  @override
  String get lineTypePart => 'قطعة';

  @override
  String get fieldUnitPrice => 'سعر الوحدة (ج.م)';

  @override
  String get decreaseQuantity => 'تقليل الكمية';

  @override
  String get increaseQuantity => 'زيادة الكمية';

  @override
  String quantityLabel(String count) {
    return 'الكمية $count';
  }

  @override
  String availableCount(String count) {
    return '$count متوفر';
  }

  @override
  String get invoiceSummary => 'الملخص';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بند',
      many: '$count بندًا',
      few: '$count بنود',
      two: 'بندان',
      one: 'بند واحد',
      zero: 'لا توجد بنود',
    );
    return '$_temp0';
  }

  @override
  String get invoiceTotal => 'الإجمالي';

  @override
  String get createDemoInvoice => 'إنشاء فاتورة تجريبية';

  @override
  String get creatingInvoice => 'جارٍ الإنشاء…';

  @override
  String get discardInvoiceTitle => 'تجاهل هذه الفاتورة؟';

  @override
  String get discardInvoiceBody =>
      'لم يتم حفظ أي شيء. يبقى المخزون والمبيعات والسجل دون تغيير.';

  @override
  String get issueMissingCustomer => 'اختر عميلًا أو أدخل اسمًا.';

  @override
  String get issueNoLines => 'أضف خدمة أو قطعة واحدة على الأقل.';

  @override
  String get issueInvalidQuantity => 'يجب أن تكون الكميات ١ على الأقل.';

  @override
  String get issueInvalidPrice => 'يجب أن تكون الأسعار أكبر من صفر.';

  @override
  String get issueMissingMileage =>
      'أدخل قراءة العداد الحالية للسيارة المختارة.';

  @override
  String issueMileageBelow(String value) {
    return 'لا يمكن أن تقل قراءة العداد عن آخر قراءة مسجلة $value.';
  }

  @override
  String issueInsufficientStock(String name) {
    return 'المخزون غير كافٍ من $name.';
  }

  @override
  String get issueUnknownItem => 'أحد البنود لم يعد متاحًا.';

  @override
  String get invoiceCreatedTitle => 'تم إنشاء الفاتورة التجريبية';

  @override
  String get invoiceCreatedBody =>
      'تم تحديث المبيعات وقائمة الفواتير والمخزون محليًا.';

  @override
  String get historyEntryAdded =>
      'تمت إضافة سجل خدمة إلى سجل سيارة العميل في AutoTeil (تجريبي).';

  @override
  String get historyWithheldNoConsent =>
      'تم الحفظ في سجلات هذا المركز فقط. لم تتم الإضافة إلى سجل سيارة العميل في AutoTeil لأن العميل لم يوافق على الوصول.';

  @override
  String get sellingBelowCostWarning =>
      'سعر البيع أقل من سعر الشراء. لا يزال الحفظ مسموحًا.';

  @override
  String lineBelowCostWarning(String cost) {
    return 'أقل من سعر الشراء ($cost). هذا البند يُباع بخسارة؛ لا يزال الحفظ مسموحًا.';
  }

  @override
  String get selectServiceTitle => 'اختر خدمة';

  @override
  String get selectPartTitle => 'اختر قطعة';

  @override
  String get searchServicesHint => 'ابحث في الخدمات';

  @override
  String get searchPartsHint => 'ابحث في القطع';

  @override
  String get noMoreStock => 'لا يوجد مخزون إضافي من هذه القطعة.';

  @override
  String get reportsNote =>
      'جميع الأرقام محسوبة من الفواتير التجريبية وتعديلات المخزون.';

  @override
  String get reportGrossSalesByMonth => 'إجمالي المبيعات حسب الشهر';

  @override
  String get reportTotalSixMonths => 'الإجمالي، آخر ٦ أشهر';

  @override
  String get reportPartsGrossProfit => 'إجمالي الربح من القطع';

  @override
  String get reportPartsRevenue => 'إيراد القطع';

  @override
  String get reportPartsCost => 'تكلفة شراء القطع';

  @override
  String get reportServiceRevenue => 'إيراد الخدمات (غير مشمول)';

  @override
  String get reportGrossProfitExplanation =>
      'إجمالي الربح من القطع = إيراد القطع − تكلفة شراء القطع. لا توجد تكلفة مسجلة لأجور الخدمة لذا تم استبعادها. هذا ليس صافي الربح: لا تشمل الإيجار والرواتب والمصروفات الأخرى.';

  @override
  String get reportProductMovement => 'مبيعات المنتجات وحركة المخزون';

  @override
  String get reportSold => 'المباع';

  @override
  String get reportAdjusted => 'المعدّل';

  @override
  String get reportInStock => 'المتوفر';

  @override
  String get reportTopServices => 'الخدمات الأكثر تكرارًا';

  @override
  String get reportTopProducts => 'القطع الأكثر مبيعًا';

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
      zero: 'ولا مرة',
    );
    return '$_temp0';
  }

  @override
  String unitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وحدة',
      many: '$count وحدة',
      few: '$count وحدات',
      two: 'وحدتان',
      one: 'وحدة واحدة',
      zero: 'لا وحدات',
    );
    return '$_temp0';
  }

  @override
  String get noReportData => 'لا توجد مبيعات بعد.';

  @override
  String get homeSpendingThisYear => 'المصروف هذا العام';

  @override
  String get homeSpendingSinceJoining => 'منذ الانضمام إلى AutoTeil';

  @override
  String get spendingNote =>
      'مجموع المبالغ المسجلة في سجل الخدمة (أرقام تجريبية).';

  @override
  String get homeMaintenanceTitle => 'الصيانة القادمة';

  @override
  String get homeAllGood => 'لا يوجد ما يحتاج إلى اهتمام الآن لهذه السيارة.';

  @override
  String get estimatesNote =>
      'مواعيد الاستحقاق والمسافات تقديرية بناءً على فترات الصيانة وآخر قراءة مسجلة للعداد.';

  @override
  String get shortcutsTitle => 'اختصارات';

  @override
  String get shortcutHistory => 'سجل الخدمة';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعار غير مقروء',
      many: '$count إشعارًا غير مقروء',
      few: '$count إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
      zero: 'لا توجد إشعارات غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String get notificationsDemoNote =>
      'تذكيرات تجريبية داخل العرض فقط. لا يتم إرسال إشعارات حقيقية.';

  @override
  String get noNotifications => 'لا توجد إشعارات.';

  @override
  String get addVehicle => 'إضافة سيارة';

  @override
  String get editVehicle => 'تعديل السيارة';

  @override
  String get vehicleSelectedBadge => 'المختارة';

  @override
  String get setAsSelected => 'تعيين كسيارة مختارة';

  @override
  String vehicleSelectedDone(String name) {
    return 'أصبحت $name سيارتك المختارة.';
  }

  @override
  String get vehicleSaved => 'تم حفظ السيارة.';

  @override
  String get fieldEngineCode => 'كود المحرك (اختياري)';

  @override
  String get labelEngineCode => 'كود المحرك';

  @override
  String get updateMileage => 'تحديث العداد';

  @override
  String get fieldNewMileage => 'قراءة العداد الجديدة (كم)';

  @override
  String get mileageUpdated => 'تم تحديث العداد.';

  @override
  String mileageLastUpdated(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String get platePlaceholderNote => 'لوحة تجريبية — ليست رقم تسجيل حقيقيًا.';

  @override
  String get vehicleMaintenance => 'الصيانة والسجل';

  @override
  String get noVehiclesTitle => 'لا توجد سيارات بعد';

  @override
  String get noVehiclesBody => 'أضف سيارتك الأولى لمتابعة صيانتها.';

  @override
  String get maintenanceTitle => 'الصيانة';

  @override
  String get remindersTitle => 'تذكيرات الصيانة';

  @override
  String get historyTitle => 'سجل الخدمة';

  @override
  String get addPastService => 'إضافة خدمة سابقة';

  @override
  String dueAtKm(String km) {
    return 'مستحق عند $km';
  }

  @override
  String dueByDate(String date) {
    return 'مستحق بحلول $date';
  }

  @override
  String kmLeft(String km) {
    return 'متبقٍ $km';
  }

  @override
  String kmOverdue(String km) {
    return 'متأخر $km';
  }

  @override
  String reminderLastDone(String date, String km) {
    return 'آخر مرة $date عند $km';
  }

  @override
  String get noReminders => 'لا توجد عناصر صيانة متابَعة لهذه السيارة.';

  @override
  String get recordDetailTitle => 'تفاصيل الخدمة';

  @override
  String get labelProvider => 'مركز الخدمة';

  @override
  String get labelAmount => 'المبلغ';

  @override
  String get labelPartsReplaced => 'القطع المستبدلة';

  @override
  String get labelNotes => 'ملاحظات';

  @override
  String get labelServicesDone => 'الخدمات';

  @override
  String get labelRecordedBy => 'سُجِّلت بواسطة';

  @override
  String get notRecorded => 'غير مسجل';

  @override
  String invoiceReference(String number) {
    return 'من الفاتورة التجريبية $number';
  }

  @override
  String get fieldServiceTitle => 'الخدمة المنفذة';

  @override
  String get fieldServiceDate => 'تاريخ الخدمة';

  @override
  String get fieldServiceMileage => 'العداد وقت الخدمة (كم)';

  @override
  String get fieldProviderOptional => 'مركز الخدمة (اختياري)';

  @override
  String get fieldAmountOptional => 'المبلغ (جنيه، اختياري)';

  @override
  String get fieldPartsOptional => 'القطع المستبدلة (اختياري)';

  @override
  String get fieldNotesOptional => 'ملاحظات (اختياري)';

  @override
  String get fieldTrackerItem => 'إعادة ضبط تذكير (اختياري)';

  @override
  String get trackerNone => 'بدون';

  @override
  String get changeDate => 'تغيير التاريخ';

  @override
  String get manualServiceSaved => 'تمت إضافة الخدمة إلى سجلك.';

  @override
  String get historyPrivateNote =>
      'سجل الخدمة الخاص بك خاص. لا تراه مراكز الخدمة إلا بعد موافقتك على وصولها.';

  @override
  String get centersSearchHint => 'ابحث عن مراكز أو مناطق أو ماركات';

  @override
  String get filterMake => 'الماركة';

  @override
  String get filterSpecialty => 'التخصص';

  @override
  String get filterAny => 'الكل';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String demoRating(String rating) {
    return 'تقييم تجريبي $rating';
  }

  @override
  String get labelSupportedMakes => 'الماركات المدعومة';

  @override
  String get labelSpecialties => 'التخصصات';

  @override
  String get labelOpeningHours => 'مواعيد العمل';

  @override
  String get labelArea => 'المنطقة';

  @override
  String get centerServicesTitle => 'الخدمات والأسعار الاسترشادية';

  @override
  String get noCenterServices => 'لا توجد خدمات مدرجة بعد.';

  @override
  String get contactAction => 'تواصل';

  @override
  String contactSheetTitle(String name) {
    return 'التواصل مع $name';
  }

  @override
  String get contactSheetNote =>
      'للعرض فقط: هذا رقم تجريبي. لا يتم إجراء أي مكالمة أو رسالة.';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get locationNote =>
      'يُعرض الموقع حسب المنطقة فقط. لا توجد خريطة أو مسافات في العرض التجريبي.';

  @override
  String get partsSearchHint => 'ابحث عن قطع أو ماركات أو فئات';

  @override
  String get filtersButton => 'الفلاتر';

  @override
  String filtersCount(int count) {
    return 'الفلاتر ($count)';
  }

  @override
  String fitsMyVehicle(String name) {
    return 'مناسبة لـ $name';
  }

  @override
  String get filterPrice => 'السعر';

  @override
  String get priceAny => 'أي سعر';

  @override
  String priceUnder(String amount) {
    return 'أقل من $amount';
  }

  @override
  String priceBetween(String low, String high) {
    return '$low – $high';
  }

  @override
  String priceOver(String amount) {
    return 'أكثر من $amount';
  }

  @override
  String get filterAllBrands => 'كل الماركات';

  @override
  String get filterAllCategories => 'كل الفئات';

  @override
  String get showResults => 'عرض النتائج';

  @override
  String partsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة',
      many: '$count قطعة',
      few: '$count قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
      zero: 'لا توجد قطع',
    );
    return '$_temp0';
  }

  @override
  String get partsSearchOnlyNote =>
      'بحث وتصفح فقط. تواصل مع المتجر مباشرة — لا توجد سلة أو طلبات في AutoTeil.';

  @override
  String get availabilityIn => 'متوفر';

  @override
  String get availabilityLimited => 'كمية محدودة';

  @override
  String get availabilityOut => 'غير متوفر';

  @override
  String fitsYourVehicle(String name) {
    return 'مناسبة لسيارتك $name';
  }

  @override
  String notListedForVehicle(String name) {
    return 'غير مدرجة لسيارتك $name';
  }

  @override
  String get labelStore => 'المتجر';

  @override
  String get storeProductsTitle => 'منتجات هذا المتجر';

  @override
  String get noStoreProducts => 'لا توجد منتجات مدرجة بعد.';

  @override
  String get accessRequestsTitle => 'طلبات الوصول إلى سجل الخدمة';

  @override
  String accessRequestBody(String center, String vehicles) {
    return 'يطلب $center الاطلاع على سجل الخدمة الخاص بـ: $vehicles';
  }

  @override
  String get accessRequestExplain =>
      'وافق للسماح لهذا المركز بالاطلاع على سجل الخدمة وإضافة الخدمات القادمة إليه. لن تُضاف الفواتير السابقة. ارفض للحفاظ على خصوصية سجلك.';

  @override
  String get actionApprove => 'موافقة';

  @override
  String get actionReject => 'رفض';

  @override
  String accessApprovedDone(String center) {
    return 'أصبح بإمكان $center الاطلاع على سجل الخدمة الخاص بك.';
  }

  @override
  String accessRejectedDone(String center) {
    return 'تم رفض طلب $center. يظل سجلك خاصًا.';
  }

  @override
  String get storefrontPreviewNote =>
      'معاينة: هكذا يرى أصحاب السيارات متجرك ومنتجاتك في AutoTeil. تظهر تغييرات السعر والمخزون والتوافق هنا وفي بحث العملاء فورًا.';

  @override
  String compatibleWith(String vehicles) {
    return 'متوافق مع: $vehicles';
  }

  @override
  String get perfTitle => 'إجمالي المبيعات وإجمالي الربح';

  @override
  String get perfPrev30 => 'الـ 30 يومًا السابقة';

  @override
  String get perfPrev90 => 'الـ 90 يومًا السابقة';

  @override
  String get perfPrevYear => 'الفترة نفسها من العام الماضي';

  @override
  String perfVs(String period) {
    return 'مقارنةً بـ$period';
  }

  @override
  String perfUp(String percent) {
    return 'ارتفاع $percent';
  }

  @override
  String perfDown(String percent) {
    return 'انخفاض $percent';
  }

  @override
  String get perfNoChange => 'بدون تغيير';

  @override
  String get perfNoBaseline => 'لا توجد بيانات سابقة';

  @override
  String perfSummaryUp(String percent, String period) {
    return 'ارتفع إجمالي المبيعات بنسبة $percent مقارنةً بـ$period.';
  }

  @override
  String perfSummaryDown(String percent, String period) {
    return 'انخفض إجمالي المبيعات بنسبة $percent مقارنةً بـ$period.';
  }

  @override
  String perfSummaryFlat(String period) {
    return 'لم يتغير إجمالي المبيعات مقارنةً بـ$period.';
  }

  @override
  String perfSummaryNoBaseline(String period) {
    return 'لم تُسجَّل مبيعات في $period، لذا لا توجد مقارنة بعد.';
  }

  @override
  String get perfChartTitle => 'آخر 6 أشهر';

  @override
  String get perfPrevMonth => 'الشهر السابق';

  @override
  String get perfNoSalesPrevMonth => 'لا توجد مبيعات في الشهر السابق';

  @override
  String get perfShowTable => 'عرض كجدول';

  @override
  String get perfShowChart => 'عرض كرسم بياني';

  @override
  String get perfMonth => 'الشهر';

  @override
  String get myGarage => 'مرآبي';

  @override
  String get mapViewButton => 'عرض الخريطة';

  @override
  String get mapTitle => 'خريطة المراكز';

  @override
  String get mapListView => 'عرض القائمة';

  @override
  String get mapLocating => 'جارٍ تحديد موقعك…';

  @override
  String get mapLocationShown => 'يظهر موقعك التقريبي باللون الأزرق.';

  @override
  String get mapLocationDenied =>
      'لم يتم منح إذن الموقع، لذلك لا يظهر موقعك. ما زال بإمكانك تصفّح جميع المراكز على الخريطة.';

  @override
  String get mapLocationUnavailable =>
      'موقعك غير متاح حاليًا، لذلك لا يظهر على الخريطة. ما زال بإمكانك تصفّح جميع المراكز على الخريطة.';

  @override
  String get mapYourLocation => 'موقعك';

  @override
  String get mapGoToMyLocation => 'الانتقال إلى موقعي';

  @override
  String get mapShowAllCenters => 'عرض كل المراكز';

  @override
  String get mapZoomIn => 'تكبير';

  @override
  String get mapZoomOut => 'تصغير';

  @override
  String get mapViewCenterDetails => 'عرض تفاصيل المركز';

  @override
  String get mapCloseCard => 'إغلاق';

  @override
  String mapCenterMarker(String name, String area) {
    return '$name، $area. اضغط لعرض التفاصيل';
  }

  @override
  String get mapDemoLocationsNote =>
      'مواقع الخريطة في العرض التجريبي وهمية وتقريبية.';

  @override
  String get mapAttribution => '© مساهمو OpenStreetMap';

  @override
  String get loadingRideReady => 'نجهّز سيارتك…';
}
