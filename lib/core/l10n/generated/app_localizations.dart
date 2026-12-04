import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AutoTeil'**
  String get appTitle;

  /// No description provided for @demoModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo mode'**
  String get demoModeLabel;

  /// No description provided for @demoModeExplanation.
  ///
  /// In en, this message translates to:
  /// **'All data is fictional and stays on this device for this session only. Nothing is sent to a server or to real people.'**
  String get demoModeExplanation;

  /// No description provided for @roleSelectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a demo experience'**
  String get roleSelectorTitle;

  /// No description provided for @roleSelectorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Demo shortcut — this is not a real sign-in.'**
  String get roleSelectorSubtitle;

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'AUTOTEIL · CAIRO & GIZA'**
  String get heroEyebrow;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Precision care for the car you love.'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your garage, service history and trusted workshops — engineered into one place.'**
  String get heroSubtitle;

  /// No description provided for @heroCta.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get heroCta;

  /// No description provided for @heroImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Red sports car on a desert road'**
  String get heroImageLabel;

  /// No description provided for @roleCarOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Car Owner'**
  String get roleCarOwnerTitle;

  /// No description provided for @roleCarOwnerDescription.
  ///
  /// In en, this message translates to:
  /// **'Garage, maintenance history, service centers and spare parts.'**
  String get roleCarOwnerDescription;

  /// No description provided for @roleServiceCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Center'**
  String get roleServiceCenterTitle;

  /// No description provided for @roleServiceCenterDescription.
  ///
  /// In en, this message translates to:
  /// **'Customers, services, inventory, invoices and reports.'**
  String get roleServiceCenterDescription;

  /// No description provided for @rolePartsStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Spare Parts Store'**
  String get rolePartsStoreTitle;

  /// No description provided for @rolePartsStoreDescription.
  ///
  /// In en, this message translates to:
  /// **'Products, stock, sales invoices and storefront.'**
  String get rolePartsStoreDescription;

  /// No description provided for @roleEnterSemantics.
  ///
  /// In en, this message translates to:
  /// **'Enter the {role} demo'**
  String roleEnterSemantics(String role);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCenters.
  ///
  /// In en, this message translates to:
  /// **'Centers'**
  String get navCenters;

  /// No description provided for @navParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get navParts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navStorefront.
  ///
  /// In en, this message translates to:
  /// **'Storefront'**
  String get navStorefront;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get navServices;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @changeLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguageTooltip;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @settingsDemoSection.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get settingsDemoSection;

  /// No description provided for @switchRole.
  ///
  /// In en, this message translates to:
  /// **'Switch demo role'**
  String get switchRole;

  /// No description provided for @switchRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Return to the demo role selector'**
  String get switchRoleSubtitle;

  /// No description provided for @resetDemoData.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get resetDemoData;

  /// No description provided for @resetDemoDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore all sample data to its original state'**
  String get resetDemoDataSubtitle;

  /// No description provided for @resetDemoConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data?'**
  String get resetDemoConfirmTitle;

  /// No description provided for @resetDemoConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All changes made during this demo session will be discarded. Language and theme settings are kept.'**
  String get resetDemoConfirmBody;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @resetDemoDone.
  ///
  /// In en, this message translates to:
  /// **'Demo data has been reset.'**
  String get resetDemoDone;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @selectedVehicle.
  ///
  /// In en, this message translates to:
  /// **'Selected vehicle'**
  String get selectedVehicle;

  /// No description provided for @vehicleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 registered vehicle} other{{count} registered vehicles}}'**
  String vehicleCount(int count);

  /// No description provided for @labelMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get labelMileage;

  /// No description provided for @labelEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get labelEngine;

  /// No description provided for @labelYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get labelYear;

  /// No description provided for @labelPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get labelPlate;

  /// No description provided for @mileageValue.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String mileageValue(String value);

  /// No description provided for @moneyValue.
  ///
  /// In en, this message translates to:
  /// **'EGP {amount}'**
  String moneyValue(String amount);

  /// No description provided for @labelBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get labelBranch;

  /// No description provided for @demoBranchName.
  ///
  /// In en, this message translates to:
  /// **'Main Branch (demo)'**
  String get demoBranchName;

  /// No description provided for @metricProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get metricProducts;

  /// No description provided for @metricCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get metricCustomers;

  /// No description provided for @metricLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get metricLowStock;

  /// No description provided for @demoUserNote.
  ///
  /// In en, this message translates to:
  /// **'Fictional demo account'**
  String get demoUserNote;

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get statusOk;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusDue.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get statusDue;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @indicativeDemoPrice.
  ///
  /// In en, this message translates to:
  /// **'Indicative demo price'**
  String get indicativeDemoPrice;

  /// No description provided for @leaveRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this demo role?'**
  String get leaveRoleTitle;

  /// No description provided for @leaveRoleBody.
  ///
  /// In en, this message translates to:
  /// **'You will return to the demo role selector. Demo data is kept.'**
  String get leaveRoleBody;

  /// No description provided for @actionLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get actionLeave;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationRequired;

  /// No description provided for @validationPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get validationPositiveAmount;

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount (e.g. 1250 or 1250.50)'**
  String get validationAmount;

  /// No description provided for @validationWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get validationWholeNumber;

  /// No description provided for @validationPositiveWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number greater than zero'**
  String get validationPositiveWholeNumber;

  /// No description provided for @validationYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a year between {min} and {max}'**
  String validationYear(int min, int max);

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or filter.'**
  String get noResultsBody;

  /// No description provided for @periodLast30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get periodLast30Days;

  /// No description provided for @periodLast90Days.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get periodLast90Days;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @metricGrossSales.
  ///
  /// In en, this message translates to:
  /// **'Gross sales'**
  String get metricGrossSales;

  /// No description provided for @metricInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get metricInvoices;

  /// No description provided for @grossSalesNote.
  ///
  /// In en, this message translates to:
  /// **'Gross sales are invoice totals before any costs — not profit.'**
  String get grossSalesNote;

  /// No description provided for @lowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low-stock alerts'**
  String get lowStockAlerts;

  /// No description provided for @noLowStock.
  ///
  /// In en, this message translates to:
  /// **'All products are above their low-stock level.'**
  String get noLowStock;

  /// No description provided for @recentInvoices.
  ///
  /// In en, this message translates to:
  /// **'Recent invoices'**
  String get recentInvoices;

  /// No description provided for @noInvoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet'**
  String get noInvoicesTitle;

  /// No description provided for @noInvoicesBody.
  ///
  /// In en, this message translates to:
  /// **'Create a demo invoice to see it here.'**
  String get noInvoicesBody;

  /// No description provided for @newDemoInvoice.
  ///
  /// In en, this message translates to:
  /// **'New demo invoice'**
  String get newDemoInvoice;

  /// No description provided for @chartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Bar chart: {summary}'**
  String chartSemantics(String summary);

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone or vehicle'**
  String get customersSearchHint;

  /// No description provided for @vehicleIntake.
  ///
  /// In en, this message translates to:
  /// **'Vehicle intake'**
  String get vehicleIntake;

  /// No description provided for @customerVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get customerVehicles;

  /// No description provided for @customerInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices at this center'**
  String get customerInvoices;

  /// No description provided for @noCustomerInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices for this customer yet.'**
  String get noCustomerInvoices;

  /// No description provided for @customerNoVehicles.
  ///
  /// In en, this message translates to:
  /// **'No vehicles recorded.'**
  String get customerNoVehicles;

  /// No description provided for @labelPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get labelPhone;

  /// No description provided for @phonePlaceholderNote.
  ///
  /// In en, this message translates to:
  /// **'Demo placeholder — not a real number.'**
  String get phonePlaceholderNote;

  /// No description provided for @noCustomersTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersTitle;

  /// No description provided for @noCustomersBody.
  ///
  /// In en, this message translates to:
  /// **'Record a vehicle intake to add a customer.'**
  String get noCustomersBody;

  /// No description provided for @protectedHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'AutoTeil service history'**
  String get protectedHistoryTitle;

  /// No description provided for @protectedHistoryLocked.
  ///
  /// In en, this message translates to:
  /// **'This history belongs to the customer and is private. The customer must approve access first.'**
  String get protectedHistoryLocked;

  /// No description provided for @requestAccess.
  ///
  /// In en, this message translates to:
  /// **'Request access'**
  String get requestAccess;

  /// No description provided for @consentApproved.
  ///
  /// In en, this message translates to:
  /// **'Access approved (simulated)'**
  String get consentApproved;

  /// No description provided for @accessRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Access request sent. The customer can approve or reject it in their AutoTeil notifications.'**
  String get accessRequestSent;

  /// No description provided for @accessRequestAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the customer to approve or reject this request in AutoTeil.'**
  String get accessRequestAwaiting;

  /// No description provided for @consentPending.
  ///
  /// In en, this message translates to:
  /// **'Access requested — awaiting customer (simulated)'**
  String get consentPending;

  /// No description provided for @consentRejected.
  ///
  /// In en, this message translates to:
  /// **'Customer declined access (simulated)'**
  String get consentRejected;

  /// No description provided for @noAutoTeilAccount.
  ///
  /// In en, this message translates to:
  /// **'This customer has no linked AutoTeil account. Only this center\'s invoices are shown.'**
  String get noAutoTeilAccount;

  /// No description provided for @noHistoryRecords.
  ///
  /// In en, this message translates to:
  /// **'No service records yet.'**
  String get noHistoryRecords;

  /// No description provided for @recordedByOwner.
  ///
  /// In en, this message translates to:
  /// **'Added by owner'**
  String get recordedByOwner;

  /// No description provided for @recordedByCenter.
  ///
  /// In en, this message translates to:
  /// **'Recorded by service center'**
  String get recordedByCenter;

  /// No description provided for @providerUnknown.
  ///
  /// In en, this message translates to:
  /// **'Provider unknown'**
  String get providerUnknown;

  /// No description provided for @createInvoiceForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Create invoice for this customer'**
  String get createInvoiceForCustomer;

  /// No description provided for @intakeCustomerSection.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get intakeCustomerSection;

  /// No description provided for @intakeExistingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Existing customer'**
  String get intakeExistingCustomer;

  /// No description provided for @intakeNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get intakeNewCustomer;

  /// No description provided for @fieldCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get fieldCustomerName;

  /// No description provided for @fieldSelectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select customer'**
  String get fieldSelectCustomer;

  /// No description provided for @intakeVehicleSection.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get intakeVehicleSection;

  /// No description provided for @fieldMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get fieldMake;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldYear.
  ///
  /// In en, this message translates to:
  /// **'Model year'**
  String get fieldYear;

  /// No description provided for @fieldEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine (e.g. 1.6L)'**
  String get fieldEngine;

  /// No description provided for @fieldMileage.
  ///
  /// In en, this message translates to:
  /// **'Current mileage (km)'**
  String get fieldMileage;

  /// No description provided for @intakeSave.
  ///
  /// In en, this message translates to:
  /// **'Save intake'**
  String get intakeSave;

  /// No description provided for @intakeSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle intake saved.'**
  String get intakeSaved;

  /// No description provided for @addService.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addService;

  /// No description provided for @editService.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editService;

  /// No description provided for @fieldServiceName.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get fieldServiceName;

  /// No description provided for @fieldPricingType.
  ///
  /// In en, this message translates to:
  /// **'Pricing type'**
  String get fieldPricingType;

  /// No description provided for @pricingFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed price'**
  String get pricingFixed;

  /// No description provided for @pricingVariable.
  ///
  /// In en, this message translates to:
  /// **'Variable price'**
  String get pricingVariable;

  /// No description provided for @fieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (EGP)'**
  String get fieldPrice;

  /// No description provided for @fieldStartingPrice.
  ///
  /// In en, this message translates to:
  /// **'Starting price (EGP)'**
  String get fieldStartingPrice;

  /// No description provided for @priceFrom.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String priceFrom(String price);

  /// No description provided for @serviceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service saved.'**
  String get serviceSaved;

  /// No description provided for @noServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'No services yet'**
  String get noServicesTitle;

  /// No description provided for @noServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Add the services this center offers.'**
  String get noServicesBody;

  /// No description provided for @noBookingNote.
  ///
  /// In en, this message translates to:
  /// **'Services are listed for pricing and invoicing only. AutoTeil has no appointment booking.'**
  String get noBookingNote;

  /// No description provided for @inventorySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products or brands'**
  String get inventorySearchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get filterLowStock;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @fieldProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get fieldProductName;

  /// No description provided for @fieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer / brand'**
  String get fieldBrand;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get fieldCondition;

  /// No description provided for @fieldPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost (EGP)'**
  String get fieldPurchaseCost;

  /// No description provided for @fieldSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price (EGP)'**
  String get fieldSellingPrice;

  /// No description provided for @fieldInitialQuantity.
  ///
  /// In en, this message translates to:
  /// **'Initial quantity'**
  String get fieldInitialQuantity;

  /// No description provided for @fieldLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock level'**
  String get fieldLowStockThreshold;

  /// No description provided for @fieldCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatible vehicles (optional)'**
  String get fieldCompatibility;

  /// No description provided for @compatibilityHelper.
  ///
  /// In en, this message translates to:
  /// **'Separate with commas, e.g. BMW 320i (2016–2022). Leave empty for universal products.'**
  String get compatibilityHelper;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// No description provided for @conditionImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get conditionImported;

  /// No description provided for @conditionUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get conditionUsed;

  /// No description provided for @labelBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get labelBrand;

  /// No description provided for @labelCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get labelCategory;

  /// No description provided for @labelCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get labelCondition;

  /// No description provided for @labelPurchaseCost.
  ///
  /// In en, this message translates to:
  /// **'Purchase cost'**
  String get labelPurchaseCost;

  /// No description provided for @labelSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling price'**
  String get labelSellingPrice;

  /// No description provided for @labelLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock level'**
  String get labelLowStockThreshold;

  /// No description provided for @labelCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get labelCompatibility;

  /// No description provided for @universalFit.
  ///
  /// In en, this message translates to:
  /// **'Universal fit'**
  String get universalFit;

  /// No description provided for @stockBadgeLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get stockBadgeLow;

  /// No description provided for @stockBadgeOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get stockBadgeOut;

  /// No description provided for @stockBadgeOk.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get stockBadgeOk;

  /// No description provided for @quantityInStock.
  ///
  /// In en, this message translates to:
  /// **'{count} in stock'**
  String quantityInStock(String count);

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved.'**
  String get productSaved;

  /// No description provided for @noProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsTitle;

  /// No description provided for @noProductsBody.
  ///
  /// In en, this message translates to:
  /// **'Add a product to start tracking stock.'**
  String get noProductsBody;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust stock'**
  String get adjustStock;

  /// No description provided for @adjustAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get adjustAdd;

  /// No description provided for @adjustRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get adjustRemove;

  /// No description provided for @fieldAdjustQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldAdjustQuantity;

  /// No description provided for @fieldReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get fieldReason;

  /// No description provided for @reasonCountCorrection.
  ///
  /// In en, this message translates to:
  /// **'Stock count correction'**
  String get reasonCountCorrection;

  /// No description provided for @reasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged item'**
  String get reasonDamaged;

  /// No description provided for @reasonSoldOutside.
  ///
  /// In en, this message translates to:
  /// **'Sold outside AutoTeil'**
  String get reasonSoldOutside;

  /// No description provided for @reasonReceived.
  ///
  /// In en, this message translates to:
  /// **'Received from supplier'**
  String get reasonReceived;

  /// No description provided for @stockWouldBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Stock cannot go below zero (available: {count}).'**
  String stockWouldBeNegative(String count);

  /// No description provided for @stockAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Stock updated.'**
  String get stockAdjusted;

  /// No description provided for @stockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Manual stock adjustments'**
  String get stockAdjustments;

  /// No description provided for @noStockAdjustments.
  ///
  /// In en, this message translates to:
  /// **'No manual adjustments yet.'**
  String get noStockAdjustments;

  /// No description provided for @invoicesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by invoice number or customer'**
  String get invoicesSearchHint;

  /// No description provided for @labelInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice no.'**
  String get labelInvoiceNumber;

  /// No description provided for @labelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get labelDate;

  /// No description provided for @labelCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get labelCustomer;

  /// No description provided for @labelVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get labelVehicle;

  /// No description provided for @labelMileageAtService.
  ///
  /// In en, this message translates to:
  /// **'Mileage at service'**
  String get labelMileageAtService;

  /// No description provided for @demoInvoiceBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo Invoice — Not a Tax Invoice'**
  String get demoInvoiceBanner;

  /// No description provided for @demoInvoiceFootnote.
  ///
  /// In en, this message translates to:
  /// **'Simulated preview for demonstration only. Not a legally compliant tax invoice; no PDF has been issued or sent.'**
  String get demoInvoiceFootnote;

  /// No description provided for @createInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'New demo invoice'**
  String get createInvoiceTitle;

  /// No description provided for @invoiceWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in / other customer'**
  String get invoiceWalkIn;

  /// No description provided for @invoiceNoVehicle.
  ///
  /// In en, this message translates to:
  /// **'No vehicle'**
  String get invoiceNoVehicle;

  /// No description provided for @fieldCurrentMileage.
  ///
  /// In en, this message translates to:
  /// **'Current mileage (km)'**
  String get fieldCurrentMileage;

  /// No description provided for @lastRecordedMileage.
  ///
  /// In en, this message translates to:
  /// **'Last recorded: {value}'**
  String lastRecordedMileage(String value);

  /// No description provided for @invoiceItemsSection.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get invoiceItemsSection;

  /// No description provided for @addServiceLine.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addServiceLine;

  /// No description provided for @addPartLine.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPartLine;

  /// No description provided for @noLinesYet.
  ///
  /// In en, this message translates to:
  /// **'No items yet. Add services or parts.'**
  String get noLinesYet;

  /// No description provided for @lineTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get lineTypeService;

  /// No description provided for @lineTypePart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get lineTypePart;

  /// No description provided for @fieldUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price (EGP)'**
  String get fieldUnitPrice;

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity {count}'**
  String quantityLabel(String count);

  /// No description provided for @availableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String availableCount(String count);

  /// No description provided for @invoiceSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get invoiceSummary;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceTotal;

  /// No description provided for @createDemoInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create Demo Invoice'**
  String get createDemoInvoice;

  /// No description provided for @creatingInvoice.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creatingInvoice;

  /// No description provided for @discardInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this invoice?'**
  String get discardInvoiceTitle;

  /// No description provided for @discardInvoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been saved. Stock, sales and history stay unchanged.'**
  String get discardInvoiceBody;

  /// No description provided for @issueMissingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Select a customer or enter a name.'**
  String get issueMissingCustomer;

  /// No description provided for @issueNoLines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one service or part.'**
  String get issueNoLines;

  /// No description provided for @issueInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantities must be at least 1.'**
  String get issueInvalidQuantity;

  /// No description provided for @issueInvalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Prices must be greater than zero.'**
  String get issueInvalidPrice;

  /// No description provided for @issueMissingMileage.
  ///
  /// In en, this message translates to:
  /// **'Enter the current mileage for the selected vehicle.'**
  String get issueMissingMileage;

  /// No description provided for @issueMileageBelow.
  ///
  /// In en, this message translates to:
  /// **'Mileage cannot be lower than the last recorded {value}.'**
  String issueMileageBelow(String value);

  /// No description provided for @issueInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock for {name}.'**
  String issueInsufficientStock(String name);

  /// No description provided for @issueUnknownItem.
  ///
  /// In en, this message translates to:
  /// **'An item is no longer available.'**
  String get issueUnknownItem;

  /// No description provided for @invoiceCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo invoice created'**
  String get invoiceCreatedTitle;

  /// No description provided for @invoiceCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Sales, the invoice list and stock were updated locally.'**
  String get invoiceCreatedBody;

  /// No description provided for @historyEntryAdded.
  ///
  /// In en, this message translates to:
  /// **'A service entry was added to the customer\'s AutoTeil vehicle history (demo).'**
  String get historyEntryAdded;

  /// No description provided for @historyWithheldNoConsent.
  ///
  /// In en, this message translates to:
  /// **'Saved in this center\'s records only. It was not added to the customer\'s AutoTeil vehicle history because the customer has not approved access.'**
  String get historyWithheldNoConsent;

  /// No description provided for @sellingBelowCostWarning.
  ///
  /// In en, this message translates to:
  /// **'Selling price is below the purchase cost. Saving is still allowed.'**
  String get sellingBelowCostWarning;

  /// No description provided for @lineBelowCostWarning.
  ///
  /// In en, this message translates to:
  /// **'Below purchase cost ({cost}). This line sells at a loss; saving is still allowed.'**
  String lineBelowCostWarning(String cost);

  /// No description provided for @selectServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a service'**
  String get selectServiceTitle;

  /// No description provided for @selectPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a part'**
  String get selectPartTitle;

  /// No description provided for @searchServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get searchServicesHint;

  /// No description provided for @searchPartsHint.
  ///
  /// In en, this message translates to:
  /// **'Search parts'**
  String get searchPartsHint;

  /// No description provided for @noMoreStock.
  ///
  /// In en, this message translates to:
  /// **'No more stock available for this part.'**
  String get noMoreStock;

  /// No description provided for @reportsNote.
  ///
  /// In en, this message translates to:
  /// **'All figures are calculated from the demo invoices and stock adjustments.'**
  String get reportsNote;

  /// No description provided for @reportGrossSalesByMonth.
  ///
  /// In en, this message translates to:
  /// **'Gross sales by month'**
  String get reportGrossSalesByMonth;

  /// No description provided for @reportTotalSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Total, last 6 months'**
  String get reportTotalSixMonths;

  /// No description provided for @reportPartsGrossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross profit on parts'**
  String get reportPartsGrossProfit;

  /// No description provided for @reportPartsRevenue.
  ///
  /// In en, this message translates to:
  /// **'Parts revenue'**
  String get reportPartsRevenue;

  /// No description provided for @reportPartsCost.
  ///
  /// In en, this message translates to:
  /// **'Parts purchase cost'**
  String get reportPartsCost;

  /// No description provided for @reportServiceRevenue.
  ///
  /// In en, this message translates to:
  /// **'Service revenue (not included)'**
  String get reportServiceRevenue;

  /// No description provided for @reportGrossProfitExplanation.
  ///
  /// In en, this message translates to:
  /// **'Gross profit on parts = parts revenue − parts purchase cost. Service labour has no recorded cost, so it is excluded. This is not net profit: rent, salaries and other expenses are not included.'**
  String get reportGrossProfitExplanation;

  /// No description provided for @reportProductMovement.
  ///
  /// In en, this message translates to:
  /// **'Product sales & stock movement'**
  String get reportProductMovement;

  /// No description provided for @reportSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get reportSold;

  /// No description provided for @reportAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get reportAdjusted;

  /// No description provided for @reportInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get reportInStock;

  /// No description provided for @reportTopServices.
  ///
  /// In en, this message translates to:
  /// **'Most frequent services'**
  String get reportTopServices;

  /// No description provided for @reportTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top-selling parts'**
  String get reportTopProducts;

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 time} other{{count} times}}'**
  String timesCount(int count);

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}}'**
  String unitsCount(int count);

  /// No description provided for @noReportData.
  ///
  /// In en, this message translates to:
  /// **'No sales yet.'**
  String get noReportData;

  /// No description provided for @homeSpendingThisYear.
  ///
  /// In en, this message translates to:
  /// **'Spent this year'**
  String get homeSpendingThisYear;

  /// No description provided for @homeSpendingSinceJoining.
  ///
  /// In en, this message translates to:
  /// **'Since joining AutoTeil'**
  String get homeSpendingSinceJoining;

  /// No description provided for @spendingNote.
  ///
  /// In en, this message translates to:
  /// **'Totals of the amounts recorded in your service history (demo figures).'**
  String get spendingNote;

  /// No description provided for @homeMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming maintenance'**
  String get homeMaintenanceTitle;

  /// No description provided for @homeAllGood.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention right now for this vehicle.'**
  String get homeAllGood;

  /// No description provided for @estimatesNote.
  ///
  /// In en, this message translates to:
  /// **'Due dates and mileage are estimates based on service intervals and your last recorded mileage.'**
  String get estimatesNote;

  /// No description provided for @shortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcutsTitle;

  /// No description provided for @shortcutHistory.
  ///
  /// In en, this message translates to:
  /// **'Service history'**
  String get shortcutHistory;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unread notifications} =1{1 unread notification} other{{count} unread notifications}}'**
  String notificationsUnread(int count);

  /// No description provided for @notificationsDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Sample reminders shown inside the demo. No real push notifications are sent.'**
  String get notificationsDemoNote;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications.'**
  String get noNotifications;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicle;

  /// No description provided for @editVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicle;

  /// No description provided for @vehicleSelectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get vehicleSelectedBadge;

  /// No description provided for @setAsSelected.
  ///
  /// In en, this message translates to:
  /// **'Set as selected vehicle'**
  String get setAsSelected;

  /// No description provided for @vehicleSelectedDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your selected vehicle.'**
  String vehicleSelectedDone(String name);

  /// No description provided for @vehicleSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle saved.'**
  String get vehicleSaved;

  /// No description provided for @fieldEngineCode.
  ///
  /// In en, this message translates to:
  /// **'Engine code (optional)'**
  String get fieldEngineCode;

  /// No description provided for @labelEngineCode.
  ///
  /// In en, this message translates to:
  /// **'Engine code'**
  String get labelEngineCode;

  /// No description provided for @updateMileage.
  ///
  /// In en, this message translates to:
  /// **'Update mileage'**
  String get updateMileage;

  /// No description provided for @fieldNewMileage.
  ///
  /// In en, this message translates to:
  /// **'New mileage (km)'**
  String get fieldNewMileage;

  /// No description provided for @mileageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mileage updated.'**
  String get mileageUpdated;

  /// No description provided for @mileageLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String mileageLastUpdated(String date);

  /// No description provided for @platePlaceholderNote.
  ///
  /// In en, this message translates to:
  /// **'Demo plate placeholder — not a real registration.'**
  String get platePlaceholderNote;

  /// No description provided for @vehicleMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance & history'**
  String get vehicleMaintenance;

  /// No description provided for @noVehiclesTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet'**
  String get noVehiclesTitle;

  /// No description provided for @noVehiclesBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first vehicle to track its maintenance.'**
  String get noVehiclesBody;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenanceTitle;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reminders'**
  String get remindersTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Service history'**
  String get historyTitle;

  /// No description provided for @addPastService.
  ///
  /// In en, this message translates to:
  /// **'Add past service'**
  String get addPastService;

  /// No description provided for @dueAtKm.
  ///
  /// In en, this message translates to:
  /// **'Due at {km}'**
  String dueAtKm(String km);

  /// No description provided for @dueByDate.
  ///
  /// In en, this message translates to:
  /// **'Due by {date}'**
  String dueByDate(String date);

  /// No description provided for @kmLeft.
  ///
  /// In en, this message translates to:
  /// **'{km} left'**
  String kmLeft(String km);

  /// No description provided for @kmOverdue.
  ///
  /// In en, this message translates to:
  /// **'{km} overdue'**
  String kmOverdue(String km);

  /// No description provided for @reminderLastDone.
  ///
  /// In en, this message translates to:
  /// **'Last done {date} at {km}'**
  String reminderLastDone(String date, String km);

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No tracked maintenance items for this vehicle.'**
  String get noReminders;

  /// No description provided for @recordDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get recordDetailTitle;

  /// No description provided for @labelProvider.
  ///
  /// In en, this message translates to:
  /// **'Service center'**
  String get labelProvider;

  /// No description provided for @labelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get labelAmount;

  /// No description provided for @labelPartsReplaced.
  ///
  /// In en, this message translates to:
  /// **'Parts replaced'**
  String get labelPartsReplaced;

  /// No description provided for @labelNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get labelNotes;

  /// No description provided for @labelServicesDone.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get labelServicesDone;

  /// No description provided for @labelRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get labelRecordedBy;

  /// No description provided for @notRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get notRecorded;

  /// No description provided for @invoiceReference.
  ///
  /// In en, this message translates to:
  /// **'From demo invoice {number}'**
  String invoiceReference(String number);

  /// No description provided for @fieldServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service performed'**
  String get fieldServiceTitle;

  /// No description provided for @fieldServiceDate.
  ///
  /// In en, this message translates to:
  /// **'Service date'**
  String get fieldServiceDate;

  /// No description provided for @fieldServiceMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage at service (km)'**
  String get fieldServiceMileage;

  /// No description provided for @fieldProviderOptional.
  ///
  /// In en, this message translates to:
  /// **'Service center (optional)'**
  String get fieldProviderOptional;

  /// No description provided for @fieldAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Amount (EGP, optional)'**
  String get fieldAmountOptional;

  /// No description provided for @fieldPartsOptional.
  ///
  /// In en, this message translates to:
  /// **'Parts replaced (optional)'**
  String get fieldPartsOptional;

  /// No description provided for @fieldNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get fieldNotesOptional;

  /// No description provided for @fieldTrackerItem.
  ///
  /// In en, this message translates to:
  /// **'Resets reminder (optional)'**
  String get fieldTrackerItem;

  /// No description provided for @trackerNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get trackerNone;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @manualServiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service added to your history.'**
  String get manualServiceSaved;

  /// No description provided for @historyPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Your service history is private. Service centers can see it only after you approve their access.'**
  String get historyPrivateNote;

  /// No description provided for @centersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search centers, areas or brands'**
  String get centersSearchHint;

  /// No description provided for @filterMake.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get filterMake;

  /// No description provided for @filterSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get filterSpecialty;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @demoRating.
  ///
  /// In en, this message translates to:
  /// **'{rating} demo rating'**
  String demoRating(String rating);

  /// No description provided for @labelSupportedMakes.
  ///
  /// In en, this message translates to:
  /// **'Supported brands'**
  String get labelSupportedMakes;

  /// No description provided for @labelSpecialties.
  ///
  /// In en, this message translates to:
  /// **'Specialties'**
  String get labelSpecialties;

  /// No description provided for @labelOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get labelOpeningHours;

  /// No description provided for @labelArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get labelArea;

  /// No description provided for @centerServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services and indicative prices'**
  String get centerServicesTitle;

  /// No description provided for @noCenterServices.
  ///
  /// In en, this message translates to:
  /// **'No services listed yet.'**
  String get noCenterServices;

  /// No description provided for @contactAction.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactAction;

  /// No description provided for @contactSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact {name}'**
  String contactSheetTitle(String name);

  /// No description provided for @contactSheetNote.
  ///
  /// In en, this message translates to:
  /// **'Demo only: this is a placeholder number. No call or message is made.'**
  String get contactSheetNote;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @locationNote.
  ///
  /// In en, this message translates to:
  /// **'Shown by area only. The demo has no map or distance information.'**
  String get locationNote;

  /// No description provided for @partsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search parts, brands or categories'**
  String get partsSearchHint;

  /// No description provided for @filtersButton.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersButton;

  /// No description provided for @filtersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String filtersCount(int count);

  /// No description provided for @fitsMyVehicle.
  ///
  /// In en, this message translates to:
  /// **'Fits my {name}'**
  String fitsMyVehicle(String name);

  /// No description provided for @filterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get filterPrice;

  /// No description provided for @priceAny.
  ///
  /// In en, this message translates to:
  /// **'Any price'**
  String get priceAny;

  /// No description provided for @priceUnder.
  ///
  /// In en, this message translates to:
  /// **'Under {amount}'**
  String priceUnder(String amount);

  /// No description provided for @priceBetween.
  ///
  /// In en, this message translates to:
  /// **'{low} – {high}'**
  String priceBetween(String low, String high);

  /// No description provided for @priceOver.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String priceOver(String amount);

  /// No description provided for @filterAllBrands.
  ///
  /// In en, this message translates to:
  /// **'All brands'**
  String get filterAllBrands;

  /// No description provided for @filterAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get filterAllCategories;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResults;

  /// No description provided for @partsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part found} other{{count} parts found}}'**
  String partsCount(int count);

  /// No description provided for @partsSearchOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Search and browse only. Contact the store directly — AutoTeil has no cart or ordering.'**
  String get partsSearchOnlyNote;

  /// No description provided for @availabilityIn.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get availabilityIn;

  /// No description provided for @availabilityLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited stock'**
  String get availabilityLimited;

  /// No description provided for @availabilityOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get availabilityOut;

  /// No description provided for @fitsYourVehicle.
  ///
  /// In en, this message translates to:
  /// **'Fits your {name}'**
  String fitsYourVehicle(String name);

  /// No description provided for @notListedForVehicle.
  ///
  /// In en, this message translates to:
  /// **'Not listed for your {name}'**
  String notListedForVehicle(String name);

  /// No description provided for @labelStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get labelStore;

  /// No description provided for @storeProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products from this store'**
  String get storeProductsTitle;

  /// No description provided for @noStoreProducts.
  ///
  /// In en, this message translates to:
  /// **'No products listed yet.'**
  String get noStoreProducts;

  /// No description provided for @accessRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service history access requests'**
  String get accessRequestsTitle;

  /// No description provided for @accessRequestBody.
  ///
  /// In en, this message translates to:
  /// **'{center} asks to view your service history for: {vehicles}'**
  String accessRequestBody(String center, String vehicles);

  /// No description provided for @accessRequestExplain.
  ///
  /// In en, this message translates to:
  /// **'Approve to let this center see your service history and add future services to it. Earlier invoices are not added. Reject to keep your history private.'**
  String get accessRequestExplain;

  /// No description provided for @actionApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// No description provided for @actionReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get actionReject;

  /// No description provided for @accessApprovedDone.
  ///
  /// In en, this message translates to:
  /// **'{center} can now see your service history.'**
  String accessApprovedDone(String center);

  /// No description provided for @accessRejectedDone.
  ///
  /// In en, this message translates to:
  /// **'Request from {center} rejected. Your history stays private.'**
  String accessRejectedDone(String center);

  /// No description provided for @storefrontPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: this is how car owners see your store and products in AutoTeil. Price, stock and compatibility changes appear here and in customer search immediately.'**
  String get storefrontPreviewNote;

  /// No description provided for @compatibleWith.
  ///
  /// In en, this message translates to:
  /// **'Compatible with: {vehicles}'**
  String compatibleWith(String vehicles);

  /// No description provided for @perfTitle.
  ///
  /// In en, this message translates to:
  /// **'Gross sales & gross profit'**
  String get perfTitle;

  /// No description provided for @perfPrev30.
  ///
  /// In en, this message translates to:
  /// **'the previous 30 days'**
  String get perfPrev30;

  /// No description provided for @perfPrev90.
  ///
  /// In en, this message translates to:
  /// **'the previous 90 days'**
  String get perfPrev90;

  /// No description provided for @perfPrevYear.
  ///
  /// In en, this message translates to:
  /// **'the same period last year'**
  String get perfPrevYear;

  /// No description provided for @perfVs.
  ///
  /// In en, this message translates to:
  /// **'vs {period}'**
  String perfVs(String period);

  /// No description provided for @perfUp.
  ///
  /// In en, this message translates to:
  /// **'Up {percent}'**
  String perfUp(String percent);

  /// No description provided for @perfDown.
  ///
  /// In en, this message translates to:
  /// **'Down {percent}'**
  String perfDown(String percent);

  /// No description provided for @perfNoChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get perfNoChange;

  /// No description provided for @perfNoBaseline.
  ///
  /// In en, this message translates to:
  /// **'No earlier data'**
  String get perfNoBaseline;

  /// No description provided for @perfSummaryUp.
  ///
  /// In en, this message translates to:
  /// **'Gross sales are up {percent} compared with {period}.'**
  String perfSummaryUp(String percent, String period);

  /// No description provided for @perfSummaryDown.
  ///
  /// In en, this message translates to:
  /// **'Gross sales are down {percent} compared with {period}.'**
  String perfSummaryDown(String percent, String period);

  /// No description provided for @perfSummaryFlat.
  ///
  /// In en, this message translates to:
  /// **'Gross sales are unchanged compared with {period}.'**
  String perfSummaryFlat(String period);

  /// No description provided for @perfSummaryNoBaseline.
  ///
  /// In en, this message translates to:
  /// **'No sales were recorded in {period}, so there is nothing to compare yet.'**
  String perfSummaryNoBaseline(String period);

  /// No description provided for @perfChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get perfChartTitle;

  /// No description provided for @perfPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'the previous month'**
  String get perfPrevMonth;

  /// No description provided for @perfNoSalesPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'No sales in the previous month'**
  String get perfNoSalesPrevMonth;

  /// No description provided for @perfShowTable.
  ///
  /// In en, this message translates to:
  /// **'Show as table'**
  String get perfShowTable;

  /// No description provided for @perfShowChart.
  ///
  /// In en, this message translates to:
  /// **'Show as chart'**
  String get perfShowChart;

  /// No description provided for @perfMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get perfMonth;

  /// No description provided for @myGarage.
  ///
  /// In en, this message translates to:
  /// **'My Garage'**
  String get myGarage;

  /// No description provided for @mapViewButton.
  ///
  /// In en, this message translates to:
  /// **'Map view'**
  String get mapViewButton;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Centers map'**
  String get mapTitle;

  /// No description provided for @mapListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get mapListView;

  /// No description provided for @mapLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get mapLocating;

  /// No description provided for @mapLocationShown.
  ///
  /// In en, this message translates to:
  /// **'Your approximate location is shown in blue.'**
  String get mapLocationShown;

  /// No description provided for @mapLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not given, so your position isn\'t shown. You can still browse all centers on the map.'**
  String get mapLocationDenied;

  /// No description provided for @mapLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your location is unavailable right now, so your position isn\'t shown. You can still browse all centers on the map.'**
  String get mapLocationUnavailable;

  /// No description provided for @mapYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location'**
  String get mapYourLocation;

  /// No description provided for @mapGoToMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Go to my location'**
  String get mapGoToMyLocation;

  /// No description provided for @mapShowAllCenters.
  ///
  /// In en, this message translates to:
  /// **'Show all centers'**
  String get mapShowAllCenters;

  /// No description provided for @mapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get mapZoomOut;

  /// No description provided for @mapViewCenterDetails.
  ///
  /// In en, this message translates to:
  /// **'View center details'**
  String get mapViewCenterDetails;

  /// No description provided for @mapCloseCard.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get mapCloseCard;

  /// No description provided for @mapCenterMarker.
  ///
  /// In en, this message translates to:
  /// **'{name}, {area}. Tap for details'**
  String mapCenterMarker(String name, String area);

  /// No description provided for @mapDemoLocationsNote.
  ///
  /// In en, this message translates to:
  /// **'Demo map positions are fictional and approximate.'**
  String get mapDemoLocationsNote;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapAttribution;

  /// Message on the full-screen loading state under the turning wheel.
  ///
  /// In en, this message translates to:
  /// **'Getting your ride ready…'**
  String get loadingRideReady;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
