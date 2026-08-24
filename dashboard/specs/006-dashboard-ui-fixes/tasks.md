---
description: "Task list for Dashboard UI & Functional Fixes"
---

# Tasks: Dashboard UI & Functional Fixes

**Input**: Design documents from `/specs/006-dashboard-ui-fixes/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Excluded from this task list per maintainer direction. (Constitution IV testing standards are deferred for this feature; if tests are added later they should cover the changed Cubits and P1 flows.)

**Organization**: Tasks grouped by user story (US1–US14) in priority order (P1 → P3) for independent implementation.

**Comment-out convention**: All "comment the …" tasks use the Constitution V/VII UI-deferral exception — comment the block in place, keep full code, add a `// TODO(#006):` line directly above explaining the reason. Replace `#006` with the real tracking issue number if one is filed.

**Pagination note**: AppTable's built-in page-pagination (`core/widgets/app_table_pagination_row.dart`) is the **maintainer-confirmed** sanctioned pattern for data tables in this feature (US6/US8) and does not require `infinite_scroll_pagination`.

## Path Conventions

Flutter feature-first Clean Architecture. Paths are repo-root-relative under `lib/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Clean baseline and localization scaffolding

- [X] T001 Establish clean baseline: run `flutter pub get`, `flutter pub run build_runner build --delete-conflicting-outputs`, and `flutter analyze` to confirm zero pre-existing errors before changes
- [X] T002 [P] Add English localization keys for new strings (e.g., "Monthly", "Manage categories", create/save success+error copy, empty-state messages) in `assets/langs/en.json` and regenerate keys via `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization`

**Checkpoint**: Project builds clean; new key namespace available.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Cross-story infrastructure that multiple user stories depend on

**⚠️ CRITICAL**: Complete before starting dependent user stories

- [X] T003 [P] Verify/add enums `UserRole` (admin/customer/brandOwner), `Gender`, `IssueStatus`, `IssueType` — each variant annotated with `@JsonValue('...')` — in `lib/core/helpers/constants.dart` (used by US1, US4, US5)
- [X] T004 Ensure platform main categories + subcategories are fetchable: confirm/add `GET /categories` methods in `lib/features/categories/data/apis/categories_api_service.dart` and `categories_api.dart`, and register the service in `lib/core/di/dependency_injection.dart` (shared by US1, US2, US7, US9)
- [X] T005 [P] Reuse the **existing** gender toggle widget (`lib/features/auth/presentation/widgets/gender_toggle.dart`) for the customer gender field — do NOT create a new gender widget. If it must be shared across features, promote the existing widget to `lib/core/widgets/` per Constitution X (used by US1, US5)
- [X] T006 [P] Confirm a shared accessor for the signed-in user's profile data (name, role, avatar) from `lib/features/profile/presentation/cubits/profile_cubit.dart` is available where the sidebars and dashboards mount (used by US10, US13)

**Checkpoint**: Enums, categories access, gender toggle, and profile accessor ready — user stories can begin.

---

## Phase 3: User Story 1 - Create users of every type (Priority: P1) 🎯 MVP

**Goal**: Admin can create Vendor, Customer, and Admin accounts from Add New User.

**Independent Test**: Open Add New User, complete each form, submit → account created, success shown, returns to user list; invalid input blocks submit.

- [X] T007 [P] [US1] Add `CreateUserRequestModel` (`fullName, email, password, confirmPassword, phoneNumber, gender, dob, role`) with `@JsonSerializable` in `lib/features/users/data/models/create_user_request_model.dart`
- [X] T008 [US1] Add `createUser` method (`POST /admin/users`) to `lib/features/users/data/apis/users_api_service.dart` and endpoint constant in `users_api.dart`
- [X] T009 [US1] Add `createUser` to `lib/features/users/data/repos/users_repo_impl.dart` returning `Either<ApiErrorHandler, T>`
- [X] T010 [US1] Add `createUserLoading/Success/Error` triad to `lib/features/users/presentation/cubits/users_state.dart` and a `createUser(role)` method to `users_cubit.dart`
- [X] T011 [US1] Wire `_onCustomerSubmit` and `_onAdminSubmit` in `lib/features/users/presentation/screens/add_new_user_screen.dart` to `createUser` with form validation (remove placeholder snackbars); success → `AppNotifications.showSuccess` then `context.go(UsersManagementScreen.routePath)`
- [X] T012 [US1] In `_onVendorSubmit` (`add_new_user_screen.dart`) keep `createVendorWithBrand` but populate `brandRequest.categoryIds` from selected sections instead of `const []`

**Checkpoint**: All three user types can be created. (Vendor `categoryIds` fully wired once US2 selection UI lands.)

---

## Phase 4: User Story 2 - Store sections from existing main categories (Priority: P1)

**Goal**: Vendor creation's Store Sections step selects from platform main categories; "Manage categories" navigates to Categories; no pen icon.

**Independent Test**: Vendor form → Store Sections shows main categories; "Manage categories" → Categories section; no per-row pen.

- [X] T013 [US2] Add `loadMainCategoriesLoading/Success/Error` triad + `loadMainCategories()` to `users_cubit.dart`/`users_state.dart` reading the categories service (level-0 main categories)
- [X] T014 [US2] Replace the static collection rows with a main-category multi-select in the Store Sections step of `add_new_user_screen.dart`; remove the per-row pen `Icon(Icons.edit)`; bind selection to the `categoryIds` consumed by T012
- [X] T015 [US2] Relabel the "Manage products" button to "Manage categories" and navigate via `context.go(CategoriesManagementScreen.routePath)` in `add_new_user_screen.dart`

**Checkpoint**: Sections come from real main categories; vendor brand created with correct `categoryIds`.

---

## Phase 5: User Story 3 - Functional server-side search & filters (Priority: P1)

**Goal**: Search fields and filter controls on list/table screens work server-side with paging refresh.

**Independent Test**: Type in a list search → results filter from the API; apply a filter chip → list reflects it; clearing restores full list.

- [X] T016 [P] [US3] Add `search`/query params to list service methods where the contract supports them: `users_api_service.dart` (customers, orders), `products_api_service.dart`, `returns_api_service.dart`, `reviews_api_service.dart`, `orders_api_service.dart`/`vendor_orders_api_service.dart`
- [X] T017 [US3] Wire debounced search (~300 ms) → query update + `PagingController.refresh()` for the order-history table in `lib/features/users/presentation/widgets/customer_order_history_table.dart` via `users_cubit`
- [X] T018 [US3] Wire debounced search → paging refresh for the admin vendor-details products table in `lib/features/users/presentation/widgets/vendor_products_table.dart` via `users_cubit`
- [X] T019 [US3] Wire the admin orders filter controls (`lib/features/orders/presentation/widgets/orders_filter_chip.dart`) to apply via query params in `orders_cubit`, used by `admin_orders_management_screen.dart`
- [X] T020 [US3] Wire the vendor orders filter controls (`orders_filter_chip.dart`) to apply via query params in `orders_cubit`/vendor orders, used by `vendor_orders_screen.dart`

**Checkpoint**: Search + order filters proven; remaining screen-specific search/filters are wired within US4/US6/US8 phases.

---

## Phase 6: User Story 4 - Process Returns real data, search, filters (Priority: P1)

**Goal**: Returns cards/detail reflect API data; search + filters work; vendor uses the correct endpoint.

**Independent Test**: Open admin & vendor returns → API data shown; search + filters apply; vendor calls `/brands/:brandId/issues`.

- [X] T021 [US4] Bind summary cards + return detail to API models (remove static placeholders) in `lib/features/returns/presentation/screens/process_returns_screen.dart`, `return_card.dart`, `return_detail_card.dart`
- [X] T022 [US4] Fix vendor endpoint to `GET /brands/:brandId/issues` in `lib/features/returns/data/apis/returns_api_service.dart`/`returns_api.dart` and use it from `vendor_returns_screen.dart`
- [X] T023 [US4] Wire server-side search in `process_returns_screen.dart` and `vendor_returns_screen.dart` via `returns_cubit` (using `return_search_bar.dart`)
- [X] T024 [US4] Wire status/type filters via query params in `returns_cubit` and `return_filter_row.dart`/`return_filter_chip.dart`
- [X] T025 [US4] Ensure loading/error/empty states (Principle VIII) on both returns screens (`ErrorRetryWidget`, localized empty)

**Checkpoint**: Process Returns fully data-driven on admin and vendor.

---

## Phase 7: User Story 5 - Customer & Vendor details: save, edit, navigate (Priority: P1)

**Goal**: Save persists edits; gender editable; row-tap navigation; header/badge parity.

**Independent Test**: Edit + save (incl. gender) persists with feedback; order/product rows navigate; badges have no down arrow; customer header matches static_ui.

- [X] T026 [US5] Customer header parity: remove circle avatar, place active/editing badge next to the user name, remove the badge down arrow in `lib/features/users/presentation/screens/customer_details_screen.dart` (and `customer_info_card.dart` if header lives there)
- [X] T027 [US5] Make Gender editable using the existing gender toggle (from T005) in customer details (`customer_info_card.dart`/`customer_details_screen.dart`)
- [X] T028 [US5] Add `UpdateCustomerRequestModel` + `saveCustomer` (service `PUT /admin/customers/:id`, repo, `users_cubit` triad) and wire the Save changes button with success/error feedback (values preserved on error)
- [X] T029 [US5] Remove view/edit/delete actions and make each Order History row tappable → `context.push(OrderDetailsScreen.routePath, ...)` in `customer_order_history_table.dart`
- [X] T030 [US5] Remove the editing-badge down arrow in `lib/features/users/presentation/widgets/vendor_details_header_widgets.dart`
- [X] T031 [US5] Comment out the vendor performance "last 30 days" filter (`// TODO(#006):`) in `vendor_details_screen.dart`
- [X] T032 [US5] Bind the vendor performance graph to `GET /admin/brand-owners/:id/revenue` data in `lib/features/users/presentation/widgets/vendor_revenue_chart.dart` (apply the same relative-maxY / no-overshoot fix as the dashboard chart if it hardcodes a max)
- [X] T033 [US5] Remove view/edit/delete actions and make each Vendor Products row tappable → add/edit product route in `vendor_products_table.dart`
- [X] T034 [US5] Add `UpdateBrandOwnerRequestModel` + `saveVendor` (service `PUT /admin/brand-owners/:id`, plus `PUT /brands/:id` if brand fields are editable, repo, `users_cubit` triad) and wire the Save changes button with feedback

**Checkpoint**: Both details screens fully editable, savable, and navigable.

---

## Phase 8: User Story 6 - Vendor Products screen parity (Priority: P2)

**Goal**: static_ui layout, AppTable + page-pagination, only "Out of stock", working search/filters.

**Independent Test**: Open vendor products → matches static_ui, uses AppTable pagination, only "Out of stock", search/filters work.

- [X] T035 [US6] Restore static_ui layout and use `product_listing_table.dart` (backed by `core/widgets/app_table.dart` with its page-pagination) in `lib/features/products/presentation/screens/manage_products_screen.dart` (confirm this is the vendor-facing products screen before editing)
- [X] T036 [US6] Remove the "Low stock" indicator and keep "Out of stock" in `product_listing_table.dart` and `product_summary_card.dart`
- [X] T037 [US6] Wire server-side search + filters via `products_cubit` using `manage_products_search_bar.dart` and `manage_products_filter_chip.dart`

**Checkpoint**: Vendor products screen matches design and is fully functional.

---

## Phase 9: User Story 7 - Add/Edit Product collection → category (Priority: P2)

**Goal**: Collection (main category) above Category; choosing a collection populates its subcategories; create/update works.

**Independent Test**: Collection appears above Category; pick collection → category populates; save works.

- [X] T038 [US7] Restore the "Collection" (main category) selector above "Category" in `lib/features/products/presentation/screens/add_edit_product_screen.dart` (and `add_product_right_panels.dart`); add `collection` to `create_product_request_model.dart`
- [X] T039 [US7] Make Category options depend on the chosen Collection (load subcategories on collection change) via `products_cubit`
- [X] T040 [US7] Ensure full create/update flow works with validation + success/error feedback in `add_edit_product_screen.dart`

**Checkpoint**: Product classification hierarchy correct; product create/edit functional.

---

## Phase 10: User Story 8 - Vendor Product Reviews flow (Priority: P2)

**Goal**: Product list (AppTable, searchable) first → select product → paginated reviews with working rating filter.

**Independent Test**: Reviews opens to searchable product AppTable → select → paginated reviews list; rating filter applies.

- [X] T041 [US8] List products in an `AppTable` (override static_ui rendering) with server-side search in `lib/features/reviews/presentation/screens/products_reviews_screen.dart` via `reviews_cubit` (products concern)
- [X] T042 [US8] Navigate product tap → `product_review_detail_screen.dart`, keeping the existing paginated reviews list (reviews concern)
- [X] T043 [US8] Wire the rating filter controls (`lib/features/reviews/presentation/widgets/rating_filter_chip.dart`) to apply in `reviews_cubit` on `product_review_detail_screen.dart`

**Checkpoint**: Reviews accessible per product with working search and rating filter.

---

## Phase 11: User Story 9 - Store Profile & Edit Store Profile main categories (Priority: P2)

**Goal**: Sections = brand main categories; section products real; add section assigns a main category; details nav; Edit Store Profile cleaned up and functional.

**Independent Test**: Section shows real products; add section assigns a main category; View details navigates; Edit has no Assigned-categories and sections behave like Add New User.

- [X] T044 [US9] Load sections as the brand's assigned main categories (`GET /brands/:brandId/categories`) via `store_cubit` in `store_profile_screen.dart`/`brand_categories_tab_bar.dart`
- [X] T045 [US9] Selecting a section loads that category's real products in `lib/features/store/presentation/widgets/store_product_section.dart` via `store_cubit` (loadSectionProducts triad)
- [X] T046 [US9] "Add section" assigns a platform main category to the brand (`PUT /brands/:id` categoryIds) via `store_cubit` addSection triad
- [X] T047 [US9] Make the product "View details" button navigate to product details in `store_product_section.dart`
- [X] T048 [US9] Comment out the "Assigned categories" section (`// TODO(#006):`) in `lib/features/store/presentation/widgets/edit_store_profile_sections.dart`
- [X] T049 [US9] Make Edit Store Profile store sections behave like Add New User (main-category selection, "Manage categories" nav, no pen) and remove the button next to "Add new section" in `edit_store_profile_sections.dart`/`edit_store_profile_screen.dart`
- [X] T050 [US9] Ensure all Edit Store Profile buttons are functional (wired through `store_cubit`)

**Checkpoint**: Store profile reflects real brand categories and products; editing is functional.

---

## Phase 12: User Story 10 - Dashboard greeting, filter label, chart accuracy (Priority: P2)

**Goal**: Dynamic greeting; static "Monthly" (no arrow/dropdown); fluid curve never below zero; relative Y max.

**Independent Test**: Greeting shows name; "Monthly" no arrow/dropdown; curve fluid & never below zero; all points fit.

- [X] T051 [US10] Remove the `PopupMenuButton` branch so the period control always renders the static localized "Monthly" container with no arrow in `lib/core/widgets/sales_performance_chart.dart`
- [X] T052 [US10] Add `preventCurveOverShooting: true` to each `LineChartBarData` and replace `maxY: 100` with a computed relative max (+headroom) and data-derived `horizontalInterval` in `sales_performance_chart.dart`
- [X] T053 [US10] Pass real (non-normalized) sales/order series + `xLabels` from `admin_dashboard_cubit.dart` and `vendor_dashboard_cubit.dart` (remove 0–100 normalization if present)
- [X] T054 [US10] Show the signed-in user's name in the greeting (fallback to role) in `admin_dashboard_screen.dart` and `vendor_dashboard_screen.dart`

**Checkpoint**: Both dashboards show correct identity and an accurate, well-scaled chart.

---

## Phase 13: User Story 11 - Vendor Order Details actions (Priority: P2)

**Goal**: Vendor order details shows Update-state + Reject identical to admin.

**Independent Test**: Open a vendor order → Update-state + Reject present and functional like admin.

- [X] T055 [US11] Show Update-state + Reject buttons identically to admin (reuse `lib/features/orders/presentation/widgets/order_details_widgets.dart`) on the vendor order details path, wired to `PATCH /brands/:brandId/orders/:orderId/status` via `orders_cubit`/vendor orders

**Checkpoint**: Vendors can act on orders.

---

## Phase 14: User Story 12 - Login language toggle & cleanup (Priority: P3)

**Goal**: Language control toggles ar↔en; non-functional links hidden.

**Independent Test**: Tap language control → ar↔en (RTL); forgot/reset/create-account hidden.

- [X] T056 [US12] Make the language control tappable to toggle between en and ar via `context.setLocale(...)` in `lib/features/auth/presentation/screens/login_screen.dart`
- [X] T057 [US12] Comment out the forgot-password, reset-password, and create-account text/links (`// TODO(#006):`) in `login_screen.dart`

**Checkpoint**: Login supports language switching; dead links hidden.

---

## Phase 15: User Story 13 - Sidebar logo, profile, settings (Priority: P3)

**Goal**: White logo via colorFilter; dynamic profile; System Settings hidden (admin).

**Independent Test**: Logo white; profile shows signed-in user; no System Settings in admin sidebar.

- [X] T058 [US13] Render the logo SVG white using `colorFilter: ColorFilter.mode(AppColors.whiteColor, BlendMode.srcIn)` (not `color:`) in `lib/features/admin/presentation/widgets/admin_sidebar.dart`, `lib/features/vendor/presentation/widgets/vendor_sidebar.dart` (and/or `core/widgets/sidebar_header.dart`)
- [X] T059 [US13] Bind the sidebar profile area to the signed-in user's data in `admin_sidebar.dart` and `vendor_sidebar.dart` (via `sidebar_header.dart`)
- [X] T060 [US13] Comment out the "System Settings" nav entry (`// TODO(#006):`) in `admin_sidebar.dart`

**Checkpoint**: Sidebars correct on both roles.

---

## Phase 16: User Story 14 - Profile address section hidden (Priority: P3)

**Goal**: Address section hidden on both profile screens.

**Independent Test**: Admin & vendor profile show no Address section.

- [X] T061 [US14] Comment out the Address section (`manage_addresses_section`) (`// TODO(#006):`) in `lib/features/profile/presentation/screens/edit_profile_screen.dart` / `edit_profile_sections.dart`

**Checkpoint**: Address section hidden.

---

## Phase 17: Polish & Cross-Cutting Concerns

**Purpose**: Finalize localization, codegen, quality gates, and parity verification

- [X] T062 [P] Add Arabic translations for all keys added in T002 in `assets/langs/ar.json` and regenerate the localization asset loader (`dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`)
- [X] T063 Run `flutter pub run build_runner build --delete-conflicting-outputs` after all model/state/localization changes
- [X] T064 [P] Verify no changed Dart file exceeds 300 lines (Constitution V); extract widgets into `presentation/widgets/` where needed (notably `add_new_user_screen.dart`)
- [X] T065 Run `flutter analyze` and resolve to zero warnings
- [X] T066 [P] Diff each changed screen against `static_ui/` to confirm structural parity (Constitution VII) — only data values should differ (except the approved AppTable adoption in US6/US8)
- [ ] T067 Run the `quickstart.md` manual verification table for US1–US14

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies.
- **Foundational (Phase 2)**: Depends on Setup. BLOCKS all user stories.
- **User Stories (Phases 3–16)**: All depend on Foundational. After that, stories are largely independent and can proceed in priority order or in parallel by area.
- **Polish (Phase 17)**: Depends on all targeted stories being complete.

### Notable cross-story dependencies

- **US1 ↔ US2**: Vendor creation's `categoryIds` (T012) consumes the main-category selection built in US2 (T014). Build US1 first; US2 completes the vendor path. Customer/Admin creation in US1 is independent of US2.
- **US3** establishes the server-side search/filter params (T016) reused by US4 (T023/T024), US6 (T037), and US8 (T041/T043). Do T016 before those, or implement per-endpoint params within each phase.
- **Foundational T005** (existing gender toggle) is required by US1 and US5 (T027).
- **Foundational T004** (categories service) is required by US2, US7, US9.
- **US10** chart tasks (T051–T053) edit a shared `core` widget — coordinate so the single edit satisfies both dashboards; US5 T032 may reuse the same fix.

### Within each user story

- Models → services → repos → cubit triads → screen/widget wiring.

---

## Parallel Opportunities

- Setup: T002 runs alongside T001 review.
- Foundational: T003, T005, T006 are [P] (different files); T004 touches DI so run it discretely.
- After Foundational, P1 stories US1–US5 can be staffed in parallel (different feature folders), except the US1↔US2 vendor coupling noted above.
- P2 stories US6–US11 and P3 stories US12–US14 touch disjoint files and parallelize well (watch the shared chart widget in US10/US5 and shared `users_cubit` across US1/US3/US5).

## Parallel Example: User Story 5

```bash
# After models/services exist, parallelizable widget-level edits (different files):
Task: "Remove down arrow in vendor_details_header_widgets.dart (T030)"
Task: "Bind vendor performance graph in vendor_revenue_chart.dart (T032)"
Task: "Row-tap nav in customer_order_history_table.dart (T029)"
Task: "Row-tap nav in vendor_products_table.dart (T033)"
```

---

## Implementation Strategy

### MVP First

1. Phase 1 (Setup) → Phase 2 (Foundational).
2. Phase 3 (US1) → **STOP & VALIDATE**: all three user types creatable. This is the MVP.
3. Demo, then proceed.

### Incremental Delivery (recommended order)

1. Foundation → US1 (create users) → US2 (sections) → US3 (search/filters) → US4 (returns) → US5 (details). All P1 = a fully usable admin core.
2. P2 batch: US6 (vendor products) → US7 (add/edit product) → US8 (reviews) → US9 (store profile) → US10 (dashboards) → US11 (vendor order actions).
3. P3 cleanup: US12 (login) → US13 (sidebars) → US14 (profile address).
4. Polish (Phase 17) closes out localization, codegen, and parity checks.

### Story counts

- US1: 6 · US2: 3 · US3: 5 · US4: 5 · US5: 9 · US6: 3 · US7: 3 · US8: 3 · US9: 7 · US10: 4 · US11: 1 · US12: 2 · US13: 3 · US14: 1
- Setup: 2 · Foundational: 4 · Polish: 6
- **Total: 67 tasks**

## Notes

- `[P]` = different files, no dependency on incomplete tasks.
- Every "comment out" task preserves full code with `// TODO(#006):` above it (Constitution V/VII) — never delete.
- Honor Constitution VII: wire values, not structures — except the explicitly approved AppTable adoption in US6/US8.
- AppTable page-pagination is the sanctioned table pattern for this feature (maintainer-confirmed).
- Testing tasks are intentionally excluded per maintainer direction.
- All new strings localized (T002/T062); all dimensions via screenutil; colors/styles from theme.
- Run `build_runner` after any model/state/localization change; never hand-edit generated files.
- Commit after each task or logical group; stop at checkpoints to validate stories independently.
