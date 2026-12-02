# AutoTeil --- Demo Implementation Guide

**Purpose:** Instructions for Claude Code to implement the demo
described in `DEMO_SCOPE.md`.\
**Mode:** Demo implementation only --- not production implementation.

## 1. Read these files first

Before editing code, read:

1.  `CLAUDE.md`
2.  `DEMO_SCOPE.md`
3.  `DEMO_IMPLEMENTATION.md`
4.  `PRD.md`
5.  `DESIGN.md`
6.  `ARCHITECTURE.md`
7.  `DATABASE.md`
8.  `TEST_PLAN.md`
9.  `IMPLEMENTATION_PLAN.md`

The production documents explain the long-term product. For this task,
`DEMO_SCOPE.md` is the authority for what must actually be built now. If
a production requirement is excluded by `DEMO_SCOPE.md`, do not
implement it for the demo.

## 2. Mandatory first response: inspect and plan

Do not immediately generate or rewrite the application.

First: - Inspect the repository tree, `pubspec.yaml`, existing app entry
point, current routes, current state-management approach, existing
assets, and current build status. - Identify whether this is a new
Flutter shell or an existing implementation. - Identify existing
reusable components and preserve them. - Report the proposed folder/file
changes. - Map each demo role and core flow to the screens that will be
implemented. - Identify any blocking issue before coding.

Then implement in small, testable slices. Do not ask the owner to repeat
requirements already documented in the project files.

## 3. Demo-only architecture

Use a lightweight local architecture. Do not add production
infrastructure.

Recommended boundaries:

-   **Presentation:** screens, reusable widgets, navigation, theme,
    localization.
-   **Demo domain models:** typed models for vehicles, customers,
    businesses, products, services, invoices, invoice line items,
    maintenance records, and reminders.
-   **Demo repositories:** interfaces or simple repository classes that
    expose local data and local actions.
-   **Demo seed data:** one centralized source of fictional sample data.
-   **Demo state:** a predictable state-management solution consistent
    with the existing repository. If no solution exists, use the
    simplest maintainable option; do not introduce a large dependency
    solely for a small demo.

Suggested folder layout (adapt to the existing project rather than
forcing a rewrite):

``` text
lib/
  app/
    app.dart
    router/
    demo_mode.dart
  core/
    theme/
    localization/
    widgets/
  demo/
    data/
      demo_seed_data.dart
      demo_repository.dart
    models/
      demo_vehicle.dart
      demo_customer.dart
      demo_business.dart
      demo_product.dart
      demo_service.dart
      demo_invoice.dart
      demo_maintenance_record.dart
    state/
  features/
    demo_entry/
    customer/
      home/
      garage/
      maintenance/
      centers/
      parts/
      history/
    business/
      dashboard/
      customers/
      services/
      inventory/
      invoices/
      reports/
    parts_store/
      dashboard/
      storefront/
      inventory/
      invoices/
```

Do not create all these files mechanically if the existing project has a
better consistent structure. Prefer feature-first organization and small
focused files.

## 4. Mock data and state rules

-   All sample data must be fictional and centralized.
-   Never scatter sample prices, names, quantities, or metrics as
    unexplained magic values throughout widgets.
-   Keep demo values editable in the seed-data layer.
-   Use local in-memory state for the initial demo unless persistence
    across app restarts is essential to the presentation.
-   If local persistence is added, label it demo-only and provide a
    reliable reset.
-   Reset Demo Data must restore the exact initial fixture state.
-   Do not connect to a real backend or external service.
-   Do not use production customer data, API keys, passwords, OTPs, or
    secrets.
-   Do not claim simulated operations were sent to real people or saved
    to a real server.

Use the same repository boundary for UI reads and writes. This makes
later replacement with production data sources easier.

## 5. Navigation and role experience

Create a simple demo entry screen with three clear choices: - Car Owner
Demo - Service Center Demo - Spare Parts Store Demo

Entering a role should open that role's home/dashboard. Provide a way to
return to the demo role selector without signing out of a real account
(there is no real account in this demo).

The role selector is a demo shortcut, not production authentication.
Label it accordingly.

Use role-specific navigation: - Customer: Home, Centers, Parts,
History/Garage, Profile (adapt to the best mobile navigation). - Service
Center: Dashboard, Customers, Services, Inventory, Invoices, Reports. -
Parts Store: Dashboard, Products/Inventory, Invoices, Storefront,
Reports.

Do not make a single overloaded screen containing every role's features.

## 6. Priority order

Implement in this order. Do not start the next priority until the
current one builds and the main interaction works.

### Priority 0 --- Project baseline

-   Confirm app builds.
-   Preserve current code and dependencies.
-   Establish theme tokens from `DESIGN.md`.
-   Establish responsive layout, reusable components, and route
    structure.
-   Make the demo role selector launch each role.

**Exit gate:** app launches and all three role home screens can be
opened.

### Priority 1 --- Service-center sales story

This is the most important presentation path for selling the concept to
service-center owners.

Implement: 1. Service-center dashboard with realistic demo KPIs and
recent activity. 2. Customer list and customer/vehicle detail. 3.
Service catalog. 4. Product inventory with stock status. 5. Create
invoice flow with mixed service and product line items. 6. Invoice
preview and success state. 7. Local stock deduction, sales metric
update, invoice-list update, and linked vehicle service-history update
where applicable. 8. Basic reports.

**Exit gate:** presenter can create one mixed invoice from start to
finish and see the related local data update correctly.

### Priority 2 --- Customer story

Implement: 1. Customer home dashboard. 2. Garage with multiple vehicles
and selected-vehicle switching. 3. Vehicle details and mileage edit. 4.
Maintenance tracker and service-history timeline. 5. Service-center
discovery and detail. 6. Spare-parts discovery, product detail, store
comparison, and contact simulation. 7. Manual historical service entry.

**Exit gate:** presenter can demonstrate a car's maintenance status,
find a center, compare a part, and add a historical service.

### Priority 3 --- Spare-parts-store story

Implement: 1. Store dashboard. 2. Product list and product detail. 3.
Add/edit product. 4. Stock adjustment. 5. Product-only invoice flow
reusing shared invoice components. 6. Storefront preview.

**Exit gate:** presenter can add a product, adjust stock, and create a
demo sale.

### Priority 4 --- Presentation polish

-   Complete Arabic/English labels for delivered screens.
-   Verify RTL and LTR.
-   Verify dark theme; add light theme toggle if feasible without
    destabilizing the demo.
-   Improve empty, validation, success, and error states.
-   Check responsive layouts and keyboard behavior.
-   Add demo data reset.
-   Remove dead buttons and debug UI.
-   Confirm demo mode is clearly identifiable.

**Exit gate:** all core demo flows work reliably and the app is ready
for a guided presentation.

## 7. Invoice simulation requirements

The invoice flow is a core demo interaction. Implement it with local
state only.

-   Support service items and product items in one invoice for a service
    center.
-   Support product-only invoices for a parts store.
-   Validate quantity and price.
-   Calculate line totals and invoice total in one testable domain
    function, not inside UI widgets.
-   Product line items reduce stock only when the demo invoice is
    confirmed.
-   Do not allow stock to fall below zero.
-   Prevent duplicate confirmation taps.
-   Save the invoice in the local demo repository.
-   Update local dashboard totals from the saved invoice rather than
    hardcoding a changed KPI.
-   For a linked vehicle and eligible service line, append a local
    maintenance record.
-   If the user cancels before confirmation, do not change stock, sales,
    or history.
-   Provide a clear success screen and a readable invoice preview.
-   Label the invoice as **Demo Invoice --- Not a Tax Invoice**.

## 8. UI and visual implementation rules

Use `DESIGN.md` as the visual guide: - Main dark background:
`#101827`. - Surface: `#1E293B`. - Nested surface: `#162032`. - Primary
blue: `#2563EB`. - Main text: `#F8FAFC`. - Secondary text: `#94A3B8`. -
Success: `#22C55E`. - Warning: `#F59E0B`. - Error: `#EF4444`. - Subtle
border: `#334155`.

Use centralized theme tokens; do not repeat hex values throughout
widgets.

Typography: - Inter for Latin. - Noto Sans Arabic or another verified
Arabic font. - Tabular figures for prices, mileage, and quantities where
supported.

Layout: - Mobile-first for customer and business flows. - Use responsive
constraints for wider screens. - Keep common spacing, card radius, and
button heights consistent with `DESIGN.md`. - Use accessible contrast
and touch targets. - Do not copy German-only sample content from the
design reference. - Do not add booking, cart, or checkout controls.

If the repository's existing design has deliberate differences from the
reference, report them and preserve good existing work rather than
replacing everything without approval.

## 9. Functional quality requirements

Every visible primary control must have a meaningful action: -
Navigation changes screen. - Search filters the displayed local list. -
Filters change results. - Forms validate input and save local changes. -
Add/remove invoice line items update the summary. - Confirm invoice
updates the local repository exactly once. - Cancel leaves data
unchanged. - Role switching returns to the role selector. - Reset
restores the initial seed data.

Do not use placeholder `onPressed: () {}` handlers for visible actions.
If a feature is intentionally non-functional in the demo, make it
visibly disabled and explain why.

## 10. Testing and verification

Add tests for the important demo logic: - Invoice line total and invoice
total calculations. - Mixed service/product invoice behavior. - Stock
deduction on confirmation. - No stock deduction on cancellation. -
Negative stock prevention. - Duplicate invoice confirmation
prevention. - Dashboard metrics derived from invoices. - Historical
service addition. - Vehicle mileage update. - Search/filter behavior
where practical. - Demo reset restores original seed data.

After each slice: - Run `dart format`. - Run `flutter analyze`. - Run
relevant tests. - Run the app/build for the target device when
available. - Fix errors introduced by the current work before
proceeding.

Never claim a command passed unless it was actually run successfully. If
the local environment cannot run Flutter or a target build, report that
clearly.

## 11. Strict non-goals and safety rails

For this demo, do not: - Add Supabase, Firebase backend services,
Paymob, WhatsApp API, Google Maps API, or real push notifications. - Add
real authentication, OTP, subscriptions, or payment processing. - Add
production migrations, RLS policies, or backend security claims. - Add
bookings, appointment scheduling, cart, checkout, ordering, or
delivery. - Add customer extra-car billing. - Add individual employee
accounts or PINs. - Add real admin panel. - Build full accounting or
calculate net profit. - Build offline write/sync queues. - Add AI
maintenance recommendations. - Overwrite or delete production
documentation. - Refactor unrelated parts of the existing app. -
Generate a huge number of screens before establishing a working
navigation shell.

If Claude believes one of these is essential, stop and explain why
instead of silently expanding scope.

## 12. Final report required from Claude

At the end of the demo implementation, report: 1. Screens and flows
completed for each role. 2. Exact files created/modified. 3. Which
interactions are real local simulations versus static display. 4.
Commands run and their actual results. 5. Known bugs, limitations, and
unfinished screens. 6. How to launch the demo. 7. How to reset demo
data. 8. What must be replaced or rebuilt for production.

Do not describe the demo as production-ready.
