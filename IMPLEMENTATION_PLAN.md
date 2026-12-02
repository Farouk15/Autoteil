# AutoTeil --- Implementation Plan

**Objective:** Build a production-ready product in controlled, testable
increments.\
**Rule:** Do not attempt to generate the entire application in one
Claude Code prompt.

## Phase 0 --- Repository and project foundation

-   Inspect repository and existing work.
-   Create Flutter app structure and environment configuration.
-   Configure formatting, linting, CI, flavors
    (local/staging/production), and secret handling.
-   Add theme tokens, typography, localization framework, RTL/LTR,
    light/dark theme.
-   Establish navigation and error-handling conventions.
-   Deliverable: app boots reliably on supported Android/iOS targets and
    web admin shell builds.

**Exit gate:** clean format/analyze/build; no secrets committed; CI
runs.

## Phase 1 --- Backend foundation and identity

-   Provision staging backend and database.
-   Create initial migrations for profiles, businesses, memberships,
    admin roles, branches, and warehouses.
-   Implement phone OTP and email/password authentication.
-   Implement role-aware route guards.
-   Define and test RLS policies before building data-heavy screens.
-   Build onboarding and account-type flows.
-   Deliverable: secure authenticated shells for customer, business, and
    admin.

**Exit gate:** auth tests pass; role escalation and cross-tenant access
tests fail safely.

## Phase 2 --- Vehicle catalog and customer garage

-   Build makes/models/variants catalog management.
-   Implement vehicle registration, edit, mileage update, multiple
    vehicles.
-   Build garage and vehicle detail screens.
-   Implement manual historical service records.
-   Build service-history timeline and spending calculations.
-   Deliverable: owner can manage vehicles and see accurate history.

**Exit gate:** data ownership and history calculations tested;
Arabic/English layouts pass.

## Phase 3 --- Customer maintenance experience

-   Build maintenance item model and provider-configured intervals.
-   Implement date/mileage reminder calculations.
-   Implement reminder scheduler and notification persistence.
-   Integrate FCM and notification inbox.
-   Implement offline read-only cache for vehicle/history data.
-   Deliverable: reliable maintenance tracker and reminders.

**Exit gate:** duplicate reminder tests, stale mileage handling, offline
write-block tests pass.

## Phase 4 --- Business onboarding and public profiles

-   Build center/store registration and approval states.
-   Build branches and public business profiles.
-   Implement service center services, specialties, brands, hours, and
    prices.
-   Build service-center search, map/list, and details.
-   Build product catalog and compatibility mapping.
-   Build spare-parts search, filters, store comparison, and contact
    actions.
-   Deliverable: approved businesses and listings are discoverable.

**Exit gate:** only approved listings appear; no booking/cart/checkout
flows exist.

## Phase 5 --- Business operations foundation

-   Build business dashboard with branch selector.
-   Build customer/vehicle intake.
-   Build services module for service centers.
-   Build products, warehouses, stock levels, low-stock alerts.
-   Build supplier and purchase invoices.
-   Implement stock movement ledger and manual adjustments.
-   Deliverable: business can maintain accurate products and stock.

**Exit gate:** purchase finalization, adjustments, branch/warehouse
separation, and audit tests pass.

## Phase 6 --- Sales invoices and service history integration

-   Build invoice draft and line-item editor.
-   Support combined services and spare parts.
-   Implement server-side invoice calculation and atomic finalization.
-   Add idempotency and stock concurrency protection.
-   Implement customer consent request/approval and scoped grants.
-   Generate PDF invoices.
-   Integrate in-app invoice delivery and WhatsApp PDF delivery for
    non-account customers.
-   Deliverable: invoice-to-stock-to-service-history flow works
    end-to-end.

**Exit gate:** invoice concurrency, duplicate retry, consent
denial/revocation, PDF consistency, and WhatsApp failure tests pass.

## Phase 7 --- Branch reporting and subscriptions

-   Implement independent branch subscriptions and configurable
    plan/pricing.
-   Add trial, online payment gateway, verified webhooks, and admin
    manual payment.
-   Implement expiry/read-only state and grace-period warnings.
-   Build branch reports and consolidated owner dashboard.
-   Implement business exports.
-   Deliverable: subscription and reporting lifecycle works.

**Exit gate:** branch isolation, payment idempotency, export and
retention tests pass. Do not activate customer extra-car billing until
clarified.

## Phase 8 --- Admin web dashboard

-   Build admin shell and read-only/editor role behavior.
-   Build user/business approval management.
-   Build vehicle/catalog/category management.
-   Build review moderation, subscriptions/payments, notification
    targeting, and audit log.
-   Deliverable: platform can be operated without direct database edits.

**Exit gate:** admin permissions tested; all high-impact actions
audited.

## Phase 9 --- Hardening and launch preparation

-   Complete full QA plan.
-   Perform security review and RLS penetration checks.
-   Test backup restore and disaster recovery.
-   Load test search, dashboard, and invoice flows.
-   Verify Arabic/English, RTL/LTR, light/dark, accessibility, and
    device sizes.
-   Complete app store builds, signing, privacy disclosures, and
    operational support process.
-   Configure monitoring, alerting, analytics, and rollback.
-   Deliverable: release candidate approved by product owner.

## Claude Code task protocol

For each phase, use a separate prompt/task: 1. State the phase and exact
scope. 2. Ask Claude to inspect current code and documents first. 3. Ask
for a plan and files expected to change. 4. Approve the plan before
implementation. 5. Implement only the agreed slice. 6. Run tests and
report results. 7. Review diff before moving to the next slice.

Do not ask Claude to build all phases in one prompt. Build vertical
slices that can be run and tested continuously.
