# AutoTeil --- Software Architecture

**Status:** Proposed baseline for production implementation\
**Client:** Flutter mobile + Flutter Web admin\
**Backend recommendation:** Supabase (PostgreSQL, Auth, Storage, Edge
Functions)\
**Important:** Verify provider pricing, regional availability, and
operational requirements before production commitment. Keep
infrastructure replaceable.

## 1. Architecture goals

-   Secure multi-role application with customer-owned vehicle data.
-   Branch isolation and consolidated reporting.
-   Transaction-safe invoicing and inventory.
-   Reliable notifications, PDF invoices, payment processing, and
    exports.
-   Read-only offline cache.
-   Maintainable Flutter codebase and testable domain logic.
-   Scale initially for approximately 100 businesses and 10,000
    car-owner accounts, while avoiding unnecessary coupling.

## 2. High-level system

``` text
Flutter Customer / Business Apps          Flutter Web Admin
              |                                  |
              +------------- HTTPS --------------+
                               |
                    Authenticated API layer
                               |
            Supabase Auth + PostgreSQL + Storage
                               |
             Edge Functions / server-side services
       +-----------+------------+----------+-----------+
       |           |            |          |           |
   FCM Push    WhatsApp API  Paymob API  Maps API   PDF/Export
```

All trusted business rules must execute server-side or in database
transactions. Flutter clients must not be trusted to calculate final
invoice totals, authorize access, or update stock independently.

## 3. Recommended stack

  -----------------------------------------------------------------------
  Layer                   Recommendation          Notes
  ----------------------- ----------------------- -----------------------
  Mobile apps             Flutter / Dart          Customer and business
                                                  experiences, shared
                                                  design system

  Admin                   Flutter Web             Separate admin
                                                  application/route and
                                                  deployment

  State management        Riverpod                Keep UI, application
                                                  logic, and data access
                                                  separated

  Navigation              GoRouter                Role-aware route guards

  Backend                 Supabase                Managed PostgreSQL,
                                                  Auth, Storage, Edge
                                                  Functions

  Database                PostgreSQL              Relational data,
                                                  transactions,
                                                  constraints, RLS

  Authentication          Supabase Auth           Phone OTP and
                                                  email/password; verify
                                                  Egypt SMS delivery and
                                                  costs

  File storage            Supabase Storage        Product images, invoice
                                                  PDFs, exports; private
                                                  buckets by default

  Push                    Firebase Cloud          Device registration,
                          Messaging               notification delivery

  Maps                    Google Maps or approved Key restrictions, usage
                          alternative             quotas, location
                                                  permission

  WhatsApp                WhatsApp Business Cloud Send invoice PDF to
                          API/provider            non-account customers;
                                                  template/consent rules
                                                  apply

  Payments                Paymob or another       Server-side payment
                          approved Egyptian       verification and
                          gateway                 webhook idempotency

  Local cache             SQLite via Drift or     Encrypted/protected,
                          equivalent              read-only offline
                                                  access

  Monitoring              Crash/error             Avoid sensitive data in
                          monitoring + structured logs
                          server logs             

  CI/CD                   GitHub Actions          Format, analyze, tests,
                                                  build checks,
                                                  deployment approvals
  -----------------------------------------------------------------------

The exact package versions must be selected at implementation time and
pinned. Do not blindly use unmaintained packages.

## 4. Flutter project structure

Use a feature-first structure with clear boundaries:

``` text
lib/
  app/
    app.dart
    router/
    bootstrap/
  core/
    config/
    errors/
    network/
    security/
    localization/
    theme/
    widgets/
    offline/
  features/
    auth/
    onboarding/
    customer/
      home/
      vehicles/
      maintenance/
      centers/
      parts/
      reviews/
      notifications/
      profile/
    business/
      onboarding/
      dashboard/
      branches/
      customers/
      services/
      products/
      inventory/
      purchases/
      invoices/
      reports/
      profile/
    admin/
      dashboard/
      users/
      businesses/
      catalog/
      reviews/
      subscriptions/
      notifications/
      audit/
  data/
    repositories/
    datasources/
    models/
```

Domain/application logic should not live inside widgets. Use repository
interfaces and typed models. Centralize API error mapping and
validation.

## 5. Backend boundaries

-   Auth identifies the user; profile/business membership records define
    their application roles.
-   PostgreSQL stores normalized business data and vehicle/service
    records.
-   RLS enforces tenant, branch, and customer-privacy boundaries.
-   Edge Functions or secure server-side endpoints perform privileged
    operations such as invoice finalization, payment verification, PDF
    generation, exports, and WhatsApp dispatch.
-   Never expose service-role keys or payment secrets in the Flutter
    application.
-   Storage access uses authenticated, short-lived signed URLs where
    appropriate.
-   External integrations must be behind adapter/service interfaces so
    vendors can be replaced.

## 6. Critical server-side workflows

### 6.1 Invoice finalization

1.  Client submits invoice draft ID and idempotency key.
2.  Server verifies actor, business membership, branch access,
    subscription state, and invoice draft state.
3.  Server re-reads authoritative prices, quantities, discounts, and tax
    configuration.
4.  In a single database transaction: lock affected stock rows; verify
    available stock; calculate totals; finalize invoice; create invoice
    line snapshots; decrement stock; write inventory movements; create
    applicable service record only if authorization is valid; write
    audit event.
5.  Return the finalized invoice and authoritative totals.
6.  Repeated request with same idempotency key returns the same result;
    it must not create another invoice or decrement stock twice.

If a line item represents a service without stock, it must not affect
product inventory. Handle mixed service/product invoices correctly.

### 6.2 Purchase invoice finalization

-   Validate supplier, branch, warehouse, products, quantities, purchase
    costs.
-   Atomically finalize purchase and increase stock.
-   Record inventory movement and audit event.
-   Idempotent finalization.

### 6.3 Customer consent for service-history access

Recommended simplest secure baseline: - Business requests access for a
specific customer vehicle and purpose. - Customer receives an in-app
approval request. - Approval grants narrowly scoped, time-limited
access. - Access is checked server-side on every relevant request. -
Customer can revoke access. - Denied, expired, or unavailable approval
means no access. - Never use a reusable shared password or allow
business to bypass consent. This is the recommended design pending
explicit product-owner confirmation.

### 6.4 Payment confirmation

-   Create payment intent/order server-side.
-   Redirect/open gateway flow as required.
-   Verify webhook signature and payment status server-side.
-   Use idempotency and unique gateway transaction references.
-   Activate/extend subscription only after verified success.
-   Admin manual payment action requires editor role, reference, amount,
    date, and audit record.

### 6.5 Notifications

-   Store notification event and delivery intent.
-   Send FCM asynchronously.
-   Track delivery attempts/status where available.
-   Do not rely on push as the only record; notification inbox is
    persisted in the backend.
-   Reminder scheduler computes due events and prevents duplicates.

### 6.6 WhatsApp invoice delivery

-   Generate PDF server-side from finalized invoice.
-   Send only to the phone number supplied/confirmed for that customer.
-   Apply WhatsApp Business policy, template, opt-in, and provider
    requirements.
-   Store delivery status and error, not sensitive message contents
    unnecessarily.
-   Do not send maintenance reminders through WhatsApp unless separately
    approved.

## 7. Multi-tenancy and branch isolation

-   Every business-owned record must include the owning business ID and,
    where applicable, branch ID and warehouse ID.
-   A user must never access another business's data by changing a
    client-supplied ID.
-   Branch staff/owner access is currently shared-credential per
    requirement; all authorized users share the same business-level
    access. This limits human-level audit attribution.
-   Branch-level reports query only the selected branch.
-   Consolidated reports aggregate permitted branches for the business
    owner.
-   Each branch subscription is tracked separately.
-   Avoid using client-side filters as security.

## 8. Offline strategy

-   Cache only data required for read-only viewing.
-   Separate cache by authenticated account and business/branch context.
-   Use encrypted storage or platform-protected keys.
-   No create/update/delete operations while offline.
-   Disable high-impact actions and show an offline banner.
-   Do not queue writes for later synchronization.
-   Clear or cryptographically invalidate local cache on
    sign-out/account switch.
-   Define cache TTL and stale-data labels.

## 9. Security baseline

-   Enforce RLS and server-side authorization.
-   Validate all input on server.
-   Use secure password/OTP handling and rate limiting.
-   Restrict CORS, storage buckets, API keys, and external service
    credentials.
-   Use least-privilege admin roles.
-   Audit sensitive events: consent grants/revokes, invoice
    finalization/void, stock adjustment, purchase finalization,
    subscription changes, admin edits, exports.
-   Do not log passwords, OTPs, auth tokens, full payment credentials,
    or unnecessary customer PII.
-   Use secure device storage for refresh/session tokens.
-   Protect PDFs and exports with access checks and expiring links.
-   Conduct dependency and secret scanning in CI.

## 10. Reliability, backups, and operations

-   Configure automated database backups and point-in-time recovery if
    supported by the selected plan.
-   Define RPO/RTO before launch and test restoration.
-   Monitor API errors, database load, slow queries, edge-function
    failures, notification delivery, payment webhooks, and storage
    growth.
-   Add alerting for repeated payment webhook failures and invoice/stock
    transaction errors.
-   Maintain staging and production environments with separate
    credentials and data.
-   Never use production customer data in development fixtures.
-   Keep migrations version-controlled and reversible where practical.

## 11. Environments and release

-   `local`: developer environment with synthetic data.
-   `staging`: production-like integration testing.
-   `production`: live users and businesses.
-   Use environment-specific secrets and API keys.
-   CI checks: formatting, static analysis, unit/widget/integration
    tests, migration validation, security checks, and build.
-   Release through tagged versions and a documented rollback procedure.
-   Feature flags may be used for unfinished modules, but do not expose
    incomplete flows as working features.

## 12. Scalability and performance

-   Add indexes for frequent lookups: user ID, business ID, branch ID,
    vehicle ID, invoice date/number, product category, compatibility
    relations, and location queries.
-   Use pagination for lists and server-side filtering/sorting.
-   Avoid downloading full inventory/history for dashboard summaries.
-   Use database views/materialized summaries only when measurements
    justify them.
-   Use PostGIS/geospatial indexes if nearby-center queries require it.
-   Cache public catalog data carefully; invalidate on admin/provider
    edits.
-   Load-test invoice finalization, search, and branch reports before
    launch.

## 13. Open technical decisions

-   Confirm Supabase region, plan, backup/PITR availability, and total
    cost against the EGP 10,000/month infrastructure cap.
-   Confirm SMS OTP delivery/cost in Egypt.
-   Confirm payment provider contract and webhook behavior.
-   Confirm WhatsApp Business provider and template requirements.
-   Confirm maps provider, usage budget, and key restrictions.
-   Confirm encryption approach for local SQLite cache.
-   Confirm legal retention requirements for invoices and customer data.
