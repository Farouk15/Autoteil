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
-   Brand colours follow the official palette in §2.2 (the blue
    reference palette is superseded). Until a brand mark asset is
    supplied, the text wordmark renders "Teil" in Racing Red.
-   Primary font direction: Inter for Latin text. Select a high-quality
    Arabic typeface with equivalent legibility and weights (for example,
    Noto Sans Arabic); verify Arabic numerals and mixed-direction
    strings.
-   Do not use mockup customer/business names or sample financial
    figures as real data.

### 2.2 Official brand palette

Identity: **German Racing × Premium Luxury**: engineering, premium
quality, trust and simplicity. It must not look like a racing game.

  Name              Value       Use
  ----------------- ----------- ------------------------------------------
  Graphite Black    `#111315`   Primary brand colour; dark canvas; light text
  Racing Red        `#D71920`   Primary accent (actions, active states)
  Hot Pink          `#FF2D8D`   Secondary accent; hot-pink gradient start
  Hot Pink Deep     `#D41475`   Hot-pink gradient end; text-safe pink
  Off White         `#F2F2F0`   Light-mode background (all screens)
  Dark Graphite     `#25292E`   Dark-mode cards, surfaces, navigation
  Metallic Silver   `#A7ADB4`   Borders, secondary elements, dark secondary text
  Success           `#16A36A`   Healthy, paid, in-stock
  Warning           `#E6A23C`   Warning, upcoming maintenance, low stock
  Error             `#D71920`   Critical/due/failed
  Info              `#3478C7`   Informational states

Usage rules: reserve Racing Red for primary actions, active/selected
states and important highlights, never ordinary descriptive text.
Charts and avatars use the neutral `emphasis` token (graphite in
light, silver in dark); feature icons use the vivid icon gradients of
§2.6. All values live only in
`lib/core/theme/app_colors.dart`.

Brand gradients (product-owner decisions, 2026-12-03): Black, Racing
Red and Hot Pink form the identity.

-   **Action gradient** Racing Red → Hot Pink Deep: enabled primary
    (filled) button fills and the "Teil" half of the wordmark (dark mode:
    `#FF5A5F` → Hot Pink). Destructive buttons stay solid error red;
    disabled buttons stay flat; selected segmented buttons stay solid red.
-   **Hot-pink gradient** Hot Pink → Hot Pink Deep: decorative, text-free
    accents only (welcome-hero eyebrow rule, stripe and road glow).
-   White on Hot Pink is only 3.5:1, so no text sits on `#FF2D8D`; white
    on Hot Pink Deep is 5.0:1.

Subtle glassmorphism (2026-12-03), applied through shared theme and
widgets only, no screen redesign:

-   Cards (`GlassCard`, a drop-in for `Card`, also inside `SurfaceCard`
    and `MetricCard`; fill/border/shadow from `CardTheme`): a
    translucent fill with a 25px backdrop blur (Gaussian sigma, logical
    px) clipped to the card shape, a hairline that fades from a 35% Hot
    Pink top-start corner into the neutral border, a 5% Hot Pink sheen on
    the same corner, and a soft elevation-3 shadow (`GlassBorder`).
    -   Dark: 30% Dark Graphite fill, 40% black shadow.
    -   Light (2026-12-03): the same glass adapted to a bright canvas:
        70% white fill (denser so cards stay distinct from Off White)
        and a 12% Hot Pink Deep shadow, so what shows through the card
        reads as a soft pink glow rather than grey.
-   `PageBody`, `FormPageBody` and the welcome page's role section sit on
    `GlassBackdrop`: a faint pink glow (top-end; light 10%, dark 14%)
    and red glow (bottom-start; light 6%, dark 7%) behind content so the
    translucency reads. Both glows mirror in RTL.
-   The welcome hero and its app bar follow the app theme: light canvas
    in light mode, Graphite Black in dark mode. Its headline warms into
    Hot Pink Deep (light) or Hot Pink (dark).
-   Selected chips use a pink `activeIndicator` tint. Navigation has no
    indicator pill: the selected icon shows in its vivid gradient (§2.6)
    with a bolder label, unselected ones in the neutral theme colour.
-   Blur uses `BackdropFilter.grouped` under one `BackdropGroup` per
    page (`GlassBackdrop`), so all cards on a page share a single
    backdrop read. Use `GlassCard`, never a bare `Card`, for new cards.
-   No other gradients, glows, neon effects or heavy shadows.

### 2.3 Light (default) and dark themes

  Token              Light       Dark
  ------------------ ----------- -----------
  `canvas`           `#F2F2F0`   `#111315`
  `surface`          `#FFFFFF`   `#25292E`
  `surfaceNested`    `#EBEBE8`   `#1B1E22`
  `border`           `#DCDEE0`   `#363B41`
  `textPrimary`      `#111315`   `#FFFFFF`
  `textSecondary`    `#5F6670`   `#A7ADB4`
  `accent` (fill)    `#D71920`   `#D71920`
  `accentForeground` `#D71920`   `#FF5A5F`
  `emphasis`         `#111315`   `#A7ADB4`
  `success`          `#0F7A4F`   `#16A36A`
  `warning`          `#9A5B0A`   `#E6A23C`
  `error`            `#D71920`   `#FF5A5F`
  `info`             `#3478C7`   `#5B9BE0`

Contrast adjustments (WCAG AA, 4.5:1 for text): brand Success/Warning
are too light on white (3.2:1 / 2.2:1), so light mode uses darker shades
of the same hues. Racing Red is 2.8:1 as text on Dark Graphite, so red
text/icons and error text in dark mode use `#FF5A5F`; red fills keep the
exact brand value (white on `#D71920` is 5.2:1).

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

### 2.5 Motion and micro-interactions

Added 2026-12-04, adapted from the UI Moments gallery's motion language.
Tokens live in `lib/core/motion/app_motion.dart`; reusable widgets in
`lib/core/motion/motion_widgets.dart`.

-   Durations: press 120 ms, short 240 ms (icons, badges, outlines,
    content swaps), medium 380 ms (tab switch, list entrance), long
    600 ms (odometer, progress fills). Stagger 40 ms per item, capped at
    8 items.
-   Curves: "spring", cubic-bezier(.3, 1.3, .5, 1), a single gentle
    overshoot for things that move or scale. "Ease",
    cubic-bezier(.16, 1, .3, 1), for fades and values. Numbers and
    progress never overshoot.
-   Tactile press: primary filled buttons scale to 0.96 and tappable cards
    to 0.98 while pressed, and spring back on release. Destructive buttons
    stay flat.
-   Navigation: switching bottom tabs fades the new page in with a 0.985
    to 1 scale, and every tab keeps its state. The selected nav icon pops
    in with the spring. Page routes keep the platform transitions.
-   Selection: a selected vehicle card fades in a 1.5 px Hot Pink
    gradient outline (#FF2D8D to #D41475, mirrored in RTL), and its
    "Selected" badge grows in.
-   Vehicle change: the brand logo swaps with a scale-and-fade and the
    name cross-fades.
-   Mileage rolls like an odometer when it changes (Home, vehicle
    detail). The first value shows without animation, and screen readers
    hear only the final value.
-   Maintenance reminders show a slim service-life bar: the share of the
    interval used, by distance or time, whichever is further along. It is
    coloured by status and fills on appear. It is visual only; the text
    carries the information.
-   Service history rows enter with a short staggered fade-and-lift.
-   Loading: shimmer skeletons for content still loading (brand logo).
    Loading-to-result changes cross-fade (map location line). The
    full-screen wait uses the wheel loader (§7).
-   Reduced motion: when the platform asks for it, every animation jumps
    to its end state, and loops (wheel, shimmer) stand still.
-   Not animated, on purpose: static text, form fields, financial values
    other than mileage. Nothing animates just because it can.

### 2.6 Iconography

Decided 2026-12-04; replaces Material Icons throughout the app.

-   Set: Phosphor Icons (MIT), from Iconify (prefix `ph`). Duotone is used
    for feature and status icons, Bold for small utility glyphs
    (chevrons, plus/minus, close, search, filters).
-   Bundled, not fetched: `tool/icons/generate_app_icons.dart` pulls only
    the icons listed there into `lib/core/icons/app_icons.g.dart`
    (`AppIcon` enum, about 70 icons). Rendered with `flutter_svg`. The
    Phosphor licence is registered on the app's licences page.
-   One widget: `AppIconView(AppIcon.x)` replaces `Icon`; no screen
    uses Material `Icons` directly. App bar back and close buttons use it
    through `actionIconTheme`.
-   Vivid feature icons: duotone in a diagonal gradient of their group,
    with the fill layer at 45%.
    -   Hot Pink (#FF2D8D to #D41475): home, vehicles, garage, mileage,
        dashboard, profile, notifications, edit.
    -   Blue: service centers, services, places and map, customers,
        search results, language.
    -   Orange: spare parts, inventory, stores, ratings, light mode.
    -   Purple: invoices, payments, savings, reports, settings, dark
        mode.
    -   Teal: service history, records, calling.
-   Mono icons take the given or surrounding colour: status icons
    (success, warning, error, info and similar) keep their status tone,
    so meaning never rides on decoration. Glyphs follow the text colour.
    Icons on filled pink buttons and FABs are white. Unselected
    navigation icons are neutral. Disabled (faded) contexts fall back to
    mono.
-   RTL: directional icons (chevron, back arrow, trend arrows, list view,
    help) mirror like their Material originals; all others keep their
    drawing.
-   Animated icons: the selected navigation icon pops in (§2.5). The
    home notifications bell swings once (0°, 18°, −15°, 11°, −7°, 3°, 0°
    over 760 ms) when unread items appear or their count grows. Nothing
    loops, and reduced motion turns both off.
-   No decoration around icons (decided 2026-12-04): icons sit directly
    on the existing background. No circles, plates, tinted tiles,
    avatars, indicator pills, outlined icon buttons, glows, halos or
    shadows. Icons keep their size and slot, so alignment doesn't
    change.
    -   The brand logo (or its monogram, in the text colour) sits on the
        card.
    -   Map pins are the service-center icon itself: vivid when idle,
        brand colour and larger when selected.
    -   Still allowed, because they carry information or are controls:
        status badges (pills around text), the unread-count dot, buttons
        and FABs, the map controls panel and the "you are here" dot.

## 3. Layout and components

-   Base horizontal mobile margin: approximately 16dp.
-   Standard card radius: 12--16dp.
-   Compact control radius: 8--12dp.
-   Primary buttons: full-width where appropriate, approximately
    46--48dp high.
-   Search controls: approximately 42--48dp high.
-   Use 8dp spacing increments where practical.
-   Use hairline borders and minimal shadows; gradients only as in §2.2.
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

Branded loading screen (2026-12-04): a full-screen wait (for example
app start-up once real data loads asynchronously) uses
`AutoTeilLoadingScreen`: the AutoTeil wordmark, a code-drawn alloy wheel
and tyre turning in a seamless loop (one turn per 1.4 s) over a soft Hot
Pink Deep (#D41475) glow, and the message "Getting your ride ready…" /
"نجهّز سيارتك…" in secondary text. The brake rotor, Hot Pink Deep
caliper and light reflection stay still while the wheel turns. The wheel
stays still when the platform requests reduced motion. Show it only
while real work is pending, never with an artificial delay; short or
inline waits keep a small progress indicator or skeleton.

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
slate cards `#1E293B`, blue accent `#2563EB` (colours superseded by the
official palette in §2.2; layout language still applies). - Inter typography,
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
