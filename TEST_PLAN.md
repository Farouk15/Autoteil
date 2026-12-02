# AutoTeil --- QA and Test Plan

**Purpose:** Define the minimum test coverage required before a
production release.\
**Rule:** A feature is not complete because its screen renders; the full
data, authorization, failure, and recovery behavior must work.

## 1. Test levels

1.  **Unit tests:** pure business rules, validation, calculations,
    reminder logic, formatting.
2.  **Widget tests:** screen rendering, interaction, validation,
    localization, theme, loading/empty/error states.
3.  **Integration tests:** Flutter repositories against staging
    services, authentication, database policies, storage, notifications.
4.  **End-to-end tests:** complete customer, business, admin, invoice,
    subscription, and consent flows.
5.  **Security tests:** RLS, role escalation, tenant isolation, secret
    exposure, authorization bypass, rate limits.
6.  **Performance tests:** search, dashboards, large histories, invoice
    finalization, concurrent stock operations.
7.  **Manual exploratory tests:** Arabic/RTL, varied devices, permission
    denial, network transitions, accessibility.

## 2. Test environments and data

-   Local and staging environments use synthetic data.
-   Create at least two customer accounts, two businesses, multiple
    branches, multiple warehouses, and read-only/editor admin users.
-   Include vehicles across multiple makes/models and products with
    specific and universal fitment.
-   Never copy production personal data into test environments.
-   Reset test data deterministically between automated runs.

## 3. Authentication and onboarding

-   Intro slides appear before auth.
-   Phone OTP valid, invalid, expired, reused, and rate-limited.
-   Email/password valid, wrong password, reset, duplicate account,
    malformed email.
-   Network interruption during OTP verification.
-   User cannot enter protected screens without authentication.
-   Role-specific routing works; a customer cannot open business/admin
    routes by editing a URL.
-   Sign-out clears protected local cache and tokens.

## 4. Vehicle and customer data

-   Register vehicle with all required fields.
-   Reject missing mileage, invalid year, negative mileage, malformed
    values.
-   Engine code remains optional.
-   Add multiple vehicles and switch selected vehicle.
-   Edit vehicle data and mileage.
-   Verify another customer cannot read or edit the vehicle by guessing
    its ID.
-   Manual historical service entry validates date/mileage/amount.
-   Service history sorts chronologically and handles same-day entries.
-   Spending totals match included records and clearly identify
    incomplete historical amounts.
-   Mixed Arabic/English names, license plates, and numeric strings
    render correctly.

## 5. Maintenance reminders

-   Mileage-only interval.
-   Time-only interval.
-   Combined mileage and time interval.
-   Mileage below/at/above due threshold.
-   Date before/at/after due date.
-   Missing/stale mileage.
-   Vehicle mileage updated backwards or with suspicious jumps.
-   Completed service resets/updates the relevant reminder correctly.
-   Duplicate scheduler runs do not create duplicate reminders or
    notifications.
-   Notification permission denied; token invalid; device token rotated.
-   Push failure does not lose the in-app notification record.

## 6. Discovery and public listings

-   Search centers by name, location, brand, specialty.
-   Map/list toggle and location permission denied.
-   No nearby results, slow network, malformed location data.
-   Only approved/active businesses appear publicly.
-   Business profile shows correct hours, services, prices, specialties,
    and branch.
-   Fixed and variable service prices are displayed distinctly.
-   Parts search uses selected vehicle compatibility.
-   Universal product behavior works.
-   Same product across multiple stores can be compared without merging
    store stock.
-   Filters by category, condition, brand, price, and location.
-   Inactive/rejected product listings are hidden.
-   Contact actions use the correct provider details.
-   No booking/cart/checkout UI or API is exposed in the initial
    release.

## 7. Customer consent and privacy

-   Center requests access to the correct vehicle.
-   Owner approves; center sees only allowed vehicle history.
-   Owner denies; center sees no protected history.
-   Request expires; access is denied.
-   Owner revokes grant; access stops immediately.
-   Center attempts to access another vehicle or another customer's
    record.
-   Center attempts access from another branch/business.
-   Customer is offline or unavailable; center cannot bypass approval.
-   Consent events are audit logged.
-   Verify authorization on backend/API, not only UI.

## 8. Business onboarding and subscriptions

-   Business registers as center/store.
-   Pending business is not publicly visible.
-   Admin approves/rejects/suspends business.
-   Trial begins and expires according to configuration.
-   Successful online payment activates subscription only after server
    verification.
-   Failed/cancelled payment does not activate.
-   Duplicate webhook does not duplicate payment or extend subscription
    twice.
-   Admin manual payment requires editor permission and is audited.
-   Expired subscription becomes read-only.
-   Branch subscriptions are independent.
-   One branch expiry does not silently disable another branch.
-   Business export is available before deletion.
-   Customer vehicle data survives provider subscription expiry.
-   Business deletion job respects approved retention and exclusions.

## 9. Inventory and purchases

-   Create/edit product with optional image and no part number.
-   Product compatibility supports make/model/variant/year and universal
    items.
-   New/Imported/Used labels display consistently.
-   Purchase invoice draft does not change stock.
-   Purchase finalization increases stock exactly once.
-   Duplicate finalization is idempotent.
-   Manual stock adjustment requires a reason.
-   Negative stock is rejected.
-   Multiple warehouses keep quantities separate.
-   Branch transfer is balanced: source decreases, destination
    increases.
-   Concurrent purchase/sale operations do not corrupt stock.
-   Low-stock alert threshold works.

## 10. Sales invoices and service history

-   Create invoice with service items only.
-   Create invoice with product items only.
-   Create mixed service + product invoice.
-   Validate quantity, unit price, discount, tax, and totals on server.
-   Product stock decreases exactly once on finalization.
-   Service-only lines do not affect inventory.
-   Insufficient stock blocks finalization with clear message.
-   Retry after network timeout does not create duplicate invoice.
-   Void/reversal behavior restores stock only through an audited
    reversal workflow.
-   Correct customer/vehicle/branch is associated.
-   Service history created only when authorization conditions are met.
-   PDF totals and line items match authoritative invoice.
-   WhatsApp delivery to non-account customer works and records status.
-   WhatsApp failure does not undo a finalized invoice.
-   No debt/credit workflow is accidentally introduced.

## 11. Branches, roles, and reporting

-   Branch A cannot read/write Branch B data through branch-scoped
    operations.
-   Branch selector changes the visible scope.
-   Branch-level sales and stock reports are correct.
-   Consolidated dashboard equals aggregation of authorized branch
    records.
-   Shared credentials behavior matches the agreed requirement.
-   Audit logs record business account actions; do not claim individual
    employee attribution.
-   Read-only admin cannot mutate any record.
-   Editor admin can perform only allowed actions.
-   Admin notification targeting individual and group users is correct.

## 12. Offline and synchronization

-   Cached customer vehicle/history data opens offline in read-only
    mode.
-   Cached business dashboard opens offline in read-only mode.
-   All write actions are disabled offline.
-   No offline write queue is created.
-   Stale data banner displays.
-   Cache is separated by user/business/branch.
-   Sign-out clears protected cache.
-   Reconnection refreshes server data without duplicate writes.
-   App handles intermittent connectivity without data corruption.

## 13. Localization, UI, and accessibility

-   Arabic RTL and English LTR across all roles.
-   Directional icons and back navigation behave correctly.
-   Long Arabic/English names do not overflow.
-   EGP, dates, mileage, quantities, invoice IDs format correctly.
-   Light and dark themes maintain contrast.
-   Small 360dp screen, standard phone, large phone, tablet, and desktop
    web layouts.
-   Text scaling and screen reader labels.
-   Loading, empty, error, offline, permission-denied, and success
    states for every feature.
-   Keyboard does not obscure form fields or primary actions.

## 14. Security and performance

-   RLS test matrix across customer/business/branch/admin roles.
-   Attempt IDOR using IDs from another account.
-   Attempt privilege escalation and unauthorized admin mutation.
-   Ensure no service-role key, gateway secret, or WhatsApp token exists
    in client bundle/repository.
-   OTP/auth endpoints are rate-limited.
-   Sensitive exports/PDFs require authorization and expire.
-   SQL injection and unsafe query construction checks.
-   Dependency vulnerability and secret scanning.
-   Load test search and paginated history.
-   Load test concurrent invoice finalization against limited stock.
-   Test backup restoration and document measured recovery time.
-   Monitor slow queries and API latency under target load.

## 15. Release gates

Do not launch until: - All critical/high-severity defects are closed or
formally accepted. - RLS/authorization tests pass. - Invoice and stock
transaction tests pass under concurrency. - Consent denial/revocation
tests pass. - Backup restore has been tested. - Payment webhook
idempotency is verified. - Arabic/English and light/dark UI checks
pass. - Store submission builds and release signing are verified. -
Monitoring, crash reporting, support contact, and rollback plan are
ready. - Product owner signs off on unresolved business rules,
particularly customer extra-car billing, consent UX, tax handling, and
business-data deletion scope.
