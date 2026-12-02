# Claude Code Instructions --- AutoTeil

You are implementing AutoTeil, a production-oriented Flutter application
and admin web dashboard. Read all project documents before changing
code.

## 1. Source-of-truth order

1.  `PRD.md` --- product behavior and scope.
2.  `DATABASE.md` --- data model and integrity constraints.
3.  `ARCHITECTURE.md` --- technical boundaries and implementation
    approach.
4.  `DESIGN.md` --- visual and interaction requirements.
5.  `TEST_PLAN.md` --- quality and release requirements.
6.  `IMPLEMENTATION_PLAN.md` --- phased delivery sequence.

If documents conflict, stop and report the conflict. Do not silently
choose a behavior.

## 2. Non-negotiable product constraints

-   Initial geography is Cairo and Giza; vehicle catalog must support
    all common makes/models in Egypt.
-   No guest mode.
-   No appointment booking.
-   No customer cart, checkout, spare-parts ordering, or delivery in the
    initial release.
-   No sales/booking commission.
-   Customer vehicle history is private; provider access requires
    customer approval.
-   Offline access is read-only. Never queue offline writes.
-   Branch data is isolated; consolidated reporting is a separate
    aggregate view.
-   Business subscription pricing is configurable and not hardcoded.
-   Do not implement customer extra-car billing until product owner
    confirms who pays and the subscription model.
-   Current employee login requirement is shared credentials and same
    permissions. Do not invent individual employee accounts or PIN
    workflows. Document audit limitations.
-   Do not delete customer-owned vehicle data when a business
    subscription expires.
-   Do not claim net profit when only sales/product costs are included.
-   Do not add features because they appear in the visual reference if
    PRD excludes them.

## 3. Workflow before coding

1.  Inspect the repository, current branch, file tree, existing code,
    and current build state.
2.  Read every project document.
3.  Summarize the current state and propose a small implementation plan
    for the requested task.
4.  Identify ambiguities, security implications, and affected modules.
5.  Do not rewrite working modules unnecessarily.
6.  Implement in small, reviewable increments.
7.  Run formatter, static analysis, relevant tests, and build checks
    after each increment.
8.  Report exact files changed, commands run, results, remaining risks,
    and next step.

## 4. Coding standards

-   Use current stable Flutter/Dart compatible versions and pin
    dependencies.
-   Follow feature-first architecture and keep widgets
    presentation-focused.
-   Use typed models, repository abstractions, centralized error
    handling, and reusable design tokens.
-   Avoid giant files, duplicated business logic, magic numbers, and
    hidden global state.
-   Validate inputs on both client and server.
-   Never trust client-side totals, stock values, roles, subscription
    status, or consent state.
-   Use database transactions for invoices, purchases, stock, and
    payments.
-   Use idempotency for retryable financial/stock operations.
-   Keep secrets out of source code, logs, and client bundles.
-   Add tests with each feature; do not postpone all testing to the end.
-   Use migrations for schema changes; do not edit production schema
    manually.
-   Do not use fake data in production flows. Demo fixtures must be
    clearly isolated.

## 5. UI rules

-   Follow `DESIGN.md` and support Arabic/English, RTL/LTR, light/dark.
-   Every screen must include loading, empty, error, and
    permission/offline states as applicable.
-   Make all controls functional; no decorative buttons that appear
    actionable.
-   Use accessible labels, proper touch targets, and responsive layouts.
-   Avoid overflow on 360dp mobile width.
-   Do not use mockup names, ratings, prices, or financial figures as
    real data.
-   No booking or cart controls.

## 6. Security rules

-   Enforce authorization at backend/database level.
-   Apply RLS policies and test them with multiple accounts and
    branches.
-   Business data must be tenant- and branch-scoped.
-   Customer history access must validate an active grant on every
    request.
-   Do not expose Supabase service-role key or third-party secrets to
    Flutter.
-   Protect local cache and clear it on sign-out/account switch.
-   Audit important operations without storing secrets or unnecessary
    PII.

## 7. Git and change safety

-   Do not delete or overwrite existing user work without inspecting it.
-   Do not force-push, rewrite history, or reset user changes unless
    explicitly instructed.
-   Make focused commits only if asked.
-   Before changing dependencies or architecture, explain why and assess
    impact.
-   Never claim a test/build passed unless you actually ran it and saw
    success.

## 8. Definition of done

A task is complete only when: - Acceptance criteria are met. - Relevant
automated tests pass. - Static analysis and formatting pass. - No known
critical security/privacy issue remains. - UI states and localization
are covered. - Database migrations and rollback considerations are
included where relevant. - The final response lists files changed,
behavior delivered, checks run, and unresolved issues.

## 9. When uncertain

Do not guess silently. Search the project documents and code first. If
the decision is product-critical or security-sensitive, ask the owner.
For low-risk implementation details, choose the simplest maintainable
option and document the decision.
