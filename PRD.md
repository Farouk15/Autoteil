# AutoTeil --- Product Requirements Document

**Status:** Initial production specification\
**Version:** 1.0\
**Product name:** AutoTeil\
**Primary market:** Cairo and Giza, Egypt\
**Initial-year planning target:** 100 service centers and 10,000
car-owner accounts\
**Document rule:** This PRD is the product-behavior source of truth. If
a visual reference conflicts with this document, follow this PRD.

## 1. Product vision

AutoTeil connects car owners with service centers and spare-parts
stores, while giving automotive businesses practical tools to run daily
operations. For car owners, it provides vehicle records, maintenance
reminders, service-center discovery, and compatible-parts comparison.
For businesses, it provides a business-management workspace for
customers, services, inventory, purchases, sales, invoices, branches,
and reports.

AutoTeil is not initially a booking, checkout, or delivery marketplace.
Customers discover providers and products, compare information, and
contact the business directly. A business can issue an invoice and,
where the customer authorizes it, add the service to the vehicle's
AutoTeil history.

## 2. Goals and non-goals

### 2.1 Goals

-   Make it easy to discover service centers and spare parts relevant to
    a customer's vehicle.
-   Keep a reliable, chronological service history for each registered
    vehicle.
-   Remind owners about maintenance using mileage, elapsed time, or
    both.
-   Give service centers and spare-parts stores useful operational
    software.
-   Support multiple branches with branch-level data isolation and
    consolidated owner reporting.
-   Protect customer vehicle data and require customer authorization
    before a business views protected history.
-   Launch with a production-quality foundation that can expand beyond
    Cairo and Giza.

### 2.2 Non-goals for the initial release

-   Appointment booking or workshop scheduling.
-   In-app cart, checkout, payment for spare parts, or order fulfilment.
-   Commission on provider sales or customer bookings.
-   Spare-parts delivery/logistics.
-   In-app complaint/dispute resolution; the current operational process
    is outside the app.
-   AI-generated maintenance recommendations. Maintenance intervals are
    configured by the provider initially.
-   Offline creation or editing of records.

## 3. User roles

1.  **Car Owner** --- registers vehicles, discovers businesses/products,
    manages personal vehicle history, and receives reminders.
2.  **Service Center** --- manages services, customers, vehicles
    presented for service, parts inventory, purchases, invoices,
    branches, and reports.
3.  **Spare Parts Store** --- manages product listings, stock,
    purchases, sales/invoices, branches, and reports.
4.  **Admin** --- manages users, businesses, catalog data, approvals,
    subscriptions, reviews, notifications, and audit visibility.

A business account may be a service center or a spare-parts store. Both
use a shared business application shell; available modules depend on
business type. A business may have multiple branches. Each branch has
its own subscription and operational dataset.

## 4. Geography and vehicle coverage

-   Initial launch geography: Cairo and Giza.
-   Support all common car makes and models in Egypt; do not restrict
    the product to German vehicles.
-   Admin manages makes, models, generations/variants where needed,
    engine options, and product categories.
-   Vehicle compatibility is curated by the store owner or managed
    catalog data. Some universal products (for example, certain oils)
    may not need a vehicle-specific fitment.
-   Do not require a part number/SKU field for a spare-parts listing.

## 5. Authentication and onboarding

-   No guest mode: users must authenticate to use the application.
-   Support phone number + OTP and email + password authentication.
-   Show introductory onboarding slides before the authentication flow.
-   During registration, users select/complete the relevant account
    type.
-   A car owner can register multiple vehicles.
-   Vehicle registration captures: make, model, engine displacement,
    model year, current mileage, and license plate. Engine code is
    optional. No vehicle photo is required.
-   Mileage is required when registering a vehicle and can be updated
    later.
-   User can edit their own vehicle information.
-   Customer authentication and business authentication must use secure,
    role-aware authorization. Do not rely on hiding UI controls as a
    security boundary.

## 6. Car-owner application

### 6.1 Home

Show: - Number of registered vehicles and a way to switch/edit
vehicles. - Maintenance spending since joining AutoTeil and during the
current year. - Upcoming maintenance reminders. - A direct entry to the
selected vehicle's service history. - Navigation to service centers,
spare parts, recent services, and profile/settings.

### 6.2 Garage and vehicle details

-   List all vehicles belonging to the customer.
-   Show make/model/year, engine details where available, license plate,
    and latest mileage.
-   Allow the customer to update mileage and editable vehicle details.
-   Show vehicle maintenance status and the chronological service
    history.
-   Allow customers to manually enter historical services performed
    before joining AutoTeil.
-   A service record should capture date, odometer reading, provider if
    known, service/part items, amounts where known, and notes where
    appropriate.
-   Show total recorded maintenance spending for each vehicle.

### 6.3 Maintenance tracker and reminders

-   Show maintenance components/items, latest known replacement/service,
    date and mileage, and next expected due point.
-   A reminder may be based on mileage, time, or both.
-   Initial replacement intervals are configured by the service provider
    when recording/configuring the relevant maintenance item. AI
    recommendations are out of scope for the initial release.
-   The system must avoid duplicate reminders for the same due event.
-   Push notifications are required.
-   Reminder calculations must clearly distinguish estimates from
    confirmed service history. A reminder is not proof that maintenance
    was performed.
-   If mileage is stale or unavailable, explain that the reminder
    estimate may be inaccurate and prompt the owner to update mileage.

### 6.4 Discover service centers

-   Search and filter service centers.
-   Show nearby centers on a map and in a list.
-   Business profile includes address/location, contact details, opening
    hours, rating/reviews, brands serviced, specialties, and available
    services/prices.
-   Customer can inspect service offerings and prices before visiting.
-   No booking or appointment workflow.
-   Provide direct contact actions (for example, phone/WhatsApp if the
    provider has supplied those details).

### 6.5 Discover spare parts

-   A dedicated spare-parts discovery page.
-   Use the selected vehicle to prioritize compatible parts.
-   Product card/details show product name, brand/manufacturer, price,
    stock availability/quantity where appropriate, condition, store, and
    compatibility information.
-   Product details show stores carrying the same or equivalent product
    and allow price comparison across stores.
-   Customers can filter by price, condition, brand/category, and
    location where available.
-   Customers may contact a store directly.
-   No cart, checkout, online ordering, or delivery in the initial
    release.
-   Product condition values initially include New, Imported, and Used.
    Because Imported can overlap with New, preserve the selected
    business-facing labels and model condition/origin carefully; do not
    silently reinterpret these labels.

### 6.6 Recent services, reviews, and notifications

-   Customer can view recent services and full vehicle history.
-   Customers can rate/review businesses, subject to anti-abuse rules
    and moderation.
-   Push notification inbox and device push notifications.
-   Notification preferences should be configurable where practical.

### 6.7 Offline behavior

-   Customer can access previously cached vehicle information and
    service history offline in read-only mode.
-   No offline edits, invoice creation, or queued write operations.
-   Clearly show offline/stale-data state. Cache must be protected on
    device and should not expose another user's data.

## 7. Service-center business application

### 7.1 Business profile and services

-   Center specifies branches, locations, brands serviced, specialties,
    working hours, and contact details.
-   Center creates and manages its service catalog.
-   A service may have a fixed price or a variable/optional price set by
    the business.
-   Public profile displays approved information and services/prices.
-   Admin approval is required before a business profile is published.

### 7.2 Customer and vehicle intake

-   Staff can find or create a customer and register the vehicle/mileage
    presented for service.
-   Existing customer vehicle data is private by default.
-   A center must obtain customer authorization before viewing protected
    service history.
-   Once authorized, display only the information needed for the current
    service context.
-   Do not assume that a center can access all customer vehicles or all
    history permanently.

### 7.3 Invoices and service history

-   Create an invoice containing any combination of services and spare
    parts.
-   Invoice captures customer, vehicle, branch, date/time, odometer
    reading, line items, quantities, unit prices, discounts/tax if
    configured, totals, and payment status.
-   Product stock decreases atomically when an invoice is finalized.
-   Service records are created from finalized invoices where
    applicable, subject to the customer's authorization and the defined
    consent workflow.
-   Center can add notes to a service record. Photos are not required.
-   Generate a PDF invoice.
-   If the customer has an AutoTeil account, deliver the invoice in-app
    and update the customer's vehicle record only under the applicable
    authorization rules.
-   If the customer does not have an account, allow the business to send
    the PDF invoice through WhatsApp. This does not require creating a
    customer account.
-   No debt/credit/deferred-payment ledger in the initial release.

### 7.4 Inventory and purchasing

-   Manage products with name, brand/manufacturer, selling price,
    purchase cost, quantity, condition, category, and compatibility
    where relevant.
-   Part number/SKU is not required.
-   Product images are optional.
-   Create supplier purchase invoices; finalized purchase invoices
    increase stock.
-   Finalized sales invoices decrease stock.
-   If stock changes due to a sale outside AutoTeil or a correction,
    owner can make a manual stock adjustment with a reason and audit
    record.
-   Low-stock threshold and alerts.
-   Multiple warehouses may exist within a branch. Branches remain
    separate business units for operational data.
-   Manual stock transfer between branches can be represented through
    controlled adjustment/transfer records; prevent silent stock
    creation or loss.

### 7.5 Dashboard, reporting, and branches

-   Business dashboard includes customers, inventory, sales, invoices,
    services, and operational summaries.
-   Reports include sales over time, product movement, gross sales,
    product cost, gross profit, low-stock items, and most frequent
    services/products where supported.
-   User specifically requested product/sales-focused financial
    analysis, not a full operating-expense accounting system. Do not
    invent rent, payroll, utilities, or full net-profit accounting.
-   Multiple branches: each branch has separate inventory,
    staff/operational records, sales, invoices, and reports.
-   Provide an owner-level consolidated view that aggregates branch data
    without merging branch records.
-   Each additional branch requires its own subscription.
-   Business dashboard can be viewed offline using cached data,
    read-only. No data changes while offline.

### 7.6 Employee access

-   Current requirement: owner and employees use the same login
    credentials and have the same permissions.
-   This creates accountability and security risks. The implementation
    must not invent individual employee accounts or different permission
    levels without approval.
-   Record the shared-account limitation explicitly. Audit logs can
    identify the shared business account, but cannot reliably identify
    which human performed an action unless the business later adopts
    individual identities or an approved PIN/identity mechanism.

## 8. Spare-parts-store business application

-   Store profile includes branches, locations, contact information,
    hours, and approval status.
-   Store can create product listings with name, brand/manufacturer,
    selling price, purchase cost where relevant to internal management,
    available quantity, condition (New / Imported / Used), category,
    optional images, and compatibility.
-   Store determines vehicle compatibility. Some products may be
    universal.
-   Product listing is searchable and can appear for multiple compatible
    vehicles.
-   Customer can compare the same product across multiple stores.
-   Stock is updated through purchase and finalized sales invoices;
    manual adjustments are supported with audit reasons.
-   No part-number/SKU requirement.
-   No customer cart, ordering, payment, delivery, or commission in the
    initial release.
-   Multiple warehouses and branches supported under the branch rules
    above.

## 9. Admin web application

-   Separate admin website, implemented within the agreed Flutter
    ecosystem unless architecture review identifies a compelling reason
    otherwise.
-   Admin approves each service center/store before public listing.
-   Admin can edit business and product details, manage
    makes/models/categories, moderate reviews, manage subscriptions and
    payments, and send notifications to individuals or groups.
-   Admin dashboard shows user counts, business counts, subscription
    status/revenue, and platform activity. Do not include bookings
    because bookings are out of scope.
-   Two admin access levels: read-only and edit-capable.
-   Important administrative and business actions are logged.
-   Complaints/disputes are handled outside the app in the current
    release; no in-app case-management feature.

## 10. Subscriptions and payments

-   Business subscription pricing is not finalized. Do not hardcode a
    price in code or product copy.
-   One subscription plan initially; all business features are included.
-   Offer a configurable free trial.
-   Online subscription payments are supported. Admin can also record a
    manual payment on behalf of a business.
-   Subscription renews when payment is successfully confirmed.
-   Expired business account becomes read-only.
-   Business data may be deleted after a 3-month post-expiry grace
    period, subject to export, retention, legal, and operational
    safeguards. Customer-owned vehicle records and service history must
    not be deleted because a provider subscription expired.
-   Businesses can export their data to Excel/CSV and PDF before
    deletion.
-   Coupons/discounts may be supported.
-   Each additional branch has a separate subscription.
-   Additional-car pricing for customers is unresolved: the user
    suggested a 50% increase for each additional car but has not
    confirmed who pays or whether customer subscriptions exist.
    Implement as configurable and disabled until product/business rules
    are approved. Claude may propose a test price in
    documentation/configuration only, clearly marked as a temporary
    assumption and never hardcoded into production billing.

## 11. Data privacy, security, and reliability

-   Customer vehicle records and service history are customer-owned
    personal data and must be protected.
-   Businesses only access customer data for an authorized purpose and
    within the consent scope.
-   Enforce authorization on the backend/database, not only in Flutter
    UI.
-   Use role- and branch-scoped access controls and database row-level
    security where supported.
-   Use secure authentication, rate limits, input validation, secure
    secrets management, encrypted transport, protected local cache, and
    audit logs for sensitive operations.
-   Backups are required and restoration must be tested.
-   Use atomic database transactions for invoice finalization and
    inventory changes.
-   Prevent duplicate invoice submission and duplicate payment
    processing through idempotency.
-   Do not expose internal database IDs or secrets unnecessarily.
-   Log security-relevant events without logging passwords, OTPs,
    tokens, or unnecessary personal data.

## 12. Success metrics

-   Number of approved active businesses and branches.
-   Number of registered car-owner accounts and vehicles.
-   Monthly active customers and businesses.
-   Searches leading to provider profile views/contact actions.
-   Percentage of active vehicles with current mileage.
-   Reminder delivery and engagement rates.
-   Number of invoices and service records generated.
-   Inventory accuracy and stock adjustment frequency.
-   Subscription conversion, renewal, and churn.
-   Customer review quality and moderation rates.

## 13. Acceptance criteria (high-level)

-   A new owner can register, authenticate, add a vehicle, and see its
    dashboard.
-   A customer can search service centers and spare parts relevant to a
    vehicle.
-   A customer can manually add historical maintenance and see a
    timeline.
-   A business cannot read protected customer service history without
    valid customer authorization.
-   A center can create a mixed service/parts invoice and finalize it
    exactly once.
-   Invoice finalization updates stock and, where authorized, service
    history atomically.
-   A store can publish products and customers can compare
    stores/prices.
-   Branch records remain isolated; owner consolidated reports aggregate
    correctly.
-   Expired subscription changes business access to read-only and
    preserves customer-owned data.
-   Admin can approve businesses, manage catalog data, and send
    notifications.
-   Offline screens are read-only and clearly identify stale data.
-   Core flows pass the test plan before production release.

## 14. Open decisions (must not be silently guessed)

1.  Exact customer service-history authorization UX: use the simplest
    secure flow, recommended as a one-time in-app approval request with
    clear scope and expiry; if customer is not present/online, deny
    access rather than bypass consent. Confirm with product owner before
    production.
2.  Additional-car fee: +50% was suggested, but payer and subscription
    model are unresolved. Keep configurable and disabled pending
    approval.
3.  Shared employee login: all staff share owner credentials and
    permissions. This is accepted as current requirement but has audit
    limitations; recommend individual staff accounts before broad
    production rollout.
4.  Exact business-data deletion scope after 3 months, export format,
    legal retention, and final warning schedule.
5.  Tax/VAT invoice fields and legal invoice requirements in Egypt.
6.  Whether gross-profit reports include service labor revenue as a
    separate revenue category. Initial reports must clearly label what
    is included and must not claim net profit.
7.  Payment gateway and WhatsApp provider credentials/contracts.
8.  Final subscription amount and trial duration.
9.  Product condition semantics for Imported versus New.
