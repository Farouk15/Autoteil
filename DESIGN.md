# AutoTeil --- UI/UX Design Specification

**Status:** Production design direction\
**Reference:** `autoteil_design_specification.md` supplied by the
product owner\
**Priority:** This file adapts the visual reference to the confirmed
product requirements. Functional scope in `PRD.md` overrides mockup-only
elements.

## 1. Design direction

AutoTeil should feel like a premium, trustworthy automotive product:
dark navy surfaces, restrained electric-blue actions, clear status
colors, compact data cards, and readable typography. The supplied design
reference is the visual starting point, not a strict screen inventory.
Its German-only examples, booking buttons, cart, and checkout-like
elements are not part of the initial product.

The design system must support: - Arabic and English. - RTL and LTR
layouts. - Light and dark themes. - Customer, service-center,
spare-parts-store, and admin experiences. - Small phones through
tablets/web widths. - Accessible contrast, scalable text, and clear
empty/error/loading states.

## 2. Brand and visual tokens

### 2.1 Brand

-   Product name: **AutoTeil** (reference file uses "Autoteil";
    normalize UI capitalization to AutoTeil unless brand owner decides
    otherwise).
-   Preserve the geometric blue "A" brand mark from the supplied
    reference if the original asset is available.
-   Primary font direction: Inter for Latin text. Select a high-quality
    Arabic typeface with equivalent legibility and weights (for example,
    Noto Sans Arabic); verify Arabic numerals and mixed-direction
    strings.
-   Do not use mockup customer/business names or sample financial
    figures as real data.

### 2.2 Dark palette (reference-derived)

  Token                 Value       Use
  --------------------- ----------- --------------------------------------
  `bg.primary`          `#101827`   Main dark canvas
  `bg.surface`          `#1E293B`   Cards, navigation, panels
  `bg.surface.nested`   `#162032`   Nested card areas
  `accent.primary`      `#2563EB`   Main actions, active state, map pins
  `text.primary`        `#F8FAFC`   Main text
  `text.secondary`      `#94A3B8`   Secondary text
  `semantic.success`    `#22C55E`   Healthy, paid, in-stock
  `semantic.warning`    `#F59E0B`   Warning, low stock, ratings
  `semantic.error`      `#EF4444`   Critical/due/failed
  `border.subtle`       `#334155`   Card/input borders
  `bg.product.image`    `#FFFFFF`   Product image backing

### 2.3 Light theme

Create a deliberate light counterpart rather than simply inverting
colors. Use a near-white neutral canvas, white elevated surfaces, dark
readable text, subtle neutral borders, and retain blue as the primary
accent. Semantic colors must meet contrast requirements in both themes.
Exact light-theme hex values may be finalized by design implementation
but must be centralized as tokens.

### 2.4 Typography

-   Latin: Inter.
-   Arabic: Noto Sans Arabic or another tested Arabic UI font.
-   Use tabular numerals for currency, mileage, quantities, dates, and
    invoice numbers.
-   Maintain a clear scale: display metrics, screen titles, section
    headings, body, metadata, captions.
-   Avoid tiny text; important operational values must remain readable
    on 360dp devices.
-   Format currency consistently as EGP and support Arabic-localized
    formatting.

## 3. Layout and components

-   Base horizontal mobile margin: approximately 16dp.
-   Standard card radius: 12--16dp.
-   Compact control radius: 8--12dp.
-   Primary buttons: full-width where appropriate, approximately
    46--48dp high.
-   Search controls: approximately 42--48dp high.
-   Use 8dp spacing increments where practical.
-   Use hairline borders and minimal shadows; avoid excessive gradients.
-   Respect safe areas, keyboard insets, and scrolling.
-   Use responsive constraints on web/tablet rather than stretching
    phone layouts across desktop.

Reusable components: - AutoTeil app bar with brand, contextual back
action, notifications. - Customer bottom navigation. - Business
navigation rail/sidebar for larger screens and suitable mobile
navigation for narrow widths. - Search field, filter chips, vehicle
selector, vehicle summary card. - Status badge, metric card, list row,
product card, provider card. - Empty state, skeleton/loading state,
retryable error state, offline/read-only banner. - Confirmation dialogs
for destructive or financially significant actions. - Form field with
validation/error/helper text. - Invoice line item and totals panel. -
Branch selector and consolidated/branch-scope indicator.

## 4. Customer screens

### 4.1 Onboarding and authentication

-   Intro slides explain vehicle records, maintenance reminders,
    provider discovery, and parts comparison.
-   Login/register supports phone + OTP and email + password.
-   Clearly indicate account type and provide a secure path for business
    registration.
-   No guest mode.

### 4.2 Customer home

-   Greeting and notification access.
-   Selected vehicle summary and vehicle switcher.
-   Current mileage and last-updated date.
-   Maintenance due/upcoming summary.
-   Maintenance spending since joining and this year.
-   Shortcuts to garage/history, centers, parts.
-   No fake booking or cart shortcuts.

### 4.3 Garage and vehicle profile

-   Vehicle list and add-vehicle flow.
-   Vehicle identity, mileage editor, engine details, plate.
-   Maintenance timeline and spending summary.
-   Manual historical-service entry.
-   Clear provenance labels: "Added by you" versus "Recorded by service
    center".

### 4.4 Maintenance tracker

-   Timeline/list grouped by maintenance item.
-   Last service date/mileage, configured interval, next expected
    date/mileage.
-   Status states: OK, upcoming, due, overdue, unknown.
-   Explain estimated status and stale mileage.
-   No AI recommendation claims.

### 4.5 Service-center discovery

-   Search and filters, map/list toggle.
-   Cards show center name, rating, distance if location permission
    granted, brands/specialties, and key services.
-   Detail page shows location, hours, contact, specialties, supported
    makes, services and prices, reviews.
-   CTA is contact/directions, not booking.

### 4.6 Spare-parts discovery

-   Vehicle-aware compatibility filter.
-   Search, category and filter controls.
-   Product detail with compatible fitment, condition, price, store
    availability, and comparisons.
-   Store contact CTA.
-   No cart, checkout, or order flow.

### 4.7 Profile, notifications, settings

-   Personal details, vehicles, language, theme, notification
    preferences, privacy/consent history, support links, sign out.
-   Notification list supports read/unread state.

## 5. Business screens

Service centers and parts stores share the same design language and
application shell. The dashboard modules are enabled according to
business type.

### 5.1 Business onboarding

-   Business type, legal/contact details as required, branch location,
    business profile, owner contact.
-   Verification/pending-approval state.
-   Subscription/trial status.
-   Do not publish before admin approval.

### 5.2 Business dashboard

-   Branch selector and clear current scope.
-   KPIs: sales/revenue, invoice count, customers, low-stock alerts,
    recent activity.
-   Date-range filters.
-   Consolidated dashboard aggregates all branches; branch dashboard is
    isolated.
-   Label gross sales and gross profit precisely. Do not label gross
    profit as net profit.

### 5.3 Customers and vehicles

-   Search/create customer and vehicle.
-   Record odometer at intake.
-   Request customer authorization before accessing protected service
    history.
-   Show consent state and expiry.

### 5.4 Services (service centers)

-   Service catalog, fixed/variable price designation, active/inactive
    state.
-   Public profile preview.
-   No appointment calendar or booking management.

### 5.5 Products and inventory

-   Product list, stock quantity, purchase cost, selling price,
    condition, category, compatibility.
-   Optional image.
-   Low-stock state and manual stock adjustment with reason.
-   Warehouse selector within branch.
-   No required SKU/barcode.

### 5.6 Purchases and invoices

-   Supplier purchase invoice entry; finalization increases stock.
-   Sales invoice can combine services and products.
-   Preview, validation, finalization, PDF view/share.
-   WhatsApp send action for non-account customers.
-   Invoice must show branch, invoice number, date, customer/vehicle
    where provided, items, quantities, prices, totals, and payment
    status.

### 5.7 Reports and branches

-   Branch-level inventory/sales/invoice reports.
-   Consolidated owner reports with clear branch breakdown.
-   Branch switch must never accidentally edit another branch.
-   Separate branch subscription status.

### 5.8 Storefront profile

-   Public business profile and product listings.
-   Product compatibility and condition.
-   Customer contact actions.
-   No order management in initial release.

## 6. Admin website

-   Desktop-first responsive web dashboard, with usable tablet layout.
-   Sidebar navigation, searchable data tables, filters, detail panels,
    confirmation dialogs.
-   Modules: overview, users, businesses/approvals, branches,
    vehicles/catalog, products/categories, reviews,
    subscriptions/payments, notifications, audit log.
-   Two admin modes: read-only and editor.
-   Do not include bookings module.
-   Complaints are handled outside the product for now.

## 7. Interaction and state design

Every screen must define: - Initial loading state. - Empty state with a
useful next action. - Validation state. - Network/API failure with
retry. - Permission-denied state. - Offline read-only state where
applicable. - Success feedback after completed operations. -
Destructive-action confirmation. - Disabled state and reason for
unavailable actions.

Avoid optimistic UI for invoice finalization, payments, inventory
changes, consent, and other high-impact actions unless rollback is
guaranteed. Show server-confirmed results.

## 8. Accessibility and localization

-   Full RTL layout support, including navigation, icons with
    directional meaning, tables, and forms.
-   Mixed Arabic/English product names, license plates, phone numbers,
    and invoice IDs must render correctly.
-   All interactive controls have accessible labels and adequate touch
    targets.
-   Support dynamic text scaling without clipping.
-   Do not communicate status by color alone.
-   Dates, numbers, currency, and units use locale-aware formatting.
-   Verify screen-reader order and focus behavior.

## 9. Visual reference adaptation

The supplied design reference contains: - Dark navy canvas `#101827`,
slate cards `#1E293B`, blue accent `#2563EB`. - Inter typography,
compact rounded cards, clear KPI hierarchy. - Customer
home/garage/maintenance/service-center/parts concepts. - Provider
dashboard/inventory/invoice concepts.

Keep the visual language, but replace or remove mockup-only elements: -
Remove appointment booking. - Remove cart and checkout. - Expand the
original 6 customer screens to cover all required customer workflows. -
Expand the 3 provider screens to include purchases, customers, services,
branches, reports, and store-specific modules. - Support all car
makes/models, not German vehicles only. - Add Arabic/English and
light/dark modes. - Build a separate admin web experience. - Replace
mock values and sample names with live data or clearly marked demo
fixtures.
