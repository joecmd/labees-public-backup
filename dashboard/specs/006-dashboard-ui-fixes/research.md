# Phase 0 Research: Dashboard UI & Functional Fixes

All open technical questions resolved below. The three product-level ambiguities were already settled in the spec's Clarifications session (sections = assigned main categories; search = server-side; curve = fluid but never below zero). This document records the resulting technical decisions.

---

## R1. Sales chart — fluid curve that never dips below zero

**Decision**: In `core/widgets/sales_performance_chart.dart`, keep `isCurved: true` but add `preventCurveOverShooting: true` to each `LineChartBarData`. This switches fl_chart's cubic interpolation to a shape-preserving (monotone-like) mode that does not overshoot below the data's local minimum, so a drop to a zero-sales month curves down smoothly to 0 without bowing negative.

**Rationale**: The current `curveSmoothness: 0.45` Catmull-Rom-style curve overshoots, producing the "looks negative" artifact the user rejected. `preventCurveOverShooting` is fl_chart's built-in remedy and keeps the line fluid. Reducing smoothness alone would make the line less fluid (rejected).

**Alternatives considered**: (a) `isCurved: false` straight segments — rejected, not fluid; (b) manual monotone-cubic spot resampling — rejected, unnecessary given the built-in flag; (c) clamp Y values at render — rejected, distorts data.

## R2. Sales chart — relative Y maximum (remove hardcoded 100)

**Decision**: Replace `maxY: 100` with a computed value: `maxY = niceCeil(maxOfAllSpots * 1.15)` where `niceCeil` rounds up to a readable step (e.g., nearest 10/50/100/1000 depending on magnitude). Keep `minY: 0`. Derive `horizontalInterval` from `maxY / 4` instead of the fixed `25`. The cubits should pass **real** values instead of the current "normalised 0–100" spots; the widget computes scale from whatever it receives, falling back to demo data when `salesSpots == null`.

**Rationale**: FR-044 / SC-008 require all points to fit with no clipping at any magnitude. Computing from data guarantees fit and removes the implicit 0–100 normalization that loses real figures. The 1.15 headroom prevents the top point from touching the chart edge.

**Alternatives considered**: Keep normalization to 0–100 — rejected (FR-044 explicitly forbids fixed max and the values displayed should be real). Auto-scale via fl_chart alone — fl_chart has no true auto-max, so explicit computation is required.

## R3. Sales chart — period control: static "Monthly", no dropdown/arrow

**Decision**: Remove the `PopupMenuButton` branch entirely; always render the existing `else` branch (a plain `Container` showing localized "Monthly" with no arrow icon). Drop the `selectedPeriod`/`onPeriodChanged` params from call sites (admin & vendor dashboards) so the widget no longer behaves as a dropdown.

**Rationale**: FR-042 says keep shape/style but no arrow and not a dropdown. The static container already matches the desired look; the arrow lives only in the popup branch.

**Alternatives considered**: Disable the popup but keep the arrow — rejected (arrow must go).

## R4. Server-side search & filters for paginated lists

**Decision**: Route search input through the Cubit to the list endpoint's query parameter, then reset pagination. Concretely:
- Add a `search` (and relevant filter) query param to the affected Retrofit service methods where the v4.0 contract supports it (e.g., `GET /admin/users`, `GET /admin/orders`, `GET /products`, `GET /brands/:brandId/products`, issues endpoints with `status`/`type`).
- Debounce the search field (~300–400 ms) in the widget; on change call a Cubit method that updates the query and **refreshes the PagingController / re-requests page 1**.
- For `infinite_scroll_pagination`, call `pagingController.refresh()` so the page-request callback picks up the new query.
- Where an endpoint genuinely has no search param, filter the currently loaded items client-side (documented fallback per spec).

**Rationale**: Clarified answer = server-side. Client-side filtering of a paginated list only filters the loaded page and is incorrect. The contract exposes query params on the relevant list endpoints.

**Alternatives considered**: Pure client-side — rejected (wrong for pagination). Separate search endpoints — none defined in contract.

**Pagination pattern note (maintainer-confirmed)**: AppTable's built-in page-pagination (`app_table_pagination_row.dart`) is the sanctioned pattern for data tables in this feature (US6 vendor products, US8 reviews product list). It satisfies Constitution VI's bounded-page intent for tables; `infinite_scroll_pagination` continues to be used for non-table unbounded lists (e.g., the paginated reviews list).

## R5. "Store sections" = brand assigned main categories

**Decision**: Treat store sections as the brand's **assigned main categories**, NOT the `/brands/:brandId/sections` endpoints.
- **Read** sections from `GET /api/v1/brands/:brandId/categories` (level-0 assigned main categories — confirmed v2.0 behavior in contract).
- **Source of selectable options** = platform main categories from `GET /api/v1/categories` (filter to level 0 / main).
- **Add section / assign** = update the brand's `categoryIds` (via `PUT /api/v1/brands/:brandId`, or the brand create payload's `categoryIds` during vendor creation).
- **"Manage categories" button** → `context.go(CategoriesManagementScreen.routePath)` (Categories sidebar section). Remove the per-row pen icon.
- **Selecting a section in Store Profile** → load that main category's products via the products endpoint filtered by category (`GET /brands/:brandId/products` or `GET /products` with category filter).

**Rationale**: Matches the clarified product decision and the contract's note that brand categories are explicitly assigned main categories. Avoids introducing the parallel `sections` concept the UI does not need.

**Alternatives considered**: Use `/sections` endpoints — rejected per clarification. Derive sections from products — rejected (contract changed away from this in v2.0).

## R6. Vendor creation — wiring all three user types

**Decision**:
- **Admin / Customer**: `POST /api/v1/admin/users` with `role: "admin"` or `role: "customer"`. Add `AdminUserCreateRequestModel` / `CustomerUserCreateRequestModel` (or one `CreateUserRequestModel` with a `role` field) in `users/data/models/`, a `createUser` repo+service method, and `users_cubit` triads. Replace the placeholder snackbars in `add_new_user_screen.dart`.
- **Vendor**: keep existing `createVendorWithBrand`, but populate `brandRequest.categoryIds` from the selected main categories (R5) instead of the current `const []`.
- All three: validate via `GlobalKey<FormState>` in the widget before calling the Cubit; show success via `AppNotifications`/`AppDialogs`, then `context.go(UsersManagementScreen.routePath)`.

**Rationale**: Endpoints confirmed in contract; the screen already has the form scaffolding and a partial vendor path to mirror.

**Alternatives considered**: One generic endpoint for all three — not available (vendors use `/admin/brand-owners`).

## R7. "Comment out" mechanics (UI-deferral exception)

**Decision**: For every "comment the …" request (login forgot/reset/create-account, sidebar System Settings, profile Address section, vendor 30-day performance filter, edit-store assigned-categories section), comment the widget block in place and add a `// TODO(#006):` line directly above explaining the reason (non-functional feature / no API backing / redundant per sections). Preserve full code in comments per Constitution V & VII.

**Rationale**: Constitution forbids silent deletion of static UI; the UI-deferral exception is the sanctioned mechanism.

**Alternatives considered**: Delete the code — forbidden by constitution.

## R8. Customer/Vendor Details — Save changes scope (deferred item resolved)

**Decision**:
- **Customer Details save** → `PUT /api/v1/admin/customers/:customerId` with the editable fields (name, phone, gender, etc., per `customer_detail_model`). Gender uses the reused Add-New-User gender selector.
- **Vendor Details save** → `PUT /api/v1/admin/brand-owners/:brandOwnerId` for owner fields (fullName, phoneNumber). Brand-level fields, if edited on this screen, go to `PUT /api/v1/brands/:brandId`. The screen's existing editable fields determine which calls fire; if both owner and brand fields are editable, the save performs both and reports combined success/error.

**Rationale**: Matches contract payloads. The screen's current editable fields are the scope boundary; no speculative fields added.

**Alternatives considered**: Single endpoint for both owner+brand — not available.

## R9. Row-tap navigation (remove view/edit/delete actions)

**Decision**: In `customer_order_history_table.dart` and `vendor_products_table.dart`, remove the action-button column and wrap each row in an `InkWell`/`onTap`:
- Order row → `OrderDetailsScreen.routePath` (with order id).
- Vendor product row → `AddEditProductScreen` route (as it currently routes, with product id).
Reviews product list and vendor products screen rows similarly tap-through.

**Rationale**: FR-017, FR-022; preserves the table structure (Principle VII) while changing interaction.

## R10. Reviews flow — product list first, then reviews

**Decision**: `products_reviews_screen.dart` lists products in an **AppTable** (overriding however static_ui rendered them) with server-side search; tapping a product navigates to `product_review_detail_screen.dart`, which keeps the existing paginated reviews list (`infinite_scroll_pagination`). Wire both via `reviews_cubit` concern triads (products list vs reviews list).

**Rationale**: FR-031..033 and static_ui flow.

## R11. Vendor Order Details — admin-equivalent actions

**Decision**: Reuse the admin order-details action UI (`order_details_widgets.dart` Update-state + Reject) on the vendor order details path, wired to the vendor status endpoint `PATCH /api/v1/brands/:brandId/orders/:orderId/status`. Present identically (same widget, same styling).

**Rationale**: FR-045; the admin widget is the reference. Reuse rather than duplicate (Principle X).

---

## Cross-cutting confirmations

- **Localization**: every new visible string ("Monthly", "Manage categories", empty-state messages, success/error copy) gets `ar`/`en` keys, then regenerate `locale_keys.g.dart`.
- **Enums**: any new finite-set field (e.g., user `role` for create) uses an enum in `core/helpers/constants.dart` with `@JsonValue`.
- **Code generation**: after model/request/state/localization changes, run `build_runner` and the easy_localization generators.
- **File length**: screens approaching 300 lines (e.g., `add_new_user_screen.dart` at 815 lines already exceeds it) — extract new logic into `presentation/widgets/` rather than inflating the screen; pre-existing over-length is noted as tech debt but new code must not worsen it without extraction.

**All NEEDS CLARIFICATION resolved → ready for Phase 1.**
