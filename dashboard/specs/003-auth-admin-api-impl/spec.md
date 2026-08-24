# Feature Specification: Auth (Login) and Admin API Integration

**Feature Branch**: `003-auth-admin-api-impl`  
**Created**: 2026-06-13  
**Status**: Draft  
**Input**: User description: "Implement the auth (login only, others commented) and admin APIs, adapting existing UI to match API contracts — renaming fields, commenting out UI elements not supported by the API (with TODO markers), rather than creating new components."

---

## Clarifications

### Session 2026-06-13

- Q: How should the app respond when any API call returns 401 (token expired or missing)? → A: A global interceptor catches any 401 response, clears the stored token, and auto-redirects to the login screen — no per-screen session handling needed.
- Q: What happens when a `customer` role successfully authenticates on the dashboard login? → A: Treat as invalid access — show the same generic error banner as wrong credentials ("Invalid email or password"); do not expose a role-specific message.
- Q: Are vendor-specific APIs (vendor dashboard stats, vendor orders, vendor products, vendor reviews, vendor returns) in scope for this feature? → A: Explicitly out of scope — deferred to a future feature; vendor screens continue showing mock/stub data after this feature ships.

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Admin Login with Real Backend (Priority: P1)

An admin user enters their email and password on the Login screen. The system authenticates against the real backend. On success, the dashboard routes them to the Admin or Vendor dashboard based on the returned role. On failure, an inline error message appears without leaving the screen.

**Why this priority**: Login is the single gate to every feature in the dashboard. No other API integration is usable until auth works end-to-end.

**Independent Test**: Can be fully tested by opening the login screen, entering valid/invalid credentials, and confirming correct routing or error display.

**Acceptance Scenarios**:

1. **Given** a valid admin or super_admin email/password, **When** the user submits the form, **Then** the system authenticates, stores the token securely, and routes to the Admin Dashboard.
2. **Given** a valid brand-owner email/password, **When** the user submits the form, **Then** the system authenticates and routes to the Vendor Dashboard.
3. **Given** invalid credentials, **When** the user submits, **Then** an inline error banner appears with the server's error message and no navigation occurs.
4. **Given** the form is submitted while a request is in-flight, **When** the result arrives, **Then** the loading indicator disappears and the correct state is shown.
5. **Given** a valid customer email/password, **When** the user submits, **Then** the system shows the same generic "Invalid email or password" error banner — no role-specific message is exposed and no navigation occurs.

---

### User Story 2 — Admin Dashboard Statistics (Priority: P2)

An authenticated admin opens the Admin Dashboard. The screen fetches real-time stats (total users, orders, revenue, active vendors, status breakdown) and a sales chart from the backend and displays them.

**Why this priority**: The dashboard overview is the first screen admins see after login; it must show real data to validate the entire auth-to-dashboard flow.

**Independent Test**: Can be fully tested by logging in as admin and confirming stat cards and chart reflect live data, with a loading state during fetch and an error state with retry on failure.

**Acceptance Scenarios**:

1. **Given** a logged-in admin, **When** the dashboard screen loads, **Then** stat cards show live `totalUsers`, `totalOrders`, `totalRevenue`, `activeVendors`, and `statusBreakdown`.
2. **Given** a logged-in admin, **When** the dashboard loads, **Then** the sales chart renders data points from the live chart endpoint.
3. **Given** the API is unreachable, **When** the dashboard loads, **Then** an error state with a retry action is shown instead of empty cards.

---

### User Story 3 — Admin Users Management (Priority: P3)

An admin navigates to Users Management. The screen shows live user stats, a paginated and searchable users table with role filtering, and the ability to navigate to vendor or customer detail pages. Admins can also create new users (admin, customer) and new vendors (brand owner + brand).

**Why this priority**: User management is a core admin responsibility and exercises multiple list and stats endpoints.

**Independent Test**: Can be fully tested by navigating to the Users screen, searching, verifying the table reflects live data, and tapping through to a detail page.

**Acceptance Scenarios**:

1. **Given** a logged-in admin, **When** Users Management loads, **Then** stat cards show live `totalCustomers`, `totalBrandOwners`, `totalAdmins`, and `newRegistrations`.
2. **Given** the users table is loaded, **When** the admin types in the search box, **Then** the table filters by full name, email, or phone number.
3. **Given** the users table is loaded, **When** the admin applies a role filter, **Then** only users matching that role appear.
4. **Given** the users table is loaded, **When** the admin taps a row, **Then** they navigate to the Vendor Details or Customer Details screen for that user.
5. ~~**Given** the admin fills the "Add New User" form and selects a role, **When** they submit, **Then** the correct create endpoint is called for that role.~~ *(Deferred — see FR-012. Submit action is a TODO stub in this feature.)*

---

### User Story 4 — Admin Vendor Details (Priority: P4)

An admin taps a vendor in the users table and lands on the Vendor Details screen. The screen shows vendor profile info, performance stats, a revenue chart, and the vendor's product list — all sourced from live APIs.

**Why this priority**: Vendor oversight is a key admin function; it also validates that `brandId` from the vendor response correctly chains to product API calls.

**Independent Test**: Can be fully tested by navigating to a vendor detail page and confirming all panels (info, stats, revenue chart, products) populate from live data.

**Acceptance Scenarios**:

1. **Given** an admin taps a vendor row, **When** the Vendor Details screen loads, **Then** it shows the vendor's profile including the brand name from the `brand` object in the response.
2. **Given** the vendor details load, **When** the stats panel renders, **Then** it shows `totalOrders`, `totalRevenue`, `totalProducts`, `avgRating`, and `returnCount` from the stats endpoint.
3. **Given** the vendor details load, **When** the revenue chart renders, **Then** it shows time-series data from the revenue chart endpoint.
4. **Given** the vendor details load, **When** the products panel renders, **Then** it fetches products using the `brandId` extracted from the vendor response.

---

### User Story 5 — Admin Customer Details (Priority: P5)

An admin taps a customer in the users table and views the Customer Details screen with real profile data, order stats, paginated order history, and an activity feed.

**Why this priority**: Customer oversight completes the user management feature set.

**Independent Test**: Can be fully tested by navigating to a customer detail page and confirming all panels populate from live data.

**Acceptance Scenarios**:

1. **Given** an admin taps a customer row, **When** Customer Details loads, **Then** profile info, `totalOrders`, `totalSpent`, and stat breakdown are displayed from live endpoints.
2. **Given** the customer details load, **When** the order history table renders, **Then** paginated orders with brand name and item count appear.
3. **Given** the customer details load, **When** the activity feed renders, **Then** events (order placed, review added) appear in reverse-chronological order.

---

### User Story 6 — Admin Orders Management (Priority: P6)

An admin views the Orders Management screen with a live list of platform orders. They can search, sort, and filter by status, then navigate to a full order detail with timeline history and update the order status.

**Why this priority**: Order management is a daily operation; status updates are time-sensitive.

**Independent Test**: Can be fully tested by loading the orders list, searching, filtering, opening an order, and updating its status.

**Acceptance Scenarios**:

1. **Given** a logged-in admin, **When** the Orders list loads, **Then** it shows paginated live orders with tracking ID, customer, brand, total, and status.
2. **Given** the orders list is loaded, **When** the admin searches or sorts, **Then** the table refreshes using the corresponding query params.
3. **Given** an order row is tapped, **When** Order Details loads, **Then** it shows full order info, items, shipping address, and `timeline[]` milestones.
4. **Given** an order is in a valid state, **When** the admin updates its status, **Then** the transition is applied and the UI reflects the new status immediately.

---

### User Story 7 — Admin Returns Management (Priority: P7)

An admin views a paginated list of all returns and issues across the platform, can filter by status and type, open a detail view, and update the issue status with an optional note.

**Why this priority**: Returns oversight requires all issues to be surfaced with filtering; status transitions are a key admin action.

**Independent Test**: Can be fully tested by loading the returns list, filtering, opening a detail, and transitioning a status.

**Acceptance Scenarios**:

1. **Given** a logged-in admin, **When** the Returns screen loads, **Then** it shows paginated issues with ticket number, type, status, and customer context.
2. **Given** the returns list is loaded, **When** the admin applies a status or type filter, **Then** only matching issues appear.
3. **Given** an issue row is tapped, **When** issue detail loads, **Then** order item details, notes, attachment URLs, and an admin note field are shown.
4. **Given** an issue in `submitted` status, **When** the admin updates it, **Then** valid transitions (`submitted → under_review | rejected`) are applied and the UI reflects the new status.

---

### User Story 8 — Admin System Settings (Priority: P8)

An admin (or super admin) views and updates system-level configuration including shipping fees, tax, support contacts, payment method toggles, and notification toggles.

**Why this priority**: Settings correctness affects the whole platform; `PATCH` access is restricted to `super_admin`.

**Independent Test**: Can be fully tested by loading settings, changing a value, saving, and confirming the response updates the UI.

**Acceptance Scenarios**:

1. **Given** a logged-in admin, **When** System Settings loads, **Then** current config is fetched and displayed.
2. **Given** the admin updates a setting and saves, **When** the call succeeds, **Then** a success notification is shown.
3. **Given** the logged-in user is not `super_admin`, **When** they attempt to save, **Then** a 403 error is surfaced gracefully.

---

### User Story 9 — Shared Edit Profile and Change Password (Priority: P9)

Any authenticated user (admin or vendor) can view their profile, update their name, phone, and avatar, and change their password. All changes persist to the backend.

**Why this priority**: Profile management is shared infrastructure; avatar upload also validates the uploads endpoint.

**Independent Test**: Can be tested independently by navigating to Edit Profile, updating a field, and confirming the change persists.

**Acceptance Scenarios**:

1. **Given** a logged-in user navigates to Edit Profile, **When** the screen loads, **Then** current profile data is pre-filled from the profile endpoint.
2. **Given** the user changes a field and saves, **When** the update call succeeds, **Then** a success indicator appears and the form reflects saved values.
3. **Given** the user uploads an avatar, **When** the upload succeeds, **Then** the returned URL is passed to the profile update call.
4. **Given** the user changes their password, **When** the change-password call succeeds, **Then** success is confirmed and the form clears.

---

### Edge Cases

- What happens when the auth token is absent or expired when hitting a protected endpoint? A global interceptor detects the 401 response, clears the stored token, and automatically redirects to the login screen — no individual screen handles session expiry independently.
- What happens if a vendor's `brandId` is missing from the vendor response? The products panel should show an empty or error state rather than crash.
- What happens if an admin attempts a forbidden status transition (e.g. `delivered → pending`)? The API error response should be shown as a readable error, not a crash.
- What happens when `super_admin`-only settings are updated by a regular `admin`? The 403 response should be shown as a descriptive error message.
- What happens when a paginated list is empty? An empty-state placeholder should appear in the table instead of a blank space.
- What happens when an upload fails before the profile update is called? The user should see an upload-specific error and not lose their other form edits.

---

## Requirements *(mandatory)*

### Functional Requirements

**Auth (Login Only)**

- **FR-001**: The system MUST replace the stub login logic with a real call to the login endpoint using the email and password from the existing form controllers.
- **FR-002**: On successful login, the system MUST store the returned JWT token in secure local storage and use the `role` field in the response to route: `admin` and `super_admin` → Admin Dashboard; `brand_owner` → Vendor Dashboard; any other role (including `customer`) MUST be treated as unauthorized access and shown the generic "Invalid email or password" error banner without navigation.
- **FR-003**: On login failure, the system MUST surface the server's error message in the existing inline error banner without navigating away.
- **FR-004**: All other auth flows (Create Account, Forgot Password, OTP Verification, New Password) MUST remain as stub implementations; their Cubit call sites and navigation entry points MUST be marked with `// TODO:` comments indicating they await real API integration.

**Data Layer Architecture**

- **FR-005**: Every feature MUST have a Retrofit API service, `@JsonSerializable` response models, and a concrete repository; domain layer is omitted where there is no business logic.
- **FR-006**: All repositories MUST return `Either<ApiErrorHandler, T>`; errors MUST be produced by calling `ApiErrorHandler.handle(e)` in the catch block and returning `Left(result)`; no bare `try/catch` without an `ApiErrorHandler`, and no separate Failure wrapper classes. The Cubit accesses the error message via `error.apiErrorModel.errorMessage`.
- **FR-007**: The bearer token MUST be injected into all protected requests via a Dio interceptor, not manually per call. The same interceptor MUST detect any 401 Unauthorized response, clear the stored token from local storage, and automatically redirect to the login screen — no per-screen session-expiry handling is needed or permitted.

**Admin Dashboard**

- **FR-008**: The Admin Dashboard screen MUST fetch and display live stats (total users, orders, revenue, active vendors, status breakdown) with period selection, defaulting to monthly.
- **FR-009**: The Admin Dashboard screen MUST fetch and render live sales chart data.

**Admin Users Management**

- **FR-010**: The Users Management screen MUST load user stats and populate stat cards (`totalCustomers`, `totalBrandOwners`, `newRegistrations`). The `totalAdmins` field is absent from the `GET /admin/users/stats` response — the corresponding stat card MUST be commented out with a `// TODO(#<issue>): populate when totalAdmins added to API` stub. The existing "Suspended Users" card also has no API equivalent and MUST be commented out with a `// TODO(#<issue>):` stub per the UI adaptation rule.
- **FR-011**: The users table MUST paginate with real data and support search, role filter, and sort query params wired to the existing UI controls.
- **FR-012**: *(Deferred — no user or vendor creation endpoints are in scope for this feature.)* The "Add New User" form UI MUST remain visible but its submit action MUST be a `// TODO(#<issue>): Wire to user/vendor creation endpoint when API is available` stub that performs no network call. No Retrofit method, repository method, or model for user creation is to be implemented in this feature.

**Admin Vendor Details**

- **FR-013**: The Vendor Details screen MUST fetch vendor profile, extract `brandId` from the response, and use it for subsequent product and revenue calls.
- **FR-014**: Vendor stats and revenue chart MUST be sourced from their respective dedicated endpoints.
- **FR-015**: Vendor products MUST be fetched using the `brandId` extracted in FR-013.

**Admin Customer Details**

- **FR-016**: The Customer Details screen MUST fetch profile data, stats, paginated order history, and activity feed from their respective endpoints.

**Admin Orders Management**

- **FR-017**: The Orders list MUST paginate with real data and support status, search, and sort query params.
- **FR-018**: Order stats MUST populate any summary indicators on the orders screen.
- **FR-019**: Order Detail MUST fetch the full order and render the `timeline[]` array in the existing timeline widget.
- **FR-020**: The admin MUST be able to update order status; valid transitions MUST be enforced and invalid ones surfaced as readable errors.

**Admin Returns Management**

- **FR-021**: The Returns list MUST paginate with real data and support status and type filters.
- **FR-022**: Return Detail MUST fetch the full issue record.
- **FR-023**: The admin MUST be able to update issue status with an optional admin note; valid transitions MUST be enforced.

**Admin Settings**

- **FR-024**: Settings MUST load from the backend and be updatable via the settings endpoint.
- **FR-025**: Payment method toggles MUST call the payment-methods settings endpoint.
- **FR-026**: Notification toggles MUST call the notification settings endpoint.

**Shared Profile**

- **FR-027**: Edit Profile MUST load current profile data and save changes via the profile endpoints.
- **FR-028**: Avatar upload MUST use the image upload endpoint and pass the returned URL to the profile update call.
- **FR-029**: Change Password MUST call the change-password endpoint.

**UI Adaptation Rule (Constitution Addition)**

- **FR-030**: When a UI field or widget has no corresponding API field and cannot be mapped to any available data, it MUST be commented out in-place (not deleted) with a `// TODO:` comment above it explaining the deferral. No new widgets are to be created; only existing widgets are renamed, reused, or commented.
- **FR-031**: When a UI field label does not match the API field name, the label text MUST be updated to match the API expectation rather than wrapping or duplicating the widget.

### Key Entities

- **User**: An authenticated actor on the platform. Key attributes: unique ID, full name, email, phone number, gender, date of birth, role (admin, super_admin, brand_owner, customer), avatar URL, timestamps.
- **Brand (Store)**: A vendor's storefront. Key attributes: unique ID, localised name and description, logo URL, cover URL, main category assignments. Belongs to a brand owner user.
- **Order**: A purchase transaction. Key attributes: unique ID, tracking ID, status, line items with variant details, subtotal, shipping cost, total, shipping address, customer reference, brand reference, and a timeline of status transitions.
- **Issue (Return/Damage Claim)**: A post-purchase complaint on an order. Key attributes: unique ID, ticket number, type (return request, damaged item, etc.), status (submitted, under_review, resolved, rejected), notes, attachment image URLs, optional admin note.
- **AdminSettings**: Platform-wide configuration. Key attributes: shipping fee, free shipping threshold, tax percentage, support phone, support email.
- **DashboardStats**: Aggregated platform metrics for a selected time period. Varies by viewer role (admin vs vendor).
- **SalesChartPoint**: A date-bucketed data point representing sales value and order count for a period.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Login completes — token stored, correct dashboard rendered — within 3 seconds on a standard connection, measured from button tap to dashboard display.
- **SC-002**: All admin screens display live data on first load with zero hardcoded or stub values remaining in shipped code.
- **SC-003**: Every data-fetching screen shows a loading indicator while a request is in-flight and a descriptive error with a retry action when the request fails — no screen silently shows an empty state.
- **SC-004**: *(Deferred — vendor and user creation APIs are out of scope for this feature; see FR-012.)* Admin can view, search, and filter the vendor and user lists, and navigate to vendor/customer detail screens, without errors.
- **SC-005**: All status-update actions (orders, returns) reflect the new status in the UI within 2 seconds of the action confirming, without requiring a manual page refresh.
- **SC-006**: Zero screens crash on API errors; all 4xx and 5xx responses are surfaced as readable messages to the user.
- **SC-007**: All auth flows other than login remain clearly deferred — their entry points are commented with `// TODO:` markers and do not reach the real API.

---

## Assumptions

- **Out of scope:** All vendor-specific API endpoints (`GET /vendor/dashboard/stats`, `GET /vendor/dashboard/sales-chart`, `GET /brands/:brandId/orders`, `GET /brands/:brandId/products`, `GET /brands/:brandId/reviews`, `GET /brands/:brandId/issues`, `GET /brands/:brandId/orders/:orderId`, `PUT /brands/:brandId`, and related endpoints) are deferred to a future feature. After this feature ships, all vendor-facing screens (Vendor Dashboard, Vendor Orders, Vendor Products, Vendor Store Profile, Vendor Reviews, Vendor Returns) continue to display mock/stub data.
- The backend base URL and API version prefix are already configured in the shared network constants file; no new environment setup is required for this feature.
- The shared HTTP client will be updated to inject the stored JWT token into all protected requests via an interceptor, eliminating the need to attach it manually in each call.
- The existing shared preferences helper is sufficient for token storage; no additional secure-storage library is introduced in this feature.
- The Create Account screen remains navigable from the Login screen but its submit action stays as a stub; the admin dashboard does not support self-registration.
- The Forgot Password, OTP Verification, and New Password screens remain reachable but their submit actions stay as stubs with `// TODO:` markers.
- Categories fetched from the categories endpoint use `content.en.name` by default; localisation switching is out of scope for this feature.
- The `brandId` needed for vendor-scoped product calls is obtained at runtime from the admin vendor detail response; it is not stored separately in local storage.
- Pagination defaults to page 1, limit 10 unless the user interacts with the pagination controls, matching backend defaults.
- The existing `OrderProgressTimeline` widget accepts a list of status-and-timestamp pairs and is compatible with the `timeline[]` shape returned by the order detail endpoint.
- The "Suspended Users" stat card in the Users Management screen has no backend equivalent in the current API and will be commented out with a `// TODO:` marker per FR-030.
- A period selector on dashboard screens will default to `monthly`; period-picker UI interaction is not in scope unless already present in the existing widgets.
- The `super_admin` restriction on settings write operations will be enforced by the backend; the UI will surface the resulting 403 as an error message and is not expected to hide the controls based on role.
