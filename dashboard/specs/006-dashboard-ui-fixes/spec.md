# Feature Specification: Dashboard UI & Functional Fixes

**Feature Branch**: `006-dashboard-ui-fixes`
**Created**: 2026-06-20
**Status**: Draft
**Input**: User description: "Fix a batch of UI and functional issues found across the admin and vendor dashboard (login, sidebars, dashboards, profile, customer/vendor details, add new user, process returns, order details, vendor products, add/edit product, product reviews, store profile). Restore parity with the static_ui reference, make all search fields and filters functional, wire up save/create buttons, and correct API endpoint usage per the v4.0 contract."

## Clarifications

### Session 2026-06-20

- Q: "Store sections = brand main categories" — which backend concept should the sections UI read/write? → A: The brand's assigned **main categories** (GET /brands/:brandId/categories; "Add section" assigns a platform main category to the brand via categoryIds). The separate brand `sections` endpoints are not used for this UI.
- Q: For paginated (AppTable) list screens, how should search filter results? → A: **Server-side** — send the query to the list endpoint's search parameter and page through API results; fall back to client-side only where an endpoint has no search support.
- Q: How should the dashboard sales curve render a no-sales month after a sales month? → A: Use a **precise, fluid curve that never dips below zero** (e.g., a monotone/shape-preserving smoothing). It must NOT look like sales went negative; smoothing may not create below-zero curvature.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create users of every type (Priority: P1)

An admin opens "Add New User", picks one of the three user types (Vendor, Customer, Admin), fills the form, and successfully creates the account. Today none of the three create buttons do anything meaningful (only Vendor is partially wired; Customer and Admin only show a placeholder snackbar).

**Why this priority**: User creation is a core admin workflow and is currently completely broken for two of three types. Without it the admin cannot onboard people.

**Independent Test**: Open Add New User, complete each of the three forms in turn, submit, and confirm the account is created (success feedback shown, navigation back to the user list, and the new user appears).

**Acceptance Scenarios**:

1. **Given** the admin selects "Customer" and fills required fields, **When** they tap "Create Customer User", **Then** the customer account is created and the admin sees success feedback.
2. **Given** the admin selects "Admin User" and fills required fields, **When** they tap "Create Admin User", **Then** the admin account is created and the admin sees success feedback.
3. **Given** the admin selects "Vendor" and fills required fields, **When** they tap "Create Vendor Account", **Then** the vendor and its brand are created and the admin sees success feedback.
4. **Given** any create form has invalid or missing required input, **When** the admin submits, **Then** validation errors are shown and no account is created.

---

### User Story 2 - Choose store sections from existing main categories when creating a vendor (Priority: P1)

When creating a Vendor, the "Store Sections" step represents the brand's main categories. The admin chooses from the platform's existing main categories rather than free-typing sections. The secondary action labeled "Manage products" is renamed to "Manage categories" and navigates the admin to the Categories section in the sidebar. The per-row edit (pen) affordance is removed because section/category editing happens only in the Categories section.

**Why this priority**: Sections drive the vendor's catalog structure; selecting from real main categories is required for the created brand to be valid and consistent with the rest of the platform.

**Independent Test**: Create a vendor, open the Store Sections step, confirm the choices come from the platform's main categories, confirm "Manage categories" navigates to the Categories section, and confirm no inline pen/edit icon is shown.

**Acceptance Scenarios**:

1. **Given** the Store Sections step, **When** the admin opens the section selector, **Then** the options are the platform's existing main categories.
2. **Given** the Store Sections step, **When** the admin taps "Manage categories", **Then** they are navigated to the Categories section in the sidebar.
3. **Given** the Store Sections step, **When** it renders, **Then** no per-row pen/edit icon is shown.

---

### User Story 3 - Functional search across all list screens (Priority: P1)

Every search field that exists on a list/table screen actually filters its results. This currently fails in many places (order history, vendor products, process returns, product listing, and others).

**Why this priority**: Search is a pervasive, expected behavior; non-functional search appears throughout the app and blocks users from finding records.

**Independent Test**: On each affected screen, type a query into the search field and confirm the list narrows to matching records (and clears back when the query is removed).

**Acceptance Scenarios**:

1. **Given** any list screen with a search field, **When** the user types a query, **Then** the displayed records are filtered to those matching the query.
2. **Given** a search query is active, **When** the user clears it, **Then** the full list is restored.

---

### User Story 4 - Process Returns reflects real data, search, and filters (Priority: P1)

On Process Returns (admin and vendor), the summary cards and return-detail content reflect data returned from the API, the search field works, and the filters apply. For the vendor case, the correct endpoint from the v4.0 contract is used (the current one is wrong).

**Why this priority**: Returns handling is an operational task; showing stale/static data or calling the wrong endpoint makes the screen unusable and risks incorrect decisions.

**Independent Test**: Open Process Returns as admin and as vendor, confirm cards and details match API data, apply each filter and a search query, and confirm the vendor screen calls the contract-correct endpoint.

**Acceptance Scenarios**:

1. **Given** Process Returns loads, **When** data arrives, **Then** the summary cards and return details show the API values (not static placeholders).
2. **Given** the user types in the search field, **When** the query changes, **Then** the returns list is filtered accordingly.
3. **Given** the user selects a filter, **When** it is applied, **Then** the returns list reflects that filter.
4. **Given** the vendor opens Process Returns, **When** data is requested, **Then** the request uses the correct vendor returns endpoint defined in the v4.0 contract.

---

### User Story 5 - Customer & Vendor details: save, edit, and navigate (Priority: P1)

On Admin Customer Details and Admin Vendor Details, the "Save changes" button persists edits, fields that should be editable are editable, and row actions are simplified to row-tap navigation.

For Customer Details: the header matches static_ui (no circle avatar; the active/editing badge sits next to the user name); Gender is editable using the same selector widget used in Add New User; the editing badge has no down arrow; Order History rows drop the view/edit/delete actions and instead the row itself is tappable, navigating to the order details screen.

For Vendor Details: the editing badge has no down arrow; the unused "last 30 days" performance filter is removed/commented; the vendor performance graph reflects returned data; Vendor Products rows drop view/edit/delete actions and instead the row is tappable, navigating to the add/edit product screen (as it currently routes).

**Why this priority**: Editing and saving customer/vendor records is a primary admin task and is currently non-functional; the action menus and headers also diverge from the agreed design.

**Independent Test**: Open each details screen, edit a field (including Gender on customer), save, and confirm persistence; tap an order row to reach order details and a product row to reach add/edit product; confirm badges have no down arrow and headers match static_ui.

**Acceptance Scenarios**:

1. **Given** edited fields on a details screen, **When** the admin taps "Save changes", **Then** the changes are persisted and success feedback is shown.
2. **Given** Customer Details, **When** the admin edits Gender, **Then** they use the Add New User gender selector and the new value is saved.
3. **Given** an Order History row, **When** the admin taps the row, **Then** they navigate to the order details screen (no view/edit/delete buttons present).
4. **Given** a Vendor Products row, **When** the admin taps the row, **Then** they navigate to the add/edit product screen (no view/edit/delete buttons present).
5. **Given** either details header/badge, **When** rendered, **Then** the editing badge has no down arrow and the customer header matches static_ui (no circle avatar; badge beside the name).
6. **Given** Vendor Details performance, **When** rendered, **Then** the "last 30 days" filter is removed and the graph reflects the returned performance data.

---

### User Story 6 - Vendor Products screen parity, table, and stock filter (Priority: P2)

The Vendor Products screen matches the static_ui layout/style, uses the existing product listing table (AppTable) with its built-in pagination, shows only an "Out of stock" indicator (the "Low stock" one is removed), and has working search and filters.

**Why this priority**: This is the vendor's primary catalog view; layout drift and broken search/filters degrade daily use, and consistency with the shared table reduces maintenance.

**Independent Test**: Open Vendor Products, compare layout to static_ui, confirm it uses AppTable with pagination, confirm only "Out of stock" appears, and confirm search and filters work.

**Acceptance Scenarios**:

1. **Given** Vendor Products, **When** it renders, **Then** the layout/style matches static_ui and uses the shared product listing table with pagination.
2. **Given** the product list, **When** a product has no stock, **Then** an "Out of stock" indicator is shown and no "Low stock" indicator exists anywhere.
3. **Given** search and filter controls, **When** used, **Then** the product list updates accordingly.

---

### User Story 7 - Vendor Add/Edit Product: collection then category (Priority: P2)

The Vendor Add New / Edit Product screen is fully functional. The "Collection" selector is restored and placed above "Category": Collection represents the main category the vendor picks first, after which Category (the subcategory) becomes selectable.

**Why this priority**: Correct category hierarchy is required for products to be classified properly; a missing collection step breaks product creation/edit.

**Independent Test**: Open Add/Edit Product, confirm Collection appears above Category, pick a collection and confirm Category populates with its subcategories, complete and save the product.

**Acceptance Scenarios**:

1. **Given** the product form, **When** it renders, **Then** "Collection" (main category) is shown above "Category" (subcategory).
2. **Given** a selected collection, **When** the vendor opens Category, **Then** the category options are the subcategories of the chosen collection.
3. **Given** a completed product form, **When** the vendor saves, **Then** the product is created/updated successfully.

---

### User Story 8 - Vendor Product Reviews flow (Priority: P2)

The reviews flow matches static_ui: a first screen lists the vendor's products (using AppTable, overriding however static_ui rendered them) with working search; selecting a product opens its reviews, which continue to be shown as a paginated list.

**Why this priority**: Reviews are accessed per product; without the product-selection step and working search the vendor cannot reach the reviews they need.

**Independent Test**: Open the reviews area, confirm a product list appears first (AppTable, searchable), select a product, and confirm its reviews load as a paginated list.

**Acceptance Scenarios**:

1. **Given** the reviews area, **When** it opens, **Then** a searchable product list (AppTable) is shown first.
2. **Given** the product list, **When** the vendor selects a product, **Then** that product's reviews open as a paginated list.
3. **Given** the product list search, **When** the vendor types a query, **Then** the product list is filtered.

---

### User Story 9 - Vendor Store Profile & Edit Store Profile use brand main categories (Priority: P2)

On Vendor Store Profile, sections are the brand's main categories; selecting a section shows that category's products (not static products); "Add section" adds a main category to the brand; and the product "View details" button navigates to the product's details.

On Edit Store Profile, the redundant "Assigned categories" section is removed (sections already represent the store's main categories); the "Store Sections" section adopts the same main-category selection behavior as Add New User (choose from existing main categories, "Manage categories" navigation, no pen icon) plus removal of the button next to "Add new section"; and all buttons are functional.

**Why this priority**: Store profile defines how a brand is structured and presented; static products and non-functional buttons make the brand setup misleading and incomplete.

**Independent Test**: Open Store Profile, select a section and confirm real category products load, add a section and confirm a main category is added, tap product "View details" and confirm navigation; open Edit Store Profile and confirm Assigned categories is gone, store sections behaves like Add New User, the extra button is removed, and all buttons work.

**Acceptance Scenarios**:

1. **Given** Store Profile, **When** a section is selected, **Then** the products shown belong to that brand main category (not static data).
2. **Given** Store Profile, **When** the vendor taps "Add section", **Then** a main category is added to the brand.
3. **Given** a product card, **When** the vendor taps "View details", **Then** they navigate to that product's details.
4. **Given** Edit Store Profile, **When** it renders, **Then** there is no "Assigned categories" section and the store-sections behavior matches Add New User (with the extra button next to "Add new section" removed).
5. **Given** Edit Store Profile, **When** any button is tapped, **Then** it performs its intended action.

---

### User Story 10 - Dashboard greeting, filter label, and chart accuracy (Priority: P2)

On both dashboards: the greeting shows the signed-in admin's or vendor's name (not static text); the period control keeps its existing shape/style but is no longer a dropdown — it shows just the word "Monthly" with no arrow; the sales curve is fluid and accurate using shape-preserving smoothing so transitions between months read cleanly while never dipping below zero (no negative-looking curvature); and the chart's Y axis scales relative to the data (no hard-coded max of 100) so values fit within the chart.

**Why this priority**: The dashboard is the first screen users see; a wrong name, a fake dropdown, and a clipped/inaccurate chart undermine trust in the data.

**Independent Test**: Open each dashboard, confirm the greeting shows the real user name, confirm the period control reads "Monthly" with no arrow and is not a dropdown, and confirm the chart curve behaves correctly with a relative Y maximum.

**Acceptance Scenarios**:

1. **Given** a signed-in admin or vendor, **When** the dashboard loads, **Then** the greeting includes that user's name.
2. **Given** the period control, **When** rendered, **Then** it shows "Monthly" with no arrow and is not interactive as a dropdown.
3. **Given** monthly sales data with a drop to zero, **When** the chart renders, **Then** the curve transitions smoothly and accurately between points without ever dipping below zero (no negative-looking curvature).
4. **Given** any data magnitude, **When** the chart renders, **Then** the Y axis maximum scales to the data so all values fit inside the chart.

---

### User Story 11 - Vendor Order Details shows admin-equivalent actions (Priority: P2)

On the Vendor Order Details screen, the "Update state" and "Reject" buttons are shown exactly as they are for the admin, with no difference.

**Why this priority**: Vendors need to act on their orders; missing the update/reject actions blocks order fulfillment.

**Independent Test**: Open a vendor order's details and confirm the "Update state" and "Reject" buttons are present and behave like the admin's.

**Acceptance Scenarios**:

1. **Given** a vendor viewing order details, **When** the screen renders, **Then** "Update state" and "Reject" buttons appear identically to the admin screen and perform the same actions.

---

### User Story 12 - Login screen language toggle and disabled-feature cleanup (Priority: P3)

On the login screen, the "English" control is tappable and toggles the app language between English and Arabic. Because forgot-password, reset-password, and create-account are not yet functional, their text/links are commented out (hidden).

**Why this priority**: Cosmetic/affordance cleanup; low risk but improves clarity by not exposing non-working actions, and enables language switching.

**Independent Test**: On login, tap the language control and confirm the UI switches between English and Arabic; confirm forgot/reset password and create-account texts are not shown.

**Acceptance Scenarios**:

1. **Given** the login screen in English, **When** the user taps the language control, **Then** the app switches to Arabic (and back on the next tap).
2. **Given** the login screen, **When** it renders, **Then** the forgot-password, reset-password, and create-account texts are hidden.

---

### User Story 13 - Sidebar logo, dynamic profile, and settings cleanup (Priority: P3)

In both the admin and vendor sidebars: the logo is rendered white using a color filter (instead of a color property) on the SVG; the user-profile area shows the signed-in user's real data (admin or vendor); and the "System settings" entry is commented out (hidden) in the admin sidebar.

**Why this priority**: Visual correctness and showing real identity; low risk but affects every screen via the shared sidebar.

**Independent Test**: Open the app as admin and as vendor, confirm the logo is white, the profile shows the signed-in user's data, and "System settings" no longer appears in the admin sidebar.

**Acceptance Scenarios**:

1. **Given** either sidebar, **When** it renders, **Then** the logo appears white via a color filter.
2. **Given** a signed-in admin or vendor, **When** the sidebar renders, **Then** the profile area shows that user's data.
3. **Given** the admin sidebar, **When** it renders, **Then** "System settings" is not shown.

---

### User Story 14 - Profile screens hide the address section (Priority: P3)

On both the admin and vendor Profile screens, the Address section is commented out (hidden).

**Why this priority**: Cosmetic cleanup of a section that should not be shown; low risk.

**Independent Test**: Open the admin and vendor Profile screens and confirm the Address section is not displayed.

**Acceptance Scenarios**:

1. **Given** a Profile screen, **When** it renders, **Then** the Address section is not shown.

---

### Edge Cases

- Signed-in user has no display name available: the greeting and sidebar profile fall back gracefully (e.g., role label) rather than showing blank or static text.
- A vendor has no main categories yet: Store Profile shows an empty-sections state, and the section selector in Add New User / Edit Store Profile shows an empty/loading state rather than erroring.
- A selected collection has no subcategories: the Category selector shows an empty state and the product cannot be assigned a non-existent subcategory.
- Search query matches no records: the list shows an empty-results state with the query preserved.
- Process Returns / charts API returns an error or empty set: the screen shows the standard loading shimmer then a meaningful error with retry, or an empty state — never static placeholder data.
- Saving customer/vendor edits fails on the server: the user sees an error and the edited values are not lost.
- Language toggle on login persists the selected language for subsequent screens and respects RTL layout for Arabic.

## Requirements *(mandatory)*

### Functional Requirements

**Add New User**

- **FR-001**: The system MUST allow an admin to create a Customer account from the Customer form, with validation and success feedback.
- **FR-002**: The system MUST allow an admin to create an Admin account from the Admin form, with validation and success feedback.
- **FR-003**: The system MUST allow an admin to create a Vendor account (with its brand) from the Vendor form, with validation and success feedback.
- **FR-004**: On successful creation of any user type, the system MUST show success feedback and return the admin to the user list where the new user appears.
- **FR-005**: The Store Sections step MUST let the admin choose from the platform's existing main categories rather than free-typed sections. A chosen section corresponds to a main category assigned to the brand (the brand's assigned main categories per GET /brands/:brandId/categories); the separate brand `sections` endpoints are not used.
- **FR-006**: The secondary store-sections action MUST be labeled "Manage categories" and MUST navigate to the Categories section in the sidebar.
- **FR-007**: The Store Sections step MUST NOT show a per-row pen/edit affordance.

**Search & Filters (general)**

- **FR-008**: Every search field on a list/table screen MUST filter the displayed records to those matching the query, and restore the full list when cleared. For paginated lists, filtering MUST be server-side (query sent to the endpoint's search parameter, results paged from the API); client-side filtering is used only where an endpoint provides no search support.
- **FR-009**: Every filter control present on a list/table screen MUST apply to the displayed records.

**Process Returns (admin & vendor)**

- **FR-010**: Process Returns summary cards and return details MUST reflect API data, not static placeholders.
- **FR-011**: Process Returns search MUST filter the returns list.
- **FR-012**: Process Returns filters MUST apply to the returns list.
- **FR-013**: The vendor Process Returns view MUST call the correct vendor returns endpoint as defined in the v4.0 API contract — `GET /api/v1/brands/:brandId/issues` (vendor bulk returns, supporting `status` and `type` filters) — not the admin endpoint.

**Customer Details (admin)**

- **FR-014**: The Customer Details header MUST match static_ui: no circle avatar, with the active/editing badge positioned next to the user name.
- **FR-015**: Gender on Customer Details MUST be editable using the same gender selector widget used in Add New User.
- **FR-016**: The "Save changes" button on Customer Details MUST persist edits and show success/error feedback.
- **FR-017**: Order History rows MUST NOT show view/edit/delete actions; instead the row MUST be tappable and navigate to the order details screen.
- **FR-018**: The Customer Details editing badge MUST NOT show a down arrow.

**Vendor Details (admin)**

- **FR-019**: The Vendor Details editing badge MUST NOT show a down arrow.
- **FR-020**: The vendor performance "last 30 days" filter MUST be removed/commented (it has no effect and is not needed).
- **FR-021**: The vendor performance graph MUST reflect the returned performance data.
- **FR-022**: Vendor Products rows MUST NOT show view/edit/delete actions; instead the row MUST be tappable and navigate to the add/edit product screen (as it currently routes).
- **FR-023**: The "Save changes" button on Vendor Details MUST persist edits and show success/error feedback.

**Vendor Products screen**

- **FR-024**: The Vendor Products screen layout/style MUST match static_ui.
- **FR-025**: The Vendor Products screen MUST use the shared product listing table (AppTable) with its built-in pagination; if static_ui did not use AppTable, AppTable MUST be used anyway.
- **FR-026**: The Vendor Products screen MUST show only an "Out of stock" indicator and MUST remove the "Low stock" indicator.
- **FR-027**: The Vendor Products screen search and filters MUST be functional.

**Vendor Add/Edit Product**

- **FR-028**: The Add/Edit Product screen MUST be fully functional (create and edit succeed with validation and feedback).
- **FR-029**: The "Collection" selector MUST be restored and placed above "Category"; Collection represents the chosen main category.
- **FR-030**: After a Collection is chosen, the "Category" selector MUST present the subcategories of that collection.

**Vendor Product Reviews**

- **FR-031**: The reviews flow MUST first present a product list, then show the selected product's reviews (matching the static_ui flow).
- **FR-032**: The product list in the reviews flow MUST use the shared product table (AppTable), overriding however static_ui rendered it, with a working search.
- **FR-033**: Product reviews MUST continue to be displayed as a paginated list.

**Vendor Store Profile**

- **FR-034**: Store Profile sections MUST represent the brand's assigned main categories (GET /brands/:brandId/categories).
- **FR-035**: Selecting a section MUST display that brand main category's products (not static products).
- **FR-036**: "Add section" MUST assign a platform main category to the brand (adding it to the brand's assigned main categories), not create a record via the separate `sections` endpoints.
- **FR-037**: The product "View details" button MUST navigate to the product's details.

**Vendor Edit Store Profile**

- **FR-038**: The "Assigned categories" section MUST be removed (store sections already represent the store's main categories).
- **FR-039**: The "Store Sections" section MUST adopt the same main-category selection behavior as Add New User (FR-005, FR-006, FR-007), and MUST remove the button next to "Add new section".
- **FR-040**: All buttons on Edit Store Profile MUST be functional.

**Dashboards (admin & vendor)**

- **FR-041**: The dashboard greeting MUST display the signed-in admin's or vendor's name.
- **FR-042**: The period control MUST keep its existing shape/style but show only the word "Monthly" with no arrow and MUST NOT be a dropdown.
- **FR-043**: The sales curve MUST be fluid and accurate using a shape-preserving (e.g., monotone) smoothing so it transitions cleanly between points and MUST NOT dip below zero or create negative-looking curvature for a no-sales month.
- **FR-044**: The chart's Y axis maximum MUST scale relative to the data so all values fit inside the chart (no hard-coded maximum of 100).

**Vendor Order Details**

- **FR-045**: The Vendor Order Details screen MUST show "Update state" and "Reject" buttons identical to the admin order details screen, with the same behavior.

**Login screen**

- **FR-046**: The language control on login MUST be tappable and toggle the app language between English and Arabic.
- **FR-047**: The forgot-password, reset-password, and create-account texts on login MUST be hidden (commented out) while non-functional.

**Sidebars (admin & vendor)**

- **FR-048**: The sidebar logo MUST be rendered white using a color filter on the SVG (not a color property).
- **FR-049**: The sidebar user-profile area MUST show the signed-in user's real data (admin or vendor).
- **FR-050**: The "System settings" entry MUST be hidden (commented out) in the admin sidebar.

**Profile screens (admin & vendor)**

- **FR-051**: The Address section MUST be hidden (commented out) on both Profile screens.

### Key Entities *(include if feature involves data)*

- **User**: A platform account with a role (Admin, Customer, Vendor/Brand Owner), a display name, contact details, and gender; surfaced in greetings, sidebar profile, and the user list.
- **Brand (Store)**: A vendor's store, owning a set of main categories ("store sections"), products, and store-profile attributes.
- **Main Category (Collection / Store Section)**: A top-level platform catalog grouping. A brand has a set of *assigned* main categories that serve as its "store sections" and as the selectable "collection" on a product.
- **Category (Subcategory)**: A child of a main category; chosen as a product's "category" after its collection is selected.
- **Product**: A catalog item belonging to a brand, classified by collection and category, carrying stock status (e.g., out of stock) and reviews.
- **Order**: A customer purchase with a state that can be updated or rejected; reachable from customer order history and from order details.
- **Return**: A return request shown on Process Returns with status/filters and detail content sourced from the API.
- **Review**: Customer feedback attached to a product, listed per product in a paginated list.
- **Performance Data**: Time-series figures (e.g., monthly sales) powering the dashboard and vendor-performance charts.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: An admin can successfully create all three user types (Vendor, Customer, Admin), with a 100% success rate for valid input across the three forms.
- **SC-002**: 100% of search fields on list/table screens filter their results, verified on every affected screen.
- **SC-003**: 100% of filter controls present on list/table screens change the displayed results when applied.
- **SC-004**: Process Returns (admin and vendor) shows only API-sourced data with zero static placeholder values, and the vendor view uses the contract-correct endpoint.
- **SC-005**: Saving edits on Customer Details and Vendor Details persists changes with confirmed success feedback in 100% of valid-edit attempts.
- **SC-006**: Tapping an order-history row reaches order details, and tapping a vendor-product row reaches add/edit product, with no view/edit/delete action buttons remaining on those rows.
- **SC-007**: Dashboard greetings show the signed-in user's name on every load, and the period control shows "Monthly" with no dropdown/arrow.
- **SC-008**: Across all data magnitudes, dashboard and vendor-performance charts render every data point inside the chart bounds (no clipping) with a relative Y maximum, and the curve never renders below zero.
- **SC-009**: The login language control switches between English and Arabic (including correct RTL layout) on every tap.
- **SC-010**: The vendor store-profile sections reflect the brand's actual main categories, with selecting a section showing that category's real products and "Add section" adding a main category.
- **SC-011**: Affected screens visually match the static_ui reference for the called-out layout/style elements (customer header, vendor products screen, product-reviews flow).

## Assumptions

- The signed-in user's identity (name, role, gender, contact) is already available from the existing authentication/profile data and can be reused for greetings, sidebar, and details screens.
- "Commenting out" forgot/reset password, create-account, system settings, and the address section means hiding them from the UI (preserving the code for later re-enablement), not deleting the underlying logic.
- The platform's main categories come from `GET /api/v1/categories` and a brand's assigned main categories from `GET /api/v1/brands/:brandId/categories`; the Categories sidebar section is the canonical place to edit them. Admin/Customer accounts are created via `POST /api/v1/admin/users` and vendors via `POST /api/v1/admin/brand-owners`.
- The shared product listing table (AppTable) with built-in pagination already exists and is the intended component for product lists.
- The admin order-details screen's "Update state" and "Reject" actions are the reference behavior to mirror on the vendor side.
- The v4.0 API contract (`report/used/mobile-dashboard-api-contracts v4.0.md`) is authoritative for endpoint selection, including the correct vendor returns endpoint.
- The static_ui project (`static_ui/`) is the authoritative reference for layout/style parity on the called-out screens; only layout/style is being corrected, not the data shown.
- Charts use the existing charting approach; only curve interpolation/smoothing and Y-axis scaling behavior change.
- Language selection persists across the session and applies RTL for Arabic per existing localization support.
