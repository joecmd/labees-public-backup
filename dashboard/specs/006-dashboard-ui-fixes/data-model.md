# Phase 1 Data Model: Dashboard UI & Functional Fixes

This is a brownfield feature; most entities already exist as `@JsonSerializable` models. This document records the **new** models/fields, the **modified** request payloads, and the **Cubit state triads** to add. No entity is removed.

## Conventions (Constitution V, IX)

- Data models: `@JsonSerializable`, most-specific types, enums (with `@JsonValue`) for finite sets, `DateTime` for dates, `bool` for flags.
- Cubit states: `@freezed` sealed unions; every async op = `[action]Loading / [action]Success(data) / [action]Error({required String message})`.
- Enums live only in `core/helpers/constants.dart`.

---

## 1. Enums (core/helpers/constants.dart)

- **UserRole** (existing) — reused for create-user `role`. Confirm variants `admin`, `customer`, `brandOwner` exist with `@JsonValue('admin'|'customer'|'brand_owner')`. `brandOwner` is the only vendor identity (Principle V). No `vendor` variant.
- **Gender** (existing) — reused for customer details gender edit and create-user.
- **IssueStatus / IssueType** (verify/add) — for Process Returns filters (`status`, `type` query values, e.g. `return_request`). Add as enums with `@JsonValue` if currently strings.

## 2. New / modified request models (data/)

| Model | Location | Change | Fields |
|-------|----------|--------|--------|
| `CreateUserRequestModel` | `users/data/models/` | NEW | `fullName, email, password, confirmPassword, phoneNumber, gender (Gender), dob (String/DateTime), role (UserRole)` → for `POST /admin/users` (admin & customer) |
| `BrandCreateRequestModel` | `users/data/models/` | MODIFY usage | populate `categoryIds` from selected main categories (currently hardcoded `const []`) |
| `UpdateBrandRequestModel` | `store/data/models/` | EXTEND if needed | ensure `categoryIds` (assigned main categories) supported for store-section add/remove via `PUT /brands/:brandId` |
| `UpdateCustomerRequestModel` | `users/data/models/` | NEW/extend | editable customer fields incl. `gender` → `PUT /admin/customers/:customerId` |
| `UpdateBrandOwnerRequestModel` | `users/data/models/` | NEW/extend | `fullName, phoneNumber` → `PUT /admin/brand-owners/:brandOwnerId` |
| `CreateProductRequestModel` | `products/data/models/` | MODIFY | add/restore `collection` (main category id) above `category` (subcategory id); category options depend on chosen collection |

## 3. Response models (mostly existing — verify mapping, no structural drift)

- `sales_chart_model.dart` (admin & vendor) — ensure it exposes **real** series values (not pre-normalized 0–100) for relative-scale chart (R2).
- `vendor_revenue_chart_model.dart` — feed vendor performance graph (FR-021).
- `brand_category_model.dart` / categories `category_model.dart` — main categories (level 0) and subcategories (children) for sections & product collection→category.
- `issue_list_item_model.dart`, `vendor_issue_list_item_model.dart`, `issue_detail_model.dart` — Process Returns cards/detail must bind these (FR-010).
- `customer_detail_model.dart`, `brand_owner_detail_model.dart` — details screens (incl. `gender`).
- `profile_user_model.dart` — signed-in user name for dashboard greeting + sidebar (FR-041, FR-049).
- `product_list_item_model.dart` — vendor products table & reviews product list; carries stock status for "Out of stock" (FR-026).

## 4. Cubit state triads to add (presentation/cubits, @freezed)

| Cubit | New concern → variants |
|-------|------------------------|
| `users_cubit` | `createUser` (admin/customer): `createUserLoading/Success/Error`; `saveCustomer`: triad; `saveVendor`: triad; (reuse existing `createVendorWithBrand`) |
| `users_cubit` | server-side search for customer order history & vendor products tables (update query + refresh paging) |
| `returns_cubit` | bind list+detail to API; `search`/`filter` updates that refresh the returns list; vendor uses `GET /brands/:brandId/issues` |
| `store_cubit` | `loadSections` (brand main categories), `addSection` (assign main category) triad, `loadSectionProducts` triad |
| `products_cubit` | server-side search/filter for vendor products screen; collection→category dependent loading; create/update product feedback |
| `reviews_cubit` | products-list concern (AppTable + search) separate from reviews-list concern (paginated) |
| `orders_cubit` | vendor update-status + reject triads (mirror admin) |
| `profile_cubit` | (no new data) — address section commented out, not removed |

All new variants follow `buildWhen`/`listenWhen` filtering; controllers/paging controllers disposed in `close()`.

## 5. Key entities & relationships (recap from spec)

- **User** (Admin | Customer | Vendor=`brandOwner`) — name/contact/gender/role; drives greeting, sidebar, details, creation.
- **Brand (Store)** — owns assigned **Main Categories** (= store sections), products, store-profile fields.
- **Main Category (level 0)** — selectable as store section and as product **Collection**; parent of **Category (subcategory)**.
- **Product** — belongs to brand; classified by collection + category; has stock status (out-of-stock flag) and reviews.
- **Order** — has updatable state; reachable from customer order history and order details.
- **Return/Issue** — `status` + `type`; bound to Process Returns cards/detail; vendor-scoped via brand issues endpoint.
- **Review** — per-product, paginated.
- **Performance/Sales series** — real time-series values feeding charts with relative Y scale.

## 6. Validation rules (from requirements)

- Create forms: required fields validated before Cubit call; password == confirmPassword; email/phone via `app_regex.dart`.
- Section selection: chosen sections must be valid platform main categories (level 0).
- Product: category (subcategory) selectable only after a collection (main category) is chosen.
- Search: empty query restores full (server) list; no-results shows localized empty state.
- Save: server failure shows error and preserves edited values.
