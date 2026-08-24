# Feature Specification: Vendor API Integration

**Feature Branch**: `004-vendor-api-integration`  
**Created**: 2026-06-16  
**Updated**: 2026-06-19  
**Status**: Draft — Amended with Admin Features (Vendor+Brand Creation, Product Wiring, Categories)  
**Input**: User description: "looking at the following files: 1. report/used/api-review-report-v2.0.md 2. report/used/mobile-dashboard-api-contracts v4.0.md — this is the contract that will be the source for the data that will be added to the vendor part of the app. I want to implement the apis from the contract and use the already made ui with the rules in the constitution."

---

## Clarifications

### Session 2026-06-16

- Q: How does the UI determine which order/issue status transitions to present? → A: Hardcode the valid state machine in Flutter (orders: `pending → preparing → out_for_delivery`; issues: `submitted → under_review → resolved/rejected`). No `allowedTransitions[]` field is needed in the response models.
- Q: Where is `brandId` held during the session after the initial `GET /brands/me` fetch? → A: A GetIt-registered `BrandService` singleton fetches `GET /brands/me` once on first vendor screen load and caches the result in memory for the session. All vendor Cubits inject `BrandService` rather than fetching independently.
- Q: How are multiple product images uploaded? → A: All selected images are uploaded concurrently via `POST /uploads/images`; their URLs are collected after all uploads resolve, then included in the product create/update payload.
- Q: What happens when one or more concurrent image uploads fail? → A: Retry each failed upload once. If the retry still fails, silently drop that image from the selection (remove it from the displayed image list) and proceed with the remaining successfully uploaded URLs. No error notification is shown for dropped images — the product save continues with whatever images succeeded.
- Q: Is the post-004 migration of 003 screens (AppDialogs → AppNotifications) in scope for this branch? → A: Yes — included as the final phase of 004's tasks.md, completed before the PR is raised.
- Q: What happens when one or more concurrent image uploads fail? → A: Retry each failed upload once. If the retry still fails, silently drop that image from the selection and proceed with the remaining successfully uploaded URLs — no error notification, product save continues.
- Q: What happens if `BrandService`'s `GET /brands/me` call fails on first vendor screen load? → A: Show `ErrorRetryWidget` on the first vendor screen that triggered the load; the retry callback re-invokes `BrandService.init()`.

### Session 2026-06-19

- Q: Does `GET /api/v1/categories` return all categories (main + sub) in a flat list, or are sub-categories fetched via a separate nested endpoint? → A: Flat list — `GET /api/v1/categories` returns all categories (main and sub) in one paginated response; the client distinguishes main from sub by `level` (0 = main) and groups sub-categories by `parentId`.
- Q: When `POST /admin/brand-owners` succeeds but `POST /brands` fails, what is the admin's recovery UX? → A: Retry button — after brand creation fails the form stays open with all data intact; a "Retry Brand Creation" button re-attempts only `POST /brands` with the already-held brand payload. No full re-submission or navigation away is required.
- Q: Should the vendor form be refactored into a multi-step wizard or remain a single-page scrollable form when the new "Basic Vendor Information" section is added? → A: Keep single-page scroll — add the new section at the top of the existing scrollable form; update only the cosmetic stepper label count. No wizard refactor.

### Session 2026-06-19 (continued)

- Q: Does the vendor creation form collect both English and Arabic store names at creation time, or English only? → A: English only at creation — the "Basic Store Information" section sends only `en.name` (and optionally `en.description`) in the `POST /brands` payload; the vendor fills in Arabic fields later via their store profile edit screen.

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Vendor Views Dashboard Overview (Priority: P1)

A vendor (brand owner) logs in and lands on their dashboard. They see a summary of their business performance: total sales, orders, revenue, average rating, and return count for the selected period. A sales chart shows revenue and order count trends over time. They can switch between daily, weekly, monthly, and yearly views.

**Why this priority**: The dashboard is the first thing a vendor sees on login. Without live data, the entire vendor experience feels broken. It is the entry point to all other vendor features.

**Independent Test**: Can be fully tested by logging in as a brand owner, navigating to the Vendor Dashboard screen, and verifying that real stats and chart data appear — delivers immediate business value as a live KPI view.

**Acceptance Scenarios**:

1. **Given** a logged-in vendor, **When** the dashboard screen loads, **Then** stat cards show live `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, and `returnCount` for the default period (`monthly`).
2. **Given** the dashboard is loaded, **When** the vendor switches to a different period (e.g., `weekly`), **Then** both the stats and the chart update to reflect the selected period.
3. **Given** the sales chart loads, **When** data arrives, **Then** each chart data point shows `date`, `sales`, and `orderCount` for the period.
4. **Given** the network request fails, **When** the dashboard loads, **Then** `ErrorRetryWidget` is shown in place of the stats and chart with a retry action.

---

### User Story 2 — Vendor Manages Orders (Priority: P1)

A vendor browses their order list, filtered by status or searched by customer name/tracking ID and sorted by date or value. They open an order to see full details: customer info, ordered items, shipping address, payment totals, and the complete order timeline. They can advance the order status through valid transitions.

**Why this priority**: Order management is the core operational workflow for vendors. Vendors need real-time order visibility to fulfill shipments.

**Independent Test**: Can be tested by browsing the Orders screen with a seeded brand account, searching for a specific tracking ID, opening the order detail, and tapping the status advancement button — delivers a complete order fulfillment workflow.

**Acceptance Scenarios**:

1. **Given** the vendor is on the Orders screen, **When** they view the list, **Then** each row shows `trackingId`, `status`, `total`, `createdAt`, `customer.fullName`, and a `previewItem` — all scoped to the authenticated vendor's brand.
2. **Given** the vendor searches by tracking ID or customer name, **When** results load, **Then** only orders matching the `search` query param appear.
3. **Given** the vendor filters by `status` (e.g., `pending`), **When** applied, **Then** only pending orders are shown.
4. **Given** the vendor sorts orders by `createdAt_desc`, **When** applied, **Then** orders appear in descending creation order.
5. **Given** the vendor opens an order, **When** the detail loads, **Then** `items[]`, `shippingAddress`, `subtotal`, `shippingCost`, `total`, `customer`, and `timeline[]` are all visible.
6. **Given** an order is in `pending` status, **When** the vendor advances it to `preparing`, **Then** the status updates and the `timeline[]` reflects the new transition.
7. **Given** the orders list is empty for the applied filter, **When** loaded, **Then** a localized empty-state message is shown — no blank screen.

---

### User Story 3 — Vendor Manages Products (Priority: P1)

A vendor views their product catalog, searches or filters by category, sees product stats (`totalProducts`, `lowStockProducts`, `outOfStockProducts`, `averageRating`, `topSelling[]`), and can create, edit, or delete products. Products support multiple images uploaded before saving, and size/color variants with individual stock and SKU.

**Why this priority**: Product catalog management is the foundation of the vendor's storefront. Without it, vendors cannot sell.

**Independent Test**: Can be tested end-to-end by creating a new product with an image and at least one variant, then verifying it appears in the product list — delivers a complete product lifecycle.

**Acceptance Scenarios**:

1. **Given** the vendor is on the Products screen, **When** it loads, **Then** the product stats card shows `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `averageRating`, and `topSelling[]` from `GET /vendor/dashboard/products-stats`.
2. **Given** the vendor views the product list, **When** it loads, **Then** each product row shows `name`, `price`, `imageUrl`, `category`, and `brand`.
3. **Given** the vendor taps "Add Product", **When** `AddEditProductScreen` opens in add mode, **Then** all form fields are empty and the header reads "Add New Product".
4. **Given** the vendor taps an existing product in edit mode, **When** `AddEditProductScreen` opens with the product's `id`, **Then** `GET /products/:productId` is called and all form cards (`GeneralInfo`, `Pricing`, `Colors`, `SKU`, `Upload`, `Category`) are pre-filled with the fetched product data.
5. **Given** the vendor fills in the form and taps "Save changes" in add mode, **When** `POST /products` succeeds, **Then** `AppNotifications.showSuccess()` is shown and the product appears in the list.
6. **Given** the vendor edits a product and taps "Save changes" in edit mode, **When** `PUT /products/:productId` succeeds, **Then** `AppNotifications.showSuccess()` is shown and the updated values are reflected in the list.
7. **Given** the vendor taps "Delete the product" in edit mode and confirms, **When** `DELETE /products/:productId` succeeds, **Then** the product is removed and the vendor is navigated back to the product list.
8. **Given** the vendor manages variants (size, color, `colorHex`, `stock`, `sku`), **When** saved, **Then** the variant is correctly linked to the product via `POST/PUT/DELETE /products/variants`.
9. **Given** the vendor uploads an image before saving, **When** the upload succeeds, **Then** the returned `url` from `POST /uploads/images` is automatically included in the product payload.
10. **Given** the vendor searches by product name or filters by `categoryId`, **When** results load, **Then** only matching products appear.

---

### User Story 4 — Vendor Manages Store Profile (Priority: P2)

A vendor views their store (brand) profile fetched from `GET /brands/me` and can edit it: update the bilingual store name and description (`en`/`ar`), upload a logo via `POST /uploads/images`, and assign or remove main categories. Assigned categories and product counts are shown from `GET /brands/:brandId/categories`.

**Why this priority**: Store branding and category assignment affect discoverability. Lower priority than operational screens because an existing store setup remains functional without immediate changes.

**Independent Test**: Can be tested by editing the store name in both languages and uploading a new logo, then verifying the changes persist — delivers a complete brand identity update.

**Acceptance Scenarios**:

1. **Given** the vendor opens the Store Profile screen, **When** it loads, **Then** they see the current `name` (bilingual), `imageUrl`, and explicitly assigned main categories from `GET /brands/:brandId/categories`.
2. **Given** the vendor edits the store name in both `en` and `ar` and saves, **When** `PUT /brands/:brandId` succeeds, **Then** the updated bilingual name is displayed.
3. **Given** the vendor uploads a new logo, **When** `POST /uploads/images` returns a `url`, **Then** that URL is sent as `imageUrl` in `PUT /brands/:brandId` and the new logo is persisted.
4. **Given** the vendor assigns a new `categoryId`, **When** saved, **Then** the category appears in the brand's category list with a `productCount`.
5. **Given** the vendor removes a category that still has linked products, **When** they save, **Then** the backend returns `422` and a validation error is shown — no other form state is lost.
6. **Given** the vendor views assigned categories, **When** the list loads, **Then** only explicitly assigned level-0 main categories are shown — not categories derived from products.

---

### User Story 5 — Vendor Moderates Product Reviews (Priority: P2)

A vendor views all customer reviews across their brand's products from `GET /brands/:brandId/reviews`. They can filter by specific `productId`, by `rating` (1–5), or search by reviewer name or comment text. They can delete any review on their own brand's products.

**Why this priority**: Review moderation protects brand reputation. Lower priority than order and product management because it does not block daily operations.

**Independent Test**: Can be tested by browsing the Reviews screen, filtering by a specific product, and deleting a review — delivers a complete moderation workflow.

**Acceptance Scenarios**:

1. **Given** the vendor is on the Reviews screen, **When** it loads, **Then** the summary shows `averageRating`, `totalReviews`, and `ratingDistribution` (keys 1–5 with counts) alongside a paginated review list.
2. **Given** the vendor filters by `productId`, **When** applied, **Then** only reviews for that product appear, each including `product.name`.
3. **Given** the vendor filters by `rating` (e.g., `1`), **When** applied, **Then** only 1-star reviews appear.
4. **Given** the vendor opens a product's review detail via `GET /products/:productId/reviews`, **When** it loads, **Then** they see the per-product `ratingDistribution` alongside individual reviews.
5. **Given** the vendor confirms deletion of a review via `DELETE /products/:productId/reviews/:reviewId`, **When** the request succeeds, **Then** the review is removed from the list.
6. **Given** a review deletion request fails, **When** the error is received, **Then** `AppNotifications.showError()` is shown and the review remains in the list.

---

### User Story 6 — Vendor Handles Returns / Issues (Priority: P2)

A vendor views all return and issue tickets across their brand's orders from `GET /brands/:brandId/issues`. They can filter by `status` (`submitted`, `under_review`, `resolved`, `rejected`) and by `type` (`missing_item`, `wrong_item`, `damaged_item`, `late_order`). They open an issue to see full details and advance its status.

**Why this priority**: Return management directly affects customer satisfaction. Equally important as review moderation but less critical than order and product management.

**Independent Test**: Can be tested by browsing the Returns screen for a brand with existing issues, opening an issue, and updating its status to `under_review` — delivers a complete returns workflow.

**Acceptance Scenarios**:

1. **Given** the vendor is on the Returns screen, **When** it loads, **Then** each row shows `ticketNumber`, `type`, `status`, `trackingId`, and `customer.fullName`.
2. **Given** the vendor filters by `status=submitted`, **When** applied, **Then** only submitted issues appear.
3. **Given** the vendor filters by `type=damaged_item`, **When** applied, **Then** only damaged-item issues appear.
4. **Given** the vendor opens an issue via `GET /orders/:orderId/issues/:issueId`, **When** it loads, **Then** they see `orderItem`, `notes`, `attachmentUrls[]`, and current `status`.
5. **Given** the vendor advances an issue from `submitted` to `under_review` via `PATCH /orders/:orderId/issues/:issueId/status`, **When** it succeeds, **Then** `AppNotifications.showSuccess()` is shown and the status updates in both list and detail.
6. **Given** an invalid status transition is attempted, **When** the backend rejects it, **Then** `AppNotifications.showError()` is shown with the server's error message.

---

### User Story 7 — Vendor Edits Personal Profile (Priority: P3)

A vendor can view and edit their personal profile (full name, phone number, date of birth, gender, `avatarUrl`), change their password, and manage their saved addresses — all via the same shared endpoints used by other roles.

**Why this priority**: Shared infrastructure used by all roles. Provides no vendor-specific business value and can be addressed last.

**Independent Test**: Can be tested by updating the vendor's full name and uploading a new avatar, then logging out and back in to confirm persistence.

**Acceptance Scenarios**:

1. **Given** the vendor opens Edit Profile, **When** `GET /users/profile` loads, **Then** the form is pre-filled with `fullName`, `email`, `phoneNumber`, `dob`, `gender`, `avatarUrl`, and `role`.
2. **Given** the vendor uploads a new avatar via `POST /uploads/images`, **When** the upload returns a `url`, **Then** that URL is sent as `avatarUrl` in `PUT /users/profile`.
3. **Given** the vendor updates their `fullName` and saves, **When** the request succeeds, **Then** `AppNotifications.showSuccess()` confirms the change.
4. **Given** the vendor changes their password via `POST /auth/change-password`, **When** the request succeeds, **Then** a success confirmation is shown and the form clears.
5. **Given** the vendor views their addresses via `GET /addresses`, **When** the list loads, **Then** each address shows `city`, `street`, `buildingNumber`, `floor`, and `isDefault`.

---

### User Story 8 — Admin Creates Vendor Account and Brand in One Flow (Priority: P1)

An admin opens the "Add New User" screen, selects the Vendor type, and fills in a complete multi-section form that now includes a "Basic Vendor Information" section (the vendor's personal identity: full name, email, phone, gender, date of birth) placed before the existing brand sections (Visual Identity, Store Information, Contact & Location, Store Sections, Security). On tapping "Create Vendor User", the system sequentially creates the vendor account and then creates the brand (store) and links it to that vendor. Both operations succeed or the admin is informed of which step failed.

**Why this priority**: Without this flow, vendors cannot be onboarded from the admin panel — the existing form submits to nothing and the vendor has no brand. This is a blocking gap in the admin's core user management responsibility.

**Independent Test**: Can be tested by filling in all vendor + brand fields on AddNewUserScreen (Vendor type) and tapping submit — the vendor should appear in the Users list and the brand should exist in the vendor's profile.

**Acceptance Scenarios**:

1. **Given** admin selects Vendor on AddNewUserScreen, **When** the vendor form renders, **Then** a "Basic Vendor Information" section appears BEFORE the Visual Identity section, containing fields for full name, email, phone, gender, and date of birth.
2. **Given** all vendor personal fields and brand fields are filled, **When** admin taps "Create Vendor User", **Then** the system first calls `POST /api/v1/admin/brand-owners` with the personal details, then on success calls `POST /api/v1/brands` with the brand details.
3. **Given** both API calls succeed, **When** the flow completes, **Then** `AppNotifications.showSuccess()` is shown and the admin is navigated back to the Users list where the new vendor appears.
4. **Given** `POST /api/v1/admin/brand-owners` fails (e.g., email already in use), **When** the error is received, **Then** `AppNotifications.showError()` is shown with the server's message and brand creation is NOT attempted — the form remains with all data intact.
5. **Given** vendor creation succeeds but `POST /api/v1/brands` fails, **When** the error is received, **Then** `AppNotifications.showError()` displays the brand creation failure with a "Retry Brand Creation" action button; the form stays open with all data intact; tapping the retry button re-attempts `POST /brands` only, without re-creating the vendor user.
6. **Given** admin uploads a brand logo before submitting, **When** `POST /api/v1/uploads/images` returns a `url`, **Then** that URL is included as `logoUrl` in the `POST /api/v1/brands` payload automatically.

---

### User Story 9 — Admin Views and Edits Vendor Products from the Details Panel (Priority: P1)

An admin viewing a vendor's detail screen can see that vendor's products in the VendorProductsTable. Tapping "View" or "Edit" on any product row opens the product edit screen with the correct product pre-loaded — not a blank screen or a fixed route. Tapping "Delete" on any product shows a confirmation prompt and, on confirmation, removes the product.

**Why this priority**: The current implementation navigates all product actions to a hardcoded path with no product ID — opening the screen yields either blank state or a crash. Admins cannot manage individual vendor products at all until this is fixed.

**Independent Test**: Can be tested by opening VendorDetailsScreen for a vendor with products, tapping "Edit" on any product row, and verifying the AddEditProductScreen opens with that product's data pre-filled.

**Acceptance Scenarios**:

1. **Given** admin taps "View" or "Edit" on a product row in VendorProductsTable, **When** navigation occurs, **Then** `AddEditProductScreen` opens with `GET /api/v1/products/:productId` called using the selected product's `id`, and all form fields are pre-populated.
2. **Given** admin taps "Delete" on a product row, **When** the tap is registered, **Then** a confirmation dialog is shown before any destructive action is taken.
3. **Given** admin confirms deletion, **When** `DELETE /api/v1/products/:productId` succeeds, **Then** the product is removed from VendorProductsTable and `AppNotifications.showSuccess()` is shown.
4. **Given** admin confirms deletion but `DELETE /api/v1/products/:productId` fails, **When** the error is received, **Then** `AppNotifications.showError()` is shown and the product remains in the table.
5. **Given** admin edits a product via the pre-filled screen and saves, **When** `PUT /api/v1/products/:productId` succeeds, **Then** `AppNotifications.showSuccess()` is shown and the updated product data is reflected in the table.

---

### User Story 10 — Admin Manages Product Categories (Priority: P2)

An admin navigates to a new "Categories" section in the admin left sidebar. The screen shows all existing categories — main categories and their sub-categories — fetched from the API. The admin can add new main or sub-categories, edit existing ones (bilingual name and description), and delete categories that are no longer needed. The UI reuses existing project components (AppTable, AppTextFormField, AppTextButton, AppDropdownField) without introducing new custom component types.

**Why this priority**: Without category management, the product taxonomy is frozen — neither vendors nor admins can restructure how products are organised. Lower priority than vendor creation and product wiring since existing categories still function; this adds operational control rather than fixing a broken flow.

**Independent Test**: Can be tested by opening the Categories screen, verifying existing categories are listed, adding a new main category with bilingual name, and confirming it appears in the list.

**Acceptance Scenarios**:

1. **Given** admin is logged in, **When** they view the admin sidebar, **Then** a "Categories" navigation item is visible and tappable, leading to `/admin/categories`.
2. **Given** admin opens the Categories screen, **When** the page loads, **Then** main categories are listed (fetched via `GET /api/v1/categories`), showing the name in the active locale (en or ar) and the category slug.
3. **Given** admin selects a main category, **When** the selection is made, **Then** its sub-categories are shown in a nested/secondary view.
4. **Given** admin taps "Add Main Category", **When** a form appears, **Then** it accepts bilingual name (`en`, `ar`), bilingual description (`en`, `ar`), and slug; submitting calls the category create endpoint with no `parentId`.
5. **Given** admin taps "Add Sub-Category" under a main category, **When** a form appears, **Then** it accepts the same bilingual fields and submitting calls the category create endpoint with the parent's `id` as `parentId`.
6. **Given** admin taps "Edit" on any category, **When** the form opens, **Then** existing bilingual fields are pre-filled; saving calls the category update endpoint.
7. **Given** admin taps "Delete" on a category, **When** a confirmation is shown and confirmed, **Then** the category delete endpoint is called and the category is removed from the list; failure surfaces via `AppNotifications.showError()`.

---

### Edge Cases

- What happens when a vendor accesses orders or products belonging to a brand they don't own? Backend enforces the `brand_owner` role guard and returns 403; the screen must show `ErrorRetryWidget` with a descriptive message — not a crash.
- What happens when an image upload exceeds size limits or uses an unsupported format? An upload-specific error is shown via `AppNotifications.showError()`; no product or profile save is attempted.
- What happens when one or more concurrent product image uploads fail mid-flow? Each failed upload is retried once automatically. If the retry also fails, that image is silently removed from the displayed image list. The save proceeds with the remaining successfully uploaded URLs — a partial image set does not block the product save.
- What happens when the vendor removes a main category that still has linked products? Backend returns 422; the screen shows a validation error without losing other unsaved form state.
- What happens when a vendor attempts an invalid order status transition (e.g., `out_for_delivery → pending`)? Backend rejects with an error; `AppNotifications.showError()` is shown with the server's message.
- What happens when a paginated list is empty (no orders, no reviews, no issues)? A localized empty-state message is shown centered using `TextStyles.cairo16BlackMedium` — no blank screen, no error state.
- What happens when the session token expires mid-use? The existing 401 interceptor in `DioClient` detects the response, clears the stored token, and redirects to the login screen — no per-screen handling is needed or permitted.
- What happens if `BrandService`'s `GET /brands/me` call fails on first vendor screen load? `ErrorRetryWidget` is shown on that screen; the retry callback re-invokes `BrandService.init()` and reloads the screen on success.
- What happens when vendor creation (`POST /admin/brand-owners`) succeeds but brand creation (`POST /brands`) fails? The vendor user account exists but has no brand. `AppNotifications.showError()` is shown with a "Retry Brand Creation" action button; tapping it re-attempts `POST /brands` only (using the vendor `id` and brand payload retained in `UsersCubit`). The form stays open with all fields intact. No full re-submission or page navigation is required. No automatic rollback of the vendor account is possible.
- What happens when admin tries to delete a product that is part of active orders? The backend may reject the deletion with a `422` business rule violation; `AppNotifications.showError()` is shown with the server's reason.
- What happens when admin attempts to delete a category that still has products assigned to it? Following the same convention as brand-category removal (which returns `422`), the admin sees `AppNotifications.showError()` explaining that products must be reassigned before the category can be removed.
- What happens when category CRUD endpoints are not yet available in the backend? The Categories screen shows the list of categories (read-only via `GET /api/v1/categories`) and the add/edit/delete buttons are present but stubbed — tapping them shows a `// TODO(#categories-crud)` stub response so the UI is complete and reviewable without broken navigation.

---

## Requirements *(mandatory)*

### Functional Requirements

**Data Layer Architecture**

- **FR-001**: Every vendor sub-feature MUST have a Retrofit API service annotated with `@RestApi(baseUrl: ApiConstants.baseUrl)`, `@JsonSerializable` response models (with fields typed as the most specific Dart type: enums for finite string sets, `DateTime` for timestamps, `bool` for flags), and a concrete repository. Domain layer MUST be omitted when the operation is a pure pass-through with no business logic; when omitted, the Cubit MUST include the comment `// Domain layer omitted: pure pass-through — no business logic required.`
- **FR-002**: All repository methods MUST return `Either<ApiErrorHandler, T>` via `dartz`. The `catch` block MUST call `ApiErrorHandler.handle(e)` and return `Left(result)`. No separate `Failure` wrapper class is permitted at any layer.
- **FR-003**: All Cubits MUST use `result.fold((error) → emit error state with `error.apiErrorModel.errorMessage`, (data) → emit success state)` from `dartz`. Bare `try/catch` blocks around repository calls are forbidden.
- **FR-004**: The existing 401 interceptor in `DioClient` handles session expiry globally — no per-screen 401 handling is needed or permitted in this feature.

**Static-to-Dynamic UI Wiring**

- **FR-005**: The existing vendor widget tree is the design source of truth. Only hardcoded data values (strings, numbers, colors) are replaced with their live equivalents from the model or Cubit state. Restructuring layouts, changing component types, or substituting structurally different widgets while wiring data is forbidden; wire first, refactor separately only if explicitly approved.
- **FR-006**: Any static UI component that has no corresponding field in any API response model MUST be commented out in-place — preserving the full code in comments — with a `// TODO(#<issue>):` line on its own line directly above it explaining what API field or endpoint is missing. Silently deleting UI components is forbidden.
- **FR-007**: Any secondary UI feature present in the static design (edit modes, confirmation dialogs, action buttons, breadcrumbs) MUST be preserved. If the backing API action does not yet exist, stub the handler with a `// TODO(#<issue>):` comment and keep the full UI wired to that stub.

**Loading, Error & Success State UI**

- **FR-008**: All loading states MUST use `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`. Inside `CustomScrollView`, it MUST be wrapped in `SliverFillRemaining(hasScrollBody: false, child: Center(...))`. In regular scroll contexts, it MUST be wrapped in `Center(...)`.
- **FR-009**: Screen-level errors (main content fails to load) MUST use `ErrorRetryWidget` from `core/widgets/` with a retry callback. Inline custom error UI is forbidden.
- **FR-010**: Item-level operation errors (status update fails, delete fails, upload fails) MUST use `AppNotifications.showError()` from `core/widgets/app_notifications.dart` via `BlocListener`. `SizedBox.shrink()` to hide errors is forbidden.
- **FR-011**: Destructive or mutating operation successes (status update, delete, profile save) MUST use `AppNotifications.showSuccess()` from `core/widgets/app_notifications.dart` via `BlocListener`.
- **FR-012**: All loaded-but-empty lists MUST display a localized message centered using at minimum `TextStyles.cairo16BlackMedium`. Blank screens on empty data are forbidden.

**Vendor Dashboard**

- **FR-013**: The Vendor Dashboard screen MUST fetch and display live stats (`totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount`) from `GET /vendor/dashboard/stats` with period selection defaulting to `monthly`.
- **FR-014**: The Vendor Dashboard screen MUST fetch and render the sales chart from `GET /vendor/dashboard/sales-chart`, displaying `date`, `sales`, and `orderCount` per data point.

**Vendor Orders**

- **FR-015**: The Vendor Orders list MUST paginate with real data from `GET /brands/:brandId/orders` and support `status`, `search`, and `sort` query params wired to the existing UI controls.
- **FR-016**: The Vendor Order Detail MUST fetch the full order from `GET /brands/:brandId/orders/:orderId` and render the `timeline[]` array in the existing timeline widget.
- **FR-017**: The vendor MUST be able to advance order status via `PATCH /brands/:brandId/orders/:orderId/status`; valid transitions (`pending → preparing`, `preparing → out_for_delivery`) MUST be enforced and invalid ones surfaced via `AppNotifications.showError()`. The state machine is encoded in Flutter: the advance-status control renders only the valid next state for the current order status (`pending` → "preparing" only; `preparing` → "out_for_delivery" only; all other statuses → no advance button).

**Vendor Products**

- **FR-018**: The Vendor Products screen MUST display product stats from `GET /vendor/dashboard/products-stats` (`totalProducts`, `lowStockProducts`, `outOfStockProducts`, `averageRating`, `topSelling[]`) and a paginated product list from `GET /products?brandId=...` supporting `search` and `categoryId` filters.
- **FR-019**: When `AddEditProductScreen` opens in edit mode, the system MUST fetch the existing product via `GET /products/:productId` and pre-fill all mapped form cards (`GeneralInfo`, `Pricing`, `Colors`, `SKU`, `Upload`, `Category`). The vendor MUST be able to create, update, and delete products via `POST /products`, `PUT /products/:productId`, and `DELETE /products/:productId`. When the vendor selects multiple images, all are uploaded concurrently via `POST /uploads/images`. Each failed upload is retried once; if the retry also fails, that image is silently removed from the displayed image list. The product create/update payload is submitted with the URLs of all successfully uploaded images — a partial set is acceptable and does not block the save.
- **FR-019a**: `AddProductCollectionCard` and `AddProductTagsCard` have no corresponding fields in the product API contract and MUST be commented out in-place with a `// TODO(#<issue>):` line directly above each, explaining that collection and tag fields are absent from the current API response. The full widget code MUST remain visible in comments.
- **FR-020**: The vendor MUST be able to add, edit, and delete product variants (`size`, `color`, `colorHex`, `stock`, `sku`) via `POST/PUT/DELETE /products/variants`.

**Vendor Store Profile**

- **FR-021**: The Store Profile screen MUST fetch brand data from `GET /brands/me` and assigned categories from `GET /brands/:brandId/categories`, displaying `name` (bilingual `en`/`ar`), `imageUrl`, and assigned main categories with `productCount`.
- **FR-022**: The vendor MUST be able to update their store profile via `PUT /brands/:brandId`, including bilingual `name`/`description`, `imageUrl` (from prior upload), `logoUrl`, `coverUrl`, and `categoryIds[]`.
- **FR-023**: When the vendor removes a category still linked to products, the `422` response MUST be surfaced as a user-facing validation error via `AppNotifications.showError()` without losing other unsaved form state.

**Vendor Reviews**

- **FR-024**: The Vendor Reviews screen MUST fetch brand reviews from `GET /brands/:brandId/reviews` displaying the `summary` (`averageRating`, `totalReviews`, `ratingDistribution`) and a paginated `reviews[]` list, supporting `productId`, `rating`, and `search` filters.
- **FR-025**: The Product Review Detail MUST fetch reviews from `GET /products/:productId/reviews` and render the per-product `ratingDistribution` alongside individual reviews.
- **FR-026**: The vendor MUST be able to delete reviews via `DELETE /products/:productId/reviews/:reviewId`; success MUST remove the review from the list, failure MUST surface via `AppNotifications.showError()`.

**Vendor Returns**

- **FR-027**: The Vendor Returns screen MUST fetch issues from `GET /brands/:brandId/issues` displaying `ticketNumber`, `type`, `status`, `trackingId`, and `customer.fullName`, supporting `status` and `type` filters with infinite-scroll pagination.
- **FR-028**: The Issue Detail MUST fetch from `GET /orders/:orderId/issues/:issueId` and display `orderItem`, `notes`, `attachmentUrls[]`, and current `status`.
- **FR-029**: The vendor MUST be able to update issue status via `PATCH /orders/:orderId/issues/:issueId/status`; valid transitions (`submitted → under_review → resolved/rejected`) MUST be enforced. The state machine is encoded in Flutter: `submitted` → shows "under review" button only; `under_review` → shows "resolved" and "rejected" buttons; all other statuses → no advance control.

**Shared Profile**

- **FR-030**: The Edit Profile screen MUST load current profile data via `GET /users/profile` pre-filling all fields (`fullName`, `email`, `phoneNumber`, `dob`, `gender`, `avatarUrl`, `role`) and save changes via `PUT /users/profile`.
- **FR-031**: Avatar upload MUST use `POST /uploads/images` and the returned `url` MUST be passed as `avatarUrl` to the profile update call.
- **FR-032**: Change Password MUST call `POST /auth/change-password` with `currentPassword` and `newPassword`; success MUST be confirmed via `AppNotifications.showSuccess()`.
- **FR-033**: The Addresses section MUST load from `GET /addresses` and support create (`POST`), update (`PUT /addresses/:addressId`), and delete (`DELETE /addresses/:addressId`).
- **FR-034**: A `BrandService` MUST be registered as `@lazySingleton` in GetIt. On first invocation it calls `GET /brands/me` and caches the full brand response in memory for the session. All vendor Cubits that require `brandId` MUST inject `BrandService` via GetIt — independent calls to `GET /brands/me` from individual Cubits are forbidden. If `GET /brands/me` fails, the first vendor screen to trigger the load MUST show `ErrorRetryWidget`; the retry callback MUST re-invoke `BrandService.init()` and reload the screen on success.

**Admin Vendor + Brand Creation**

- **FR-035**: The vendor form in `AddNewUserScreen` MUST include a new "Basic Vendor Information" section as the first content section, placed before the existing "Visual Identity" section. It MUST contain: `fullName`, `email`, `phoneNumber`, `gender` (dropdown matching customer form), and `dob` (date picker field). The form remains a **single-page scrollable form** — all sections are visible at once; no wizard-style Next/Back navigation is introduced. The cosmetic `AddNewUserStepperRow` at the top MUST be updated to add the new step label (e.g., `'VENDOR INFO'`) as step index 0, shifting existing step labels forward. Field layout MUST mirror the customer "Basic Information" section style (same `AddNewUserFormField` components, same row/column arrangement for email+phone, same gender dropdown and DOB field pattern).
- **FR-036**: On "Create Vendor User" submission, `UsersCubit` MUST:
  1. Validate all sections (vendor personal info + brand info + security) — emit `createVendorError` with a validation message if any required field is missing.
  2. If the logo was uploaded locally, call `POST /api/v1/uploads/images` first and collect the returned `url`; include it as `logoUrl` in the brand payload.
  3. Call `POST /api/v1/admin/brand-owners` with: `fullName`, `email`, `password`, `confirmPassword`, `phoneNumber`, `gender`, `dob`.
  4. On vendor creation success, call `POST /api/v1/brands` with: `name` (`{ en: { name: <storeName> } }` — English only; Arabic omitted at creation), `description` (`{ en: { name: <storeDescription> } }` — English only, optional), `logoUrl`, `categoryIds[]`. Arabic fields are intentionally excluded and filled by the vendor later via their store profile edit screen.
  5. On both calls succeeding: emit `createVendorBrandSuccess`; `BlocListener` calls `AppNotifications.showSuccess()` then navigates back to `UsersManagementScreen`.
  6. On vendor creation failure: emit `createVendorError` with `error.apiErrorModel.errorMessage`; do NOT call `POST /brands`.
  7. On brand creation failure after vendor creation success: emit `createBrandError` with `error.apiErrorModel.errorMessage`; `AppNotifications.showError()` is shown with the brand error message AND a "Retry Brand Creation" action button; tapping it re-emits `createVendorWithBrandLoading` and re-attempts ONLY `POST /brands` using the brand payload already held in memory — the vendor `id` returned from step 3 is retained in the Cubit for this retry. The form remains open with all fields intact; no full re-submission is required.
- **FR-037**: The `UsersCubit` MUST handle the two-step vendor+brand creation using `result.fold()` from `dartz` for both calls. Bare `try/catch` is forbidden. State variants for this flow: `createVendorWithBrandLoading`, `createVendorWithBrandSuccess`, `createVendorError`, `createBrandError`. No `Failure` wrapper class is permitted.

**Admin Product Wiring from Vendor Details**

- **FR-038**: The "View" and "Edit" action tap handlers in `VendorProductsTable` MUST navigate to `AddEditProductScreen` passing the product's `id` string as route `extra`. The existing hardcoded `context.go('/admin/edit-product')` call with no product data MUST be replaced. `AddEditProductScreen` receiving a non-null `id` MUST operate in edit/pre-fill mode using `GET /api/v1/products/:productId`.
- **FR-039**: The "Delete" action tap in `VendorProductsTable` MUST show a confirmation dialog (reuse the existing project dialog pattern — no new custom dialog) before calling `DELETE /api/v1/products/:productId`. On confirmation and success: emit the appropriate delete-success state, remove the row from the displayed list, and show `AppNotifications.showSuccess()`. On failure: show `AppNotifications.showError()` and leave the row intact.
- **FR-040**: The `adminEditProductPath` route (`/admin/edit-product`) in `app_router.dart` MUST be updated to accept a product `id` from `state.extra` and supply it to `AddEditProductScreen`. If no `id` is present (add-new product from admin context), the screen opens in add mode. This route is already declared; only the `extra` passing needs to be wired.

**Admin Categories Management**

- **FR-041**: `AdminSidebar.items` MUST include a new `SidebarItem` with an appropriate icon (e.g., `FontAwesomeIcons.layerGroup`) labelled `'Categories'` and `routePath` set to `/admin/categories`. The item follows the same active-state logic as existing items. The `isActive` check in the `items.map()` builder MUST cover this route path.
- **FR-042**: A `CategoriesManagementScreen` MUST be created at `lib/features/categories/presentation/screens/categories_management_screen.dart` with `static const String routePath = '/admin/categories'` and registered in `app_router.dart` inside the admin shell. It MUST be provided with its own `CategoriesCubit` (or reuse an existing categories Cubit if present in scope).
- **FR-043**: The Categories screen MUST display a list of main categories from `GET /api/v1/categories` (paginated with `infinite_scroll_pagination`). Each row shows the category name in the active locale (`content.en.name` or `content.ar.name`), the `slug`, and row-level action controls (Edit, Delete). A prominent "Add Main Category" button appears in the screen header. Selecting a main category row reveals its sub-categories — the UI pattern (expand-in-place accordion OR side panel) is left to the implementer, but MUST reuse `AppTable`, `AppTextFormField`, `AppTextButton`, or `AppDropdownField` — no new structural widget types are introduced.
- **FR-044**: Category CRUD operations (create, update, delete) require backend endpoints that are absent from the v4.0 API contracts. Expected REST patterns: `POST /api/v1/admin/categories`, `PUT /api/v1/admin/categories/:categoryId`, `DELETE /api/v1/admin/categories/:categoryId`. Sub-category creation passes a `parentId` matching the parent main category's `id`. CRUD request bodies use the bilingual structure from `GET /api/v1/categories`: `content.en.name`, `content.en.description`, `content.ar.name`, `content.ar.description`, and `slug`. All CRUD action handlers in the Cubit MUST be stubbed with `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints` until the backend team confirms their availability. The list view (`GET /api/v1/categories`) is confirmed and MUST be implemented immediately.
- **FR-045**: The `CategoriesCubit` handles: `fetchCategoriesLoading/Success/Error` for the paginated list, and MUST follow the same architecture rules as all other Cubits (FR-001 to FR-004): Retrofit service, `@JsonSerializable` models, `Either<ApiErrorHandler, T>` repo returns, `result.fold()` in Cubit, `@freezed` state union, DI via GetIt. The `CategoryModel` MUST include `level` (int) and nullable `parentId` (String?) fields so the Cubit can partition the flat list into main categories (`level == 0`) and sub-categories (`level > 0`, grouped by `parentId`) in a single fetch — no second API call is required.

### Key Entities

- **Brand (Store)**: The vendor's store. Has bilingual `name` and `description` (`en`/`ar`), `imageUrl`, `logoUrl`, `coverUrl`, and explicitly assigned main `categoryIds`.
- **Order**: A customer purchase linked to the brand. Has `trackingId`, `status`, `items[]`, `customer`, `shippingAddress`, `subtotal`, `shippingCost`, `total`, and a `timeline[]` of status-and-timestamp pairs.
- **Product**: A sellable item. Has `name`, `price`, `imageUrl`, `category`, brand reference, and one or more variants.
- **Variant**: A size/color combination of a product. Has `size`, `color`, `colorHex`, `stock`, and `sku`.
- **Review**: A customer rating and comment on a product. Has `rating` (1–5), `comment`, `user` reference, and `product` reference.
- **Issue (Return)**: A customer-filed complaint on an order. Has `ticketNumber`, `type` (`missing_item`, `wrong_item`, `damaged_item`, `late_order`), `status`, `notes`, `attachmentUrls[]`, and `orderItem` reference.
- **Category**: A hierarchical product grouping. Main categories (`level: 0`) are explicitly assigned to brands. Has bilingual `content` (`en`/`ar` `name` and `description`) and a `productCount`.
- **DashboardStats**: `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount` for a selected period.
- **SalesChartDataPoint**: Time-bucketed entry with `date`, `sales`, and `orderCount`.
- **ProductStats**: `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `averageRating`, `topSelling[]`.
- **PaginatedMeta (Standard)**: Used by orders, issues, and products endpoints — `{ page, limit, total, totalPages }`.
- **PaginatedMeta (Reviews)**: Used by brand-reviews and product-reviews endpoints — `{ currentPage, totalPages, totalItems, limit }`.
- **Category (Main)**: A `level: 0` product grouping. Has `id`, `slug`, bilingual `content` (`en.name`, `en.description`, `ar.name`, `ar.description`). Explicitly assigned to brands via `categoryIds[]`. Returned in the flat list from `GET /api/v1/categories`.
- **Category (Sub)**: A category with `level > 0`. Same bilingual `content` structure as a main category, plus a `parentId` field referencing the parent main category's `id`. Returned in the same flat list from `GET /api/v1/categories` — no separate endpoint call is needed. The client groups sub-categories by matching `parentId` to a main category's `id`.
- **VendorCreateRequest**: The personal-details payload for `POST /api/v1/admin/brand-owners`: `fullName`, `email`, `password`, `confirmPassword`, `phoneNumber`, `gender`, `dob`.
- **BrandCreateRequest**: The store-identity payload for `POST /api/v1/brands`: bilingual `name` object, bilingual `description` object, `logoUrl`, `categoryIds[]`.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Vendors see live dashboard stats and a sales chart within 3 seconds of opening the dashboard on a standard connection.
- **SC-002**: Vendors can complete a full order status advancement (find order → open detail → confirm new status) in under 60 seconds.
- **SC-003**: Vendors can create a new product with at least one image and one variant in under 5 minutes.
- **SC-004**: All paginated lists (orders, products, reviews, issues) scroll through 100+ items without UI lag using infinite-scroll pagination — no full-collection fetches.
- **SC-005**: All vendor screens display correct Arabic or English content based on the app's active locale, with no untranslated or missing strings.
- **SC-006**: Every screen that loads remote data shows `ErrorRetryWidget` 100% of the time when the backend is unreachable — zero silent blank screens.
- **SC-007**: All vendor data is correctly scoped to the authenticated vendor's brand — no cross-brand data appears at any point.
- **SC-008**: Image uploads for products and store profile succeed and the returned `url` is included in the subsequent save payload before submission — no manual URL entry required.
- **SC-009**: Admin can complete the full vendor + brand creation flow (fill form → submit → navigate to users list) in under 3 minutes with no manual retry required when the network is healthy.
- **SC-010**: Every "View" and "Edit" tap in VendorProductsTable opens the correct product edit screen with all fields pre-filled — zero instances of blank screens, wrong products, or missing-ID navigation errors.
- **SC-011**: Admin can view the full category hierarchy (main categories and their sub-categories) within 3 seconds of opening the Categories screen on a standard connection.
- **SC-012**: Category list scrolls through 50+ categories without UI lag using infinite-scroll pagination — no full-collection fetches.

---

## Assumptions

- **Out of scope** (original): All auth flows beyond Bearer token usage (`POST /auth/register`, `POST /auth/forget-password`, `POST /auth/verify-otp`, `POST /auth/reset-password`) and all customer-scoped endpoints are out of scope. The 401 interceptor established in `003-auth-admin-api-impl` is reused as-is — no changes to `DioClient` are needed.
- **In scope (amended 2026-06-19)**: Three admin features added to this branch's scope — vendor+brand creation, product action wiring in VendorProductsTable, and the new Categories management screen.
- The existing vendor UI screens (Dashboard, Orders, Products, Store Profile, Reviews, Returns, Edit Profile) are already built; this feature wires real API data to those screens without restructuring the widget tree.
- The authenticated vendor's `brandId` is obtained at runtime from `GET /brands/me`; it is not stored separately in local storage beyond the session.
- Category content uses the `content.en.name` / `content.ar.name` structure from the API; the UI reads the active locale to select the correct key.
- `UserRole.brandOwner` is the sole vendor identity; no alternative vendor role label is used in code.
- Issue status transitions are enforced exclusively by the backend; the UI presents only the valid next-state options to avoid triggering invalid transition errors.
- The `brandId` required for all brand-scoped calls (`/brands/:brandId/**`) is derived from the `GET /brands/me` response on the first authenticated vendor screen load.
- Pagination defaults to page 1, limit 10 unless the user scrolls, matching backend defaults.
- **Migration (in scope — final phase of 004)**: All screens implemented in `003-auth-admin-api-impl` that currently use `AppDialogs.showDialogError()` or `AppDialogs.showDialogSuccess()` for item-level feedback MUST be updated to use `AppNotifications.showError()` / `AppNotifications.showSuccess()` respectively. This migration is the final phase of 004's implementation, completed before the PR is raised. Screen-level `ErrorRetryWidget` usage in 003 is correct and MUST remain unchanged.
- **Vendor + brand creation flow**: The backend does NOT automatically create a brand when a vendor user is created — these are two independent resources. `POST /admin/brand-owners` creates the user; `POST /brands` creates the store. If brand creation fails, a "Retry Brand Creation" button re-attempts `POST /brands` with the same payload using the vendor `id` retained in the Cubit — no full re-submission is needed. The `brandId` returned in the vendor's profile after creation links the two.
- **Admin product permissions**: Admin users have the same product-level permissions as brand owners per the API contract (`brand_owner | admin` on `PUT/DELETE /products/:productId`). `AddEditProductScreen` is reused in admin context with no layout changes.
- **Category CRUD API gap**: Admin category CRUD endpoints (`POST`, `PUT`, `DELETE`) are not documented in the v4.0 mobile contracts. Based on the existing REST pattern of the project, they are assumed to follow the structure `POST/PUT/DELETE /api/v1/admin/categories[/:categoryId]`. Backend confirmation is required before Cubit CRUD methods are fully wired; they MUST be stubbed until confirmed.
- **Categories sub-category structure**: `GET /api/v1/categories` returns a flat list of all categories (main and sub) in a single paginated response. Main categories have `level: 0`; sub-categories have `level > 0` and a `parentId` referencing their parent. The client groups the flat list into a hierarchy without a second API call.
- **No new dialog component**: The delete confirmation in VendorProductsTable MUST use the existing project dialog or confirmation pattern — no new widget type is created for this.
- **Brand name at creation — English only**: The vendor creation form collects only the English store name and description. The `POST /brands` payload sends `name.en` only; `name.ar` is omitted. The vendor fills in Arabic brand details after onboarding via their store profile edit screen.
