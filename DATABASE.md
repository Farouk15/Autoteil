# AutoTeil --- Database Design

**Database:** PostgreSQL\
**Backend baseline:** Supabase\
**Status:** Logical schema proposal; convert into reviewed SQL
migrations before implementation.

## 1. Modeling rules

-   Use UUID primary keys.
-   Use `created_at` and `updated_at` timestamps on mutable entities.
-   Use `numeric(12,2)` for monetary amounts; never use floating-point
    for money.
-   Store currency explicitly or standardize the initial deployment to
    EGP with a currency field for future-proofing.
-   Store timestamps in UTC; display in the user's selected
    locale/timezone.
-   Use foreign keys, check constraints, unique constraints, and
    transactions.
-   Keep invoice line item snapshots so later product/service edits do
    not rewrite historical invoices.
-   Use soft deletion/status fields where audit or retention requires
    it.
-   Never expose sequential database IDs as authorization tokens.

## 2. Identity and access

### `profiles`

-   `id UUID PK` --- matches auth user ID.
-   `full_name`
-   `phone`
-   `email`
-   `preferred_language` (`ar`, `en`)
-   `preferred_theme` (`light`, `dark`, `system`)
-   `status` (`active`, `suspended`, `pending_deletion`)
-   timestamps.

### `businesses`

-   `id UUID PK`
-   `business_type` (`service_center`, `parts_store`)
-   `legal_name`, `display_name`, `description`
-   `phone`, `email`, `website`
-   `approval_status` (`pending`, `approved`, `rejected`, `suspended`)
-   `subscription_status` (derived/maintained from subscriptions)
-   `created_by`
-   timestamps.

### `business_memberships`

-   `id UUID PK`
-   `business_id FK`
-   `user_id FK`
-   `membership_status`
-   `access_scope` (business-level; current shared-credential model
    means no individual staff identities are provisioned by the app)
-   unique `(business_id, user_id)`.

**Important:** Product owner requires all employees to use the same
login credentials. The app therefore cannot attribute actions to
individual employees. Do not create fake employee identities. Recommend
migrating to individual accounts before scaling.

### `admin_roles`

-   `user_id PK/FK`
-   `role` (`read_only`, `editor`)
-   active status and audit metadata.

## 3. Branches and warehouses

### `branches`

-   `id UUID PK`
-   `business_id FK`
-   `name`
-   `address`
-   `latitude`, `longitude`
-   `phone`, `opening_hours_json`
-   `status`
-   timestamps.

### `warehouses`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `name`
-   `status`
-   timestamps.

Every operational record must be scoped to a branch; stock records also
reference a warehouse. A business-level consolidated query may aggregate
branch records but must not merge them.

## 4. Vehicle catalog and customer vehicles

### `vehicle_makes`

-   `id UUID PK`
-   `name`, `normalized_name`
-   `is_active`, `sort_order`.

### `vehicle_models`

-   `id UUID PK`
-   `make_id FK`
-   `name`, `generation` nullable
-   `year_from`, `year_to` nullable
-   `is_active`.

### `vehicle_variants`

-   `id UUID PK`
-   `model_id FK`
-   `engine_displacement` nullable
-   `engine_code` nullable
-   `fuel_type` nullable
-   `transmission` nullable
-   `year_from`, `year_to` nullable.

### `customer_vehicles`

-   `id UUID PK`
-   `owner_user_id FK profiles`
-   `make_id`, `model_id`, `variant_id` nullable FKs
-   `model_year`
-   `engine_displacement`
-   `engine_code` nullable
-   `current_mileage` (non-negative integer)
-   `license_plate` (encrypted or otherwise protected where appropriate)
-   `mileage_updated_at`
-   `status`
-   timestamps.

A vehicle belongs to one customer owner. Do not allow a provider to
reassign ownership.

## 5. Maintenance catalog and records

### `maintenance_items`

-   `id UUID PK`
-   `name`, `category`
-   `description`
-   `default_interval_km` nullable
-   `default_interval_days` nullable
-   `is_active`.

### `maintenance_records`

-   `id UUID PK`
-   `vehicle_id FK`
-   `owner_user_id FK`
-   `business_id FK nullable`
-   `branch_id FK nullable`
-   `invoice_id FK nullable`
-   `performed_at`
-   `odometer_km`
-   `record_source` (`customer_manual`, `business_invoice`,
    `admin_import`)
-   `notes`
-   `authorization_id FK nullable`
-   `created_by`
-   timestamps.

### `maintenance_record_items`

-   `id UUID PK`
-   `maintenance_record_id FK`
-   `maintenance_item_id FK nullable`
-   `item_name_snapshot`
-   `item_type` (`service`, `part`, `other`)
-   `quantity`
-   `amount`
-   `currency`
-   `next_interval_km` nullable
-   `next_interval_days` nullable
-   `next_due_mileage` nullable
-   `next_due_date` nullable.

### `maintenance_reminders`

-   `id UUID PK`
-   `vehicle_id FK`
-   `owner_user_id FK`
-   `maintenance_item_id FK nullable`
-   `based_on_km` nullable
-   `based_on_date` nullable
-   `status` (`upcoming`, `due`, `overdue`, `dismissed`, `completed`)
-   `last_notified_at` nullable
-   `dedupe_key` unique
-   timestamps.

Reminder calculation must handle mileage-only, time-only, and combined
schedules. A reminder must not be duplicated for the same due event.

## 6. Customer authorization

### `vehicle_access_requests`

-   `id UUID PK`
-   `vehicle_id FK`
-   `owner_user_id FK`
-   `business_id FK`
-   `branch_id FK`
-   `requested_by_user_id FK`
-   `purpose`
-   `status` (`pending`, `approved`, `denied`, `expired`, `revoked`)
-   `requested_at`
-   `expires_at`
-   `approved_at` nullable
-   `revoked_at` nullable
-   timestamps.

### `vehicle_access_grants`

-   `id UUID PK`
-   `request_id FK`
-   `vehicle_id FK`
-   `business_id FK`
-   `branch_id FK`
-   `scope` (initially read-only maintenance history for the specific
    vehicle)
-   `expires_at`
-   `revoked_at` nullable.

Recommended implementation: one-time in-app approval with a limited
scope and expiry. This is a design recommendation, pending owner
confirmation. No access if consent is missing, expired, or revoked.

## 7. Service centers and service catalog

### `business_services`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK nullable` (null means shared across business;
    branch-specific price/availability may be modeled separately)
-   `name`, `description`
-   `pricing_type` (`fixed`, `variable`, `optional`)
-   `fixed_price` nullable
-   `is_active`
-   timestamps.

### `business_vehicle_coverage`

-   `business_id FK`
-   `branch_id FK nullable`
-   `make_id FK`
-   optional model/variant scope
-   composite primary key.

### `business_specialties`

-   `business_id FK`
-   `specialty_id FK`
-   composite primary key.

### `specialties`

-   `id UUID PK`
-   `name`, `is_active`.

## 8. Products, compatibility, and categories

### `product_categories`

-   `id UUID PK`
-   `parent_id FK nullable`
-   `name`
-   `is_active`, `sort_order`.

### `products`

-   `id UUID PK`
-   `business_id FK`
-   `name`
-   `brand_manufacturer`
-   `category_id FK`
-   `condition_label` (`new`, `imported`, `used`)
-   `description`
-   `image_path` nullable
-   `is_active`
-   timestamps.

### `product_compatibility`

-   `id UUID PK`
-   `product_id FK`
-   `make_id FK`
-   `model_id FK nullable`
-   `variant_id FK nullable`
-   `year_from`, `year_to` nullable
-   `fitment_notes` nullable.

### `branch_product_stock`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `warehouse_id FK`
-   `product_id FK`
-   `quantity_on_hand` (non-negative)
-   `purchase_cost`
-   `selling_price`
-   `low_stock_threshold`
-   unique `(warehouse_id, product_id)`.

Do not require part number/SKU. A universal product can have no
compatibility rows or use an explicit universal-fitment flag if needed.
Define that behavior consistently in application logic.

## 9. Suppliers, purchases, and stock movements

### `suppliers`

-   `id UUID PK`
-   `business_id FK`
-   `name`, `phone`, `email`, `notes`
-   `status`.

### `purchase_invoices`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `warehouse_id FK`
-   `supplier_id FK nullable`
-   `invoice_number`
-   `status` (`draft`, `finalized`, `cancelled`)
-   `invoice_date`
-   `subtotal`, `discount`, `tax`, `total`
-   `idempotency_key`
-   `created_by`
-   timestamps.

### `purchase_invoice_items`

-   `id UUID PK`
-   `purchase_invoice_id FK`
-   `product_id FK`
-   `quantity`
-   `unit_cost`
-   `line_total`
-   product/name snapshot fields as needed.

### `inventory_movements`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `warehouse_id FK`
-   `product_id FK`
-   `movement_type` (`purchase_in`, `sale_out`, `manual_adjustment`,
    `branch_transfer_in`, `branch_transfer_out`, `reversal`)
-   `quantity_delta`
-   `reference_type`, `reference_id`
-   `reason` nullable
-   `created_by`
-   timestamps.

All stock changes must create a movement row. Manual adjustments require
a reason.

## 10. Sales invoices

### `sales_invoices`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `invoice_number`
-   `customer_user_id FK nullable`
-   `customer_name_snapshot`
-   `customer_phone_snapshot`
-   `vehicle_id FK nullable`
-   `vehicle_mileage_snapshot` nullable
-   `invoice_date`
-   `status` (`draft`, `finalized`, `voided`)
-   `payment_status` (`unpaid`, `paid`, `partially_paid` only if partial
    payment is later enabled; current product should use paid/unpaid)
-   `subtotal`, `discount`, `tax`, `total`
-   `currency`
-   `idempotency_key`
-   `pdf_path` nullable
-   `created_by`
-   timestamps.

### `sales_invoice_items`

-   `id UUID PK`
-   `invoice_id FK`
-   `item_type` (`service`, `product`, `other`)
-   `product_id FK nullable`
-   `service_id FK nullable`
-   `description_snapshot`
-   `quantity`
-   `unit_price`
-   `unit_cost_snapshot` nullable
-   `line_total`
-   `warehouse_id FK nullable` for product stock deduction.

Finalization must atomically validate stock, save immutable line
snapshots, deduct product stock, record inventory movements, and create
authorized maintenance history records.

## 11. Reviews and public discovery

### `business_reviews`

-   `id UUID PK`
-   `business_id FK`
-   `customer_user_id FK`
-   `rating` check 1--5
-   `review_text`
-   `status` (`pending`, `published`, `hidden`, `rejected`)
-   `moderated_by` nullable
-   timestamps.

### `business_locations` / branch location

Use branch address and coordinates as the primary searchable location.
Add geospatial indexing (PostGIS) if enabled.

## 12. Subscription and payments

### `subscription_plans`

-   `id UUID PK`
-   `name`
-   `features_json`
-   `trial_days`
-   `is_active`
-   no hardcoded price in application logic.

### `subscriptions`

-   `id UUID PK`
-   `business_id FK`
-   `branch_id FK`
-   `plan_id FK`
-   `status` (`trial`, `active`, `past_due`, `expired`, `read_only`,
    `pending_deletion`)
-   `started_at`, `trial_ends_at`, `current_period_ends_at`
-   `grace_period_ends_at`
-   `deleted_at` nullable.

### `subscription_prices`

-   `id UUID PK`
-   `plan_id FK`
-   `amount`
-   `currency`
-   `effective_from`, `effective_to`
-   configurable price history.

### `subscription_payments`

-   `id UUID PK`
-   `subscription_id FK`
-   `amount`, `currency`
-   `provider` nullable
-   `provider_reference` nullable unique
-   `status` (`pending`, `succeeded`, `failed`, `refunded`,
    `manual_recorded`)
-   `paid_at`
-   `recorded_by_admin_id` nullable
-   `idempotency_key`
-   timestamps.

Additional-car pricing remains unresolved. Do not create active customer
billing until approved.

## 13. Notifications and audit

### `user_devices`

-   `id UUID PK`
-   `user_id FK`
-   `fcm_token`
-   `platform`
-   `last_seen_at`
-   unique token.

### `notifications`

-   `id UUID PK`
-   `recipient_user_id FK`
-   `type`
-   `title`, `body`
-   `payload_json`
-   `read_at` nullable
-   `created_at`.

### `notification_deliveries`

-   `id UUID PK`
-   `notification_id FK`
-   `channel` (`push`, `whatsapp`)
-   `status`
-   `provider_reference`
-   `attempt_count`
-   `last_error` sanitized
-   timestamps.

### `audit_logs`

-   `id UUID PK`
-   `actor_user_id FK nullable`
-   `business_id FK nullable`
-   `branch_id FK nullable`
-   `action`
-   `entity_type`, `entity_id`
-   `metadata_json` (no secrets or unnecessary PII)
-   `created_at`.

## 14. Exports and data lifecycle

### `data_exports`

-   `id UUID PK`
-   `business_id FK`
-   `requested_by`
-   `format` (`csv`, `xlsx`, `pdf`)
-   `status`
-   `file_path`
-   `expires_at`
-   timestamps.

Before business data deletion after the 3-month post-expiry period: -
Notify the business and provide export opportunity. - Confirm the exact
data categories subject to deletion. - Preserve customer-owned vehicle
history and any legally required invoice records. - Apply
retention/deletion policies approved by legal and product owner. -
Record deletion job outcome in audit logs.

## 15. RLS and constraints checklist

-   Customers can read/update only their own profile and vehicles.
-   Customers can read their own service records and consent history.
-   Businesses can access only their business/branch data.
-   A business can read a customer's protected vehicle history only
    through a valid grant.
-   Admin read-only role cannot mutate; editor role can mutate permitted
    entities.
-   Public users can read only approved business profiles and active
    public listings; authenticated customer requirement remains in force
    for the actual app.
-   Invoice totals and stock mutations are server-controlled.
-   Prevent negative stock unless a future approved policy explicitly
    allows it.
-   Unique invoice number per business/branch.
-   Unique idempotency key per relevant operation.
-   Enforce branch/business consistency with constraints or transaction
    validation.
-   Test RLS using multiple users, businesses, branches, and customers
    before production.
