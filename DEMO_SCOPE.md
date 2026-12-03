# AutoTeil --- Demo Scope

**Document type:** Demo-only product scope\
**Status:** Ready for prototype implementation\
**Applies to:** The clickable sales/presentation demo only\
**Production source of truth:** `PRD.md`, `DESIGN.md`,
`ARCHITECTURE.md`, `DATABASE.md`, `TEST_PLAN.md`, and
`IMPLEMENTATION_PLAN.md`

> This document intentionally narrows the production specification to a
> convincing, polished demo. It does not replace or modify the
> production requirements.

## 1. Demo objective

Build a polished, navigable Flutter demo that the AutoTeil team can show
to service-center owners and spare-parts-store owners before the
production platform is ready.

The demo must communicate three things clearly:

1.  **For car owners:** AutoTeil helps them manage their cars, discover
    service centers and spare parts, and understand maintenance history
    and upcoming maintenance.
2.  **For service centers:** AutoTeil helps them manage customers,
    vehicles, services, invoices, stock, and business performance.
3.  **For spare-parts stores:** AutoTeil helps them manage products,
    stock, sales, and customer-facing product listings.

The demo is a product-experience prototype, not a production system. It
should look and behave convincingly during a guided presentation, while
clearly isolating all demo data and simulated operations from future
production functionality.

## 2. Demo principles

-   Build in the existing Flutter project if one exists. Do not create a
    second Flutter application or duplicate the repository.
-   Follow `DESIGN.md` for brand direction, layout, typography,
    components, colors, and localization.
-   Follow the product behavior in `PRD.md` except where this demo
    document explicitly narrows or simulates behavior.
-   Keep the code structured so mock repositories can later be replaced
    by real repositories without rewriting the UI.
-   Use realistic, clearly fictional seed data. Do not use real customer
    data, real phone numbers, real provider claims, or production
    credentials.
-   Every visible primary action in the demo must work locally or
    provide a clear simulated result. Do not leave dead buttons.
-   Do not build production infrastructure just to make the demo work.
-   The demo must be easy to reset to its original sample state.

## 3. Demo roles and entry

The demo should support these three presentation experiences:

1.  Car Owner
2.  Service Center
3.  Spare Parts Store

Provide a simple **Demo Role Selector** or demo sign-in screen that lets
the presenter enter each experience quickly. Use clearly labeled demo
accounts or one-tap demo entry. This is a demo-only shortcut and must
not be mistaken for the production authentication flow.

Do not build a full Admin website for this demo. Admin is out of the
initial sales-demo scope unless the existing project already has a
lightweight admin shell that can be reused with minimal effort.

Provide a visible but unobtrusive **Demo Mode** indicator in the app,
such as a small label in the profile/settings area. Do not put a large
distracting watermark on every screen.

## 4. Car-owner demo experience

### 4.1 Home dashboard

Show: - Selected vehicle summary with make, model, year, and current
mileage. - Number of registered vehicles. - Maintenance spending this
year and since joining, using fictional figures. - Upcoming maintenance
items with clear due/upcoming status. - Shortcuts to Garage, Service
Centers, Spare Parts, and Service History. - A notification indicator
with sample reminders.

### 4.2 Garage and vehicle details

Show: - A list of at least two fictional vehicles. - Vehicle detail page
with engine information, year, mileage, and plate placeholder. - Ability
to switch selected vehicle. - Ability to edit mileage locally. -
Add-vehicle form with basic validation. The newly added vehicle should
appear in the garage during the current demo session.

Use fictional vehicle details. Do not use a real registration plate.

### 4.3 Maintenance and service history

Show: - Chronological service history with date, mileage, provider,
item, and amount. - A simple maintenance tracker with at least three
items and statuses such as OK, Upcoming, and Due. - A manually added
historical service flow. - After saving a historical service, it appears
in the history and updates the relevant local summary. - Explain
visually that due dates/mileage are estimates.

### 4.4 Discover service centers

Show: - Search field and simple functional filters (for example, brand
and specialty). - A list of fictional service centers with name, rating,
supported makes, specialties, and area. - Service-center detail page
with contact information placeholder, opening hours, supported brands,
service list, and indicative sample prices. - A map-style preview or map
screen only if it can be implemented reliably without real API
credentials. Otherwise use a clean location/list presentation. Do not
fake live navigation or claim exact distances. - Contact action may open
a simulated contact sheet; it must not call real phone numbers.

### 4.5 Discover spare parts

Show: - Search and category/condition filters. - Product cards with
product name, brand, condition, indicative price, and compatible
vehicles. - Product detail page. - A comparison view showing the same
product available from multiple fictional stores at different prices. -
Store contact action opens a simulated contact sheet. - No cart,
checkout, order, delivery, or in-app purchase flow.

## 5. Service-center demo experience

The service-center demo should be the strongest business-facing
presentation path.

### 5.1 Dashboard

Show: - Sales/revenue for a selected demo period. - Invoice count. -
Customer count. - Low-stock alerts. - Recent invoices/activity. - A
small sales trend chart if it can be implemented cleanly. - Current
branch label and a branch selector only if multiple-branch UI is
included in the available time.

Label financial metrics accurately. Use **Gross Sales** and **Gross
Profit** only where the demo calculation supports them. Never label a
simple sales total as net profit.

### 5.2 Customers and vehicles

Show: - Searchable customer list with fictional entries. - Customer
detail with one or more vehicles and recent invoices. - A quick vehicle
intake form with customer, vehicle, and mileage. - A clear simulated
customer-consent state before showing protected service history. The
demo may show an approval dialog or approved sample state, but must not
imply that real secure authorization is implemented.

### 5.3 Services

Show: - Service catalog with service name, pricing type, and indicative
price. - Add/edit service locally if time allows. - Fixed and
variable-price examples. - No appointment calendar or booking
functionality.

### 5.4 Products and inventory

Show: - Searchable product inventory. - Product name,
manufacturer/brand, condition, purchase cost, selling price, quantity,
and low-stock status. - Add-product and edit-stock flows with local
validation. - Manual stock adjustment with a required reason. - Optional
product image placeholders or local assets. - No required
part-number/SKU field.

### 5.5 Create invoice --- key demo flow

This must be a fully clickable local simulation:

1.  Select an existing customer or enter a demo customer.
2.  Select a vehicle or choose no vehicle.
3.  Enter the current mileage when relevant.
4.  Add one or more service line items and/or spare-parts line items.
5.  Adjust quantities and supported line prices.
6.  Show a clear invoice summary and total.
7.  Confirm **Create Demo Invoice**.
8.  Show a success state and invoice detail/preview.
9.  Update local demo sales totals and invoice list.
10. Decrease local product stock for product lines.
11. If the invoice includes maintenance work and the selected
    customer/vehicle is linked in the demo data, add a corresponding
    local service-history entry.

All calculations must be deterministic and validated. Prevent negative
stock in the demo. Prevent accidental double-submission by disabling the
confirm action while saving.

The invoice is a simulated preview only. Do not claim that it is a
legally compliant Egyptian tax invoice or that a PDF has been officially
issued. A visual invoice preview is sufficient for the demo.

### 5.6 Reports

Show a small set of understandable demo reports: - Gross sales over
time. - Product sales / stock movement. - Top-selling products or most
frequent services. - Gross profit only if purchase cost data is
available and calculation is transparent.

Do not build full accounting, payroll, rent, utilities, tax filing, or
net-profit features.

## 6. Spare-parts-store demo experience

Show: - Store dashboard with sales, invoice count, product count, and
low-stock count. - Product inventory list and product details. -
Add/edit product flow. - Stock adjustment flow. - Sales invoice flow
using products only, reusing the invoice components where practical. -
Public storefront preview showing products, store details, and contact
action. - Product compatibility and condition labels. - No cart,
checkout, ordering, delivery, or payment processing.

## 7. Shared demo functionality

-   Arabic and English language toggle if the localization framework is
    already present; otherwise build the app structure so localization
    can be added without rewriting screens.
-   RTL and LTR layout support for the demo screens that are delivered.
-   Light and dark theme toggle if the existing theme system supports
    it. Light theme is the default; dark is fully supported.
-   Responsive behavior for supported phone sizes. Business dashboard
    layouts should adapt to wider screens if the current target includes
    tablet/web.
-   Search and filters should work against local demo data.
-   Navigation, tabs, dialogs, forms, and primary CTAs should be
    interactive.
-   Include loading/empty/error states where they materially affect the
    demo, but do not simulate long loading delays.
-   Add a **Reset Demo Data** action in a suitable demo/settings area.

## 8. Explicitly out of demo scope

Do not implement or connect: - Supabase or another production backend. -
Production database schema or migrations. - Real phone OTP,
email/password authentication, or account recovery. - Real user
registration or role/permission security. - Real customer consent
grants. - Payment gateway or subscription billing. - Real FCM push
notifications or scheduled reminders. - WhatsApp Business API. - Real
PDF generation, legal/tax invoicing, or email delivery. - Real Google
Maps API, geocoding, routing, or live distance calculations. -
Production offline caching/synchronization. - Real multi-branch data
isolation or subscription enforcement. - Admin panel and admin
workflows. - AI recommendations. - Barcode/SKU scanning. - Appointment
booking, cart, checkout, orders, or delivery. - Production analytics,
monitoring, backups, or security infrastructure.

If any of these already exist in the repository, do not delete them.
Keep them out of the demo flow unless they are stable and specifically
needed.

## 9. Demo data

Create a centralized, fictional seed-data source. Suggested data:

### Vehicles

-   BMW 320i, 2019, 2.0L, 68,450 km.
-   Hyundai Elantra, 2021, 1.6L, 42,100 km.

### Service centers

-   Apex German Auto --- fictional, New Cairo.
-   Nile Motor Works --- fictional, Nasr City.
-   Prime Garage --- fictional, Sheikh Zayed.

### Parts stores

-   AutoHub Parts --- fictional, Nasr City.
-   GearBox Spare Parts --- fictional, Faisal.
-   MotorLine Store --- fictional, 6th of October.

### Example products

-   Front brake pads --- brand: fictional/illustrative, condition: New.
-   Engine oil 5W-40 --- condition: New.
-   Oil filter --- condition: New.
-   Front suspension link --- condition: Imported.

### Example services

-   Periodic maintenance.
-   Brake inspection.
-   Brake pad replacement.
-   Engine oil and filter change.
-   Suspension inspection.

Use clearly illustrative EGP prices and figures, not actual market
quotations. Put all demo prices in one seed-data file so the owner can
adjust them easily before presentations. Mark the UI with wording such
as **Indicative demo price** wherever a price might be mistaken for a
live offer.

## 10. Demo quality bar

A demo is ready to present when: - It launches reliably on the agreed
target device/emulator. - The presenter can enter each of the three
roles quickly. - All primary navigation and CTAs work. - The main
customer flows work with local data. - The service-center invoice flow
works end-to-end and updates local stock/sales/history. - The
spare-parts-store product and stock flows work locally. - Search and
filters return sensible results. - No screen overflows on the agreed
phone size. - No broken images, obvious placeholder widgets, dead
buttons, or misleading production claims remain. - Demo data can be
reset. - The app can be presented without internet access, except for
optional assets that are already bundled locally.

## 11. Relationship to production requirements

The demo is a disposable presentation layer and local simulation.
Production requirements remain in the original project documents.

When moving from demo to production: - Preserve reusable design tokens,
widgets, navigation patterns, form validation, and presentation
components. - Replace mock repositories with real repositories behind
the same interfaces where appropriate. - Revisit authentication,
consent, authorization, invoice transactions, stock integrity,
subscriptions, notifications, and legal invoice requirements as
production work. - Do not treat local demo behavior as evidence that
backend security or data integrity is implemented. - Do not migrate
fictional demo data into production.
