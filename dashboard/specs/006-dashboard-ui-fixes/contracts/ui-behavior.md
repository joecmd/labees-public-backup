# Contract: UI / Interaction Behavior per Screen

Behavioral contracts for the changed screens. "Preserve structure" = Constitution Principle VII (wire values, not layout). Each item lists the trigger → expected observable outcome (acceptance-test ready).

## Login (`auth/.../login_screen.dart`) — US12

- Tap language control → `context.setLocale(...)` toggles ar↔en; layout flips RTL/LTR; selection persists (SharedPreferences via easy_localization). [FR-046]
- Forgot-password, reset-password, create-account text/links commented out in place with `// TODO(#006):` (non-functional). [FR-047]

## Sidebars (`admin_sidebar.dart`, `vendor_sidebar.dart`) — US13

- Logo SVG rendered white via `colorFilter: ColorFilter.mode(white, srcIn)` (not `color:`). [FR-048]
- Profile area binds signed-in user's name/role/avatar from profile data. [FR-049]
- Admin sidebar "System Settings" entry commented out with `// TODO(#006):`. [FR-050]

## Dashboards (`admin_dashboard_screen.dart`, `vendor_dashboard_screen.dart`) — US10

- Greeting renders signed-in user name; fallback to role label if name absent. [FR-041]
- `SalesPerformanceChart` shows static localized "Monthly" (no arrow, not a dropdown). [FR-042]
- Curve fluid, never below zero (`preventCurveOverShooting: true`). [FR-043]
- Y max relative to data; all points fit, no clipping. [FR-044]

## Profile (`edit_profile_screen.dart` / `manage_addresses_section.dart`) — US14

- Address section commented out in place with `// TODO(#006):`; rest of profile intact. [FR-051]

## Add New User (`add_new_user_screen.dart`) — US1, US2

- Customer submit → validate → `createUser(role: customer)` → success notification → `go(UsersManagement)`. [FR-001, FR-004]
- Admin submit → validate → `createUser(role: admin)` → success → navigate. [FR-002, FR-004]
- Vendor submit → validate → `createVendorWithBrand` with `categoryIds` from selected sections → success → navigate. [FR-003, FR-005]
- Store Sections step: options = platform main categories; selection persists to `categoryIds`; "Manage products" relabeled "Manage categories" → `go(CategoriesManagement)`; per-row pen icon removed. [FR-005, FR-006, FR-007]
- Invalid input → field validation errors, no API call. [FR-004]

## Customer Details (`customer_details_screen.dart` + widgets) — US5

- Header matches static_ui: no circle avatar; active/editing badge beside name; badge has no down arrow. [FR-014, FR-018]
- Gender editable via the reused Add-New-User gender selector. [FR-015]
- Save changes → `PUT /admin/customers/:id` → success/error feedback; values preserved on error. [FR-016]
- Order History rows: no view/edit/delete; row `onTap` → `OrderDetailsScreen`. [FR-017]
- Order History search → server-side filter, paging refresh. [FR-008]

## Vendor Details (`vendor_details_screen.dart` + widgets) — US5

- Editing badge: no down arrow. [FR-019]
- Performance "last 30 days" filter commented out (`// TODO(#006):`). [FR-020]
- Performance graph binds `GET .../revenue` data (relative scale, no overshoot). [FR-021]
- Vendor Products rows: no view/edit/delete; row `onTap` → add/edit product. [FR-022]
- Vendor Products search → server-side. [FR-008]
- Save changes → `PUT /admin/brand-owners/:id` (+ brand if applicable) → feedback. [FR-023]

## Process Returns (`process_returns_screen.dart`, `vendor_returns_screen.dart`) — US4

- Cards + return detail bind API models (no static placeholders); loading/error/empty per Principle VIII. [FR-010]
- Search → server-side filter. [FR-011]
- Filters (status/type) → applied via query params. [FR-012]
- Vendor uses `GET /brands/:brandId/issues`. [FR-013]

## Vendor Order Details (`order_details_screen.dart` / `vendor_orders_screen.dart`) — US11

- Update-state + Reject buttons shown identically to admin; wired to vendor status PATCH. [FR-045]

## Vendor Products screen (`manage_products_screen.dart` + `product_listing_table.dart`) — US6

- Layout matches static_ui; uses AppTable with pagination. [FR-024, FR-025]
- Only "Out of stock" indicator; "Low stock" removed everywhere. [FR-026]
- Search + filters functional (server-side). [FR-027]

## Add/Edit Product (`add_edit_product_screen.dart`) — US7

- "Collection" (main category) selector above "Category"; choosing collection populates category (subcategories). [FR-029, FR-030]
- Full create/update works with validation + feedback. [FR-028]

## Product Reviews (`products_reviews_screen.dart`, `product_review_detail_screen.dart`) — US8

- First screen: products in AppTable with working search. [FR-031, FR-032]
- Select product → reviews screen with paginated reviews list. [FR-033]

## Store Profile (`store_profile_screen.dart`) — US9

- Sections = brand assigned main categories. [FR-034]
- Select section → that category's real products. [FR-035]
- "Add section" → assign a platform main category to brand. [FR-036]
- Product "View details" → product details navigation. [FR-037]

## Edit Store Profile (`edit_store_profile_screen.dart` + `edit_store_profile_sections.dart`) — US9

- "Assigned categories" section commented out/removed (redundant). [FR-038]
- Store Sections behaves like Add New User (main-category selection, "Manage categories" nav, no pen); button next to "Add new section" removed. [FR-039]
- All buttons functional. [FR-040]

## Cross-cutting

- Every wired screen: loading (`CircularProgressIndicator(AppColors.mainDarkBlueColor)`), screen-level error (`ErrorRetryWidget`), item-level error/success (`AppDialogs`/`AppNotifications`), empty state (localized). [Principle VIII]
- All new strings localized (ar/en); all dimensions via screenutil; colors/styles from theme.
