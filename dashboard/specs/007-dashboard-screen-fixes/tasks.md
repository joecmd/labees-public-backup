# Tasks: Dashboard Screen UI & Functional Fixes

**Input**: Design documents from `/specs/007-dashboard-screen-fixes/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/api-touchpoints.md, quickstart.md

**Tests**: No automated test tasks are included. Automated testing is OPTIONAL under constitution
v2.0.0 §IV; verification is manual (quickstart.md checklist + `flutter analyze`). This is fully
compliant — not a deviation.

**Organization**: Tasks grouped by user story. This is a **brownfield batch** — all features are already
wired; tasks modify existing files. Shared core-widget changes that several stories reuse live in the
Foundational phase to avoid duplication and cross-story coupling.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1–US13)
- Exact file paths are included in each description

## Path Conventions

Single Flutter application. All paths are relative to repo root
`d:/Work-Coding/flutter projects/Labees/labees_dashboard/`. `static_ui/` is **read-only** visual
reference (Principle VII) — never imported.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirm a clean baseline before touching code.

- [X] T001 Run `flutter pub get` and capture a baseline `flutter analyze` (zero new warnings is the merge gate per Constitution §V) at repo root
- [X] T002 Skim `static_ui/lib/features/products/` and `static_ui/lib/features/reviews/` widget trees and note item-layout structure to mirror later (US4, US10, US11) — no code change

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared core-widget and theme capabilities (and one investigation spike) that multiple user
stories reuse. Implementing these once here prevents duplication (Principle X) and keeps story phases
independent.

**⚠️ CRITICAL**: Complete before starting the user-story phases that depend on these widgets.

- [X] T003 [P] **Spike**: Locate and confirm the app's existing file-picker + upload mechanism used elsewhere in the dashboard (search `lib/` for image_picker/file_picker/multipart upload usage and the resulting URL/id flow). Document the exact helper/method to reuse. If no helper exists, scope an upload path before US4/US5/US13 proceed — gates FR-020, FR-031, FR-047
- [X] T004 [P] Add unified table loading presentation (matching the Users Management table loading) inside `lib/core/widgets/app_table.dart` via an `isLoading` flag owned by the widget — reused by US1, US7, US10 (FR-002)
- [X] T005 [P] Add an in-button loading state to `lib/core/widgets/app_text_button.dart` that replaces only the button **text** with a sized `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` while keeping the button frame — reused by US4, US5 (FR-029)
- [X] T006 [P] First **read the current dialog code** in `categories_management_screen.dart` and `store_profile_screen.dart` to confirm the blank-screen root cause (wrong `context` popped vs setState-after-dispose); then standardize app-themed dialogs and a context-safe dismissal helper (pop the dialog's own `dialogContext`, never the screen route) in `lib/core/helpers/app_dialogs.dart` — reused by US9, US12 (FR-035, FR-046)
- [X] T007 [P] Confirm/expose the vendor-creation gender dropdown as a reusable control (`lib/core/widgets/gender_toggle.dart` and/or `lib/core/widgets/app_dropdown_field.dart`) so it can be dropped into customer/details screens without overflow — reused by US5, US6, US7 (FR-006, FR-017, FR-030)
- [X] T008 [P] Add any missing validation patterns (name/email/phone/password/price/SKU) to `lib/core/helpers/app_regex.dart`; do not inline RegExp in feature files — reused by US4, US5, US6, US7 (FR-008, FR-009, FR-016, FR-026, FR-028)
- [X] T009 [P] Add any genuinely new color (e.g. brand text-selection tint) or text style to `lib/core/themes/app_colors.dart` / `lib/core/themes/app_text_styles.dart` first (reuse existing where perceptually identical) — supports US1 (FR-001)

**Checkpoint**: Upload helper confirmed and shared widgets ready — user-story phases can begin.

---

## Phase 3: User Story 1 - Consistent app theming and table loading (Priority: P1) 🎯 MVP

**Goal**: Brand-colored text selection app-wide and identical table loading across every screen.

**Independent Test**: Highlight text anywhere → brand color (not violet/pink); trigger a load on any
table screen → loading matches Users Management.

- [X] T010 [US1] Add `textSelectionTheme: TextSelectionThemeData(selectionColor/cursorColor/selectionHandleColor from AppColors)` to the `ThemeData` in `lib/labees_app.dart` (FR-001)
- [X] T011 [US1] Verify every table-bearing screen renders through `AppTable` so the T004 loading applies uniformly: `lib/features/orders/presentation/widgets/orders_table.dart`, `lib/features/products/presentation/widgets/product_listing_table.dart`, `lib/features/reviews/presentation/widgets/product_review_table.dart`, returns lists, `lib/features/users/.../users_table_row.dart` and `vendor_products_table.dart` — wire `isLoading` where missing (FR-002)

**Checkpoint**: Selection color and table loading consistent app-wide.

---

## Phase 4: User Story 2 - Edits reflect immediately after saving (Priority: P1)

**Goal**: After a successful save on Edit Profile / Customer Details / Vendor Details, fields show the
new values without re-navigation; edits are retained on error.

**Independent Test**: Edit a field on each of the three screens, save, confirm the field shows the new
value without manual refresh.

- [X] T012 [P] [US2] In `lib/features/profile/presentation/cubits/profile_cubit.dart` + `profile_state.dart`, make the update-success state carry the saved/refreshed profile; repopulate controllers/fields in `lib/features/profile/presentation/screens/edit_profile_screen.dart` on success (Pattern 1, §VIII-C) and retain edits on error (FR-004)
- [X] T013 [US2] Style the non-editable email field as read-only/disabled in `lib/features/profile/presentation/widgets/edit_profile_field.dart` / `edit_profile_sections.dart` reusing the app's disabled treatment (FR-003)
- [X] T014 [P] [US2] In `lib/features/users/presentation/cubits/users_cubit.dart` + `users_state.dart`, make the customer-update success carry the saved model; repopulate fields in `lib/features/users/presentation/screens/customer_details_screen.dart` (and `customer_info_card.dart`) on success; retain edits on error (FR-005)
- [X] T015 [P] [US2] Make the vendor-update success carry the saved model in `users_cubit.dart`; repopulate fields in `lib/features/users/presentation/screens/vendor_details_screen.dart` (and `vendor_detail_info_panel.dart`) on success; retain edits on error (FR-005)

**Checkpoint**: All three edit screens reflect saved values immediately.

---

## Phase 5: User Story 3 - Correct order status lifecycle controls (Priority: P1)

**Goal**: "Cancel Order" label, forward-only status list, and correct button visibility for
delivered/cancelled orders; `cancellationRequested` never surfaced.

**Independent Test**: Open pending, delivered, and cancelled orders and confirm labels, status options,
and button visibility per FR-010…FR-015.

- [X] T016 [US3] Add a forward-status helper in `lib/features/orders/presentation/cubits/orders_cubit.dart` that returns statuses **after** the current one from the explicit ordered list `[pending, preparing, outForDelivery, delivered]` (NOT by sorting `percentage`); excludes `cancellationRequested` and `cancelled` (FR-011)
- [X] T017 [US3] In `lib/features/orders/presentation/widgets/order_details_widgets.dart`, rename the action from "Reject Order" to "Cancel Order" (add/rename `LocaleKeys` key in `assets/langs/{ar,en}.json`) (FR-010)
- [X] T018 [US3] In `order_details_widgets.dart`, drive the update-status list from T016 and apply button visibility: hide "Update Order Status" when delivered (FR-012); hide both buttons when cancelled (FR-013); hide "Cancel Order" when delivered (FR-014)
- [X] T019 [US3] In `lib/features/orders/presentation/screens/order_details_screen.dart` and `lib/features/orders/presentation/widgets/order_progress_timeline.dart`, ensure `cancellationRequested` is never shown as the current status anywhere in the order UI (FR-015)

**Checkpoint**: Order action controls match lifecycle rules in all states.

---

## Phase 6: User Story 4 - Functional Add/Edit Product screen (Priority: P1)

**Goal**: End-to-end Add/Edit Product — image, info, pricing, colors, SKU, subcategory scoping,
validation, save/delete, and correct primary button label.

**Independent Test**: Create a product (button "Add Product") and edit one (button "Save Changes");
confirm image upload, all fields, subcategory scoping, validation, save, and delete work.

- [X] T020 [US4] Wire image upload using the T003-confirmed file-picker/upload helper in `lib/features/products/presentation/screens/add_edit_product_screen.dart` + `lib/features/products/presentation/cubits/products_cubit.dart`; feed the result into `create_product_request_model.dart`; on failure show error and keep previous image (FR-020)
- [X] T021 [P] [US4] Bind general info, pricing, color options, and SKU inputs in `lib/features/products/presentation/widgets/add_product_general_info_card.dart`, `add_product_left_panels.dart`, `add_product_right_panels.dart` to the request/variant models so values persist on save (FR-021, FR-022)
- [X] T022 [US4] Scope the category control to subcategories of the selected collection by filtering `getCategories()` results by the selected parent id in `products_cubit.dart` + the category widget; show empty/disabled state when none (FR-023, edge case)
- [X] T023 [US4] Implement create vs update + delete via `ProductsCubit` calling existing `createProduct`/`updateProduct`/`deleteProduct`; set the primary button label to "Add Product" (create) / "Save Changes" (edit) using the T005 button (FR-024, FR-025)
- [X] T024 [US4] Add validation to all fields via a `GlobalKey<FormState>` + `app_regex` validators; block save on invalid input in `add_edit_product_screen.dart` (FR-026)

**Checkpoint**: Full add-product and edit/delete flows functional with zero dead controls.

---

## Phase 7: User Story 5 - Validated, consistent Add New User flows (Priority: P2)

**Goal**: Validated vendor/customer/admin forms, themed manual date picker on customer, gender dropdown
on customer, in-button spinner, and working "Upload Logo".

**Independent Test**: Submit each form with invalid/valid data; confirm validation, themed customer date
picker, gender dropdown, in-button spinner, and a working "Upload Logo".

- [X] T025 [P] [US5] Replace the customer date-of-birth input with the app-themed, manually-selected date picker used by the vendor flow in `lib/features/users/presentation/widgets/add_new_user_customer_form.dart` (FR-027)
- [X] T026 [P] [US5] Add the T007 gender dropdown to the customer form `add_new_user_customer_form.dart`, matching the vendor form (FR-030)
- [X] T027 [US5] Add validation to all fields across `add_new_user_vendor_form.dart`, `add_new_user_customer_form.dart`, `add_new_user_admin_form.dart` (and `add_new_user_form_widgets.dart`) using `app_regex`; block submission on invalid (FR-028)
- [X] T028 [US5] Use the T005 in-button spinner for the create-user button in `lib/features/users/presentation/screens/add_new_user_screen.dart` so only the text is replaced during creation (FR-029)
- [X] T029 [US5] Label the store logo control "Upload Logo" and wire the T003-confirmed upload helper in `lib/features/users/presentation/widgets/add_new_user_store_info_section.dart`; on failure show error and keep previous logo (FR-031)

**Checkpoint**: All three creation forms validated and consistent; logo upload works.

---

## Phase 8: User Story 6 - Customer Details gender, search, and validation polish (Priority: P2)

**Goal**: Non-overflowing gender control, order history that loads once per request, clean email
validation, and validation on all editable fields.

**Independent Test**: Toggle edit mode (gender control), run an order-history search (single load), and
enter invalid email/fields (clean validation).

- [X] T030 [US6] In `lib/features/users/presentation/screens/customer_details_screen.dart` / `customer_info_card.dart`, use the T007 gender dropdown in edit mode and a read-only field (styled like other fields) otherwise, without overflow (FR-006)
- [X] T031 [US6] Fix the order-history fetch so a normal fetch or search loads results exactly once (remove the duplicate-trigger) in `lib/features/users/presentation/widgets/customer_order_history_table.dart` + `users_cubit.dart` (FR-007)
- [X] T032 [P] [US6] Present the invalid-email warning cleanly via `AppTextFormField` error styling and add validation to all editable fields in `customer_details_screen.dart` using `app_regex` (FR-008, FR-009)

**Checkpoint**: Customer Details gender, single-load search, and validation correct.

---

## Phase 9: User Story 7 - Vendor Details gender, validation, chart, product loading (Priority: P2)

**Goal**: Validated fields, gender dropdown replacing brand name in edit mode, zero-value chart with
gridlines + placeholder bar, and order-history-style product-search loading.

**Independent Test**: Edit fields (validation); confirm gender dropdown replaces brand name; view a
zero-revenue vendor (gridlines + faint bar); search vendor products (matching loading).

- [X] T033 [P] [US7] Add validation to all editable fields in `lib/features/users/presentation/widgets/vendor_detail_info_panel.dart` / `vendor_info_field.dart` using `app_regex` (FR-016)
- [X] T034 [US7] Hide the brand name and show the T007 gender dropdown (vendor-form style) in edit mode in `vendor_detail_info_panel.dart` (FR-017)
- [X] T035 [P] [US7] In `lib/features/users/presentation/widgets/vendor_revenue_chart.dart`, render horizontal gridlines and a faint placeholder bar for zero values, **matching the exact gridline configuration in `lib/core/widgets/sales_performance_chart.dart`** (interval/color/count) for visual parity; presentation only, submits no data (FR-018, edge case)
- [X] T036 [US7] Apply the order-history loading presentation to vendor product search in `lib/features/users/presentation/widgets/vendor_products_table.dart` (reusing T004) (FR-019)

**Checkpoint**: Vendor Details validation, gender, chart, and product loading correct.

---

## Phase 10: User Story 8 - Returns show issue type and omit return status (Priority: P2)

**Goal**: Omit issue/return status from filter/card/update; show issue type on the left card badge;
vendor returns identical to admin minus the status-advance buttons.

**Independent Test**: Open admin and vendor returns; confirm status absent and badge shows issue type;
confirm vendor matches admin (advance buttons gone); confirm empty/failed fetch shows a clean state.

- [X] T037 [US8] In `lib/features/returns/presentation/widgets/return_filter_row.dart` and `return_card.dart`, comment out the issue/return status from filter, card, and update controls with `// TODO(#<issue>):` (FR-032)
- [X] T038 [US8] Change the left card badge to display `IssueType` instead of status in `lib/features/returns/presentation/widgets/return_card.dart` / `return_status_badge.dart` (FR-033)
- [X] T039 [US8] In `lib/features/returns/presentation/screens/vendor_returns_screen.dart`, mirror the admin `process_returns_screen.dart` behavior (T037+T038) and comment out the status-advance buttons (Move to Under Review / Resolve / Reject) with `// TODO(#<issue>):`; keep only the vendor endpoint difference (FR-042)
- [X] T040 [US8] Ensure both `process_returns_screen.dart` and `vendor_returns_screen.dart` render a clean empty state (localized message, §VIII-D) and error state (`ErrorRetryWidget`, §VIII-B) with no reference to the removed status concept (spec edge case: "Returns list with no items or a failed fetch")

**Checkpoint**: Admin and vendor returns behave identically (status omitted, issue-type badge) with proper empty/error states.

---

## Phase 11: User Story 9 - Categories management without purple theming and dialog crashes (Priority: P2)

**Goal**: App-themed (non-purple) tiles/dialogs, cancel never blanks the screen, no top/bottom dividers
on expanded tiles, and edit dialogs pre-filled.

**Independent Test**: Open add/edit/delete dialogs (main + sub), cancel each (screen intact), expand a
tile (no top/bottom lines), open an edit dialog (pre-filled), confirm no purple.

- [X] T041 [P] [US9] Replace any purple/violet colors with `AppColors` palette in `lib/features/categories/presentation/widgets/category_expansion_tile.dart` and `lib/features/categories/presentation/screens/categories_management_screen.dart` dialogs (FR-034)
- [X] T042 [US9] Route all add/edit/delete dialogs through the T006 `AppDialogs` safe-dismiss so Cancel closes the dialog without blanking the screen in `categories_management_screen.dart` (FR-035)
- [X] T043 [P] [US9] Remove the top/bottom divider lines on an expanded tile in `category_expansion_tile.dart` (FR-036)
- [X] T044 [US9] Pre-populate edit dialog fields with the category's existing data in `categories_management_screen.dart` (+ `categories_cubit.dart` if seeding) (FR-037)

**Checkpoint**: Categories themed, crash-free on cancel, pre-filled edits.

---

## Phase 12: User Story 10 - Vendor Manage Products matches static UI and works (Priority: P2)

**Goal**: Static-UI-matching layout, working category dropdown, static-UI item layout backed by AppTable
+ pagination, and working search/filters.

**Independent Test**: Compare to static UI; use category dropdown, search, filters; page through products.

- [X] T045 [US10] Port the Manage Products layout to match `static_ui/lib/features/products/presentation/screens/manage_products_screen.dart` by performing a **structural widget-tree diff** (same widget types/order/params; replace data values only, preserve tree per VII) into `lib/features/products/presentation/screens/manage_products_screen.dart` (FR-039)
- [X] T046 [US10] Port the product listing item layout from `static_ui/.../widgets/product_listing_table.dart` into `lib/features/products/presentation/widgets/product_listing_table.dart` via the same structural widget-tree diff, backed by `AppTable` + `app_table_pagination_row.dart`. The diff MUST also reconcile **table field/column differences**: compare the static UI's columns/cell fields against the live `product_list_item_model` fields, adopt the static UI's column set/order, and comment out (`// TODO(#<issue>):`) any static column with no backing model field per Principle VII (FR-040)
- [X] T047 [P] [US10] Make the category dropdown functional in `manage_products_screen.dart` using `AppDropdownField`, filtering the listing by `categoryId` via `ProductsCubit.getProducts` (FR-038)
- [X] T048 [P] [US10] Wire search and filters in `lib/features/products/presentation/widgets/manage_products_search_bar.dart` / `manage_products_filter_chip.dart` to `getProducts(search/categoryId)` (FR-041)

**Checkpoint**: Manage Products matches static UI with working dropdown/search/filters/pagination.

---

## Phase 13: User Story 11 - Product Reviews filtering and static-UI item layout (Priority: P3)

**Goal**: Rating filter (All/5/4/3/2/1) on the list screen via the endpoint's `rating` param, and
static-UI item layout.

**Independent Test**: Apply each rating filter on the list and confirm server-side filtering; confirm
item layout matches static UI.

- [X] T049 [US11] Thread the `rating` query param (1–5, omitted for "All Reviews") from the list-screen filter through `lib/features/reviews/presentation/cubits/reviews_cubit.dart` into the existing reviews fetch; move the filter UI from the detail screen to `lib/features/reviews/presentation/screens/products_reviews_screen.dart` with options All/5/4/3/2/1 (add `LocaleKeys` to `assets/langs/{ar,en}.json`) (FR-043)
- [X] T050 [P] [US11] Port the review item layout from `static_ui/.../widgets/product_review_table.dart` into `lib/features/reviews/presentation/widgets/product_review_table.dart` via a structural widget-tree diff (wire values only, preserve tree). The diff MUST also reconcile **table field/column differences**: compare the static UI's columns/cell fields against the live `review_list_item_model` fields, adopt the static UI's column set/order, and comment out (`// TODO(#<issue>):`) any static column with no backing model field per Principle VII (FR-044)

**Checkpoint**: Review rating filtering works on the list screen; layout matches static UI.

---

## Phase 14: User Story 12 - Store Profile rendering and Add-Section dialog stability (Priority: P3)

**Goal**: Store image/name in correct positions; Add Section dialog never blanks the screen.

**Independent Test**: Load Store Profile (image/name appear); open Add Section (screen intact).

- [X] T051 [P] [US12] Render the store image and name in their correct positions in `lib/features/store/presentation/widgets/store_profile_hero.dart` (FR-045)
- [X] T052 [US12] Route the "Add Section" dialog through the T006 `AppDialogs` safe-dismiss in `lib/features/store/presentation/screens/store_profile_screen.dart` so it does not blank the screen (FR-046)

**Checkpoint**: Store Profile hero correct; Add Section dialog stable.

---

## Phase 15: User Story 13 - Edit Store Profile logo upload (Priority: P3)

**Goal**: Working "Change Logo" that picks, uploads, and updates the displayed logo.

**Independent Test**: Tap Change Logo, pick an image, confirm upload and logo update.

- [X] T053 [US13] Wire the "Change Logo" control to the T003-confirmed file-picker/upload helper in `lib/features/store/presentation/screens/edit_store_profile_screen.dart` + `lib/features/store/presentation/cubits/store_cubit.dart`, updating `update_brand_request_model.dart` and the displayed logo on success; show error + keep previous on failure (FR-047)

**Checkpoint**: Change/upload logo works on Edit Store Profile.

---

## Phase 16: Polish & Cross-Cutting Concerns

**Purpose**: Localization, codegen, analysis, and the manual verification pass across all stories.

- [X] T054 Add all new user-facing strings (Cancel Order, Upload Logo, rating-filter labels, validation messages, etc.) to `assets/langs/en.json` and `assets/langs/ar.json`; verify RTL rendering in `ar` (added `add_user.upload_logo`, `add_user.logo_pick_error`, `reviews.all_reviews` in en+ar; issue-type/gender labels follow the existing hardcoded sibling-widget pattern). RTL verification is part of T056's manual pass.
- [ ] T055 Regenerate localization + code: `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization` and `flutter pub run build_runner build --delete-conflicting-outputs` (REQUIRED this batch — the products API + `UpdateBrandOwnerRequestModel` changed) — **command for the user to run**
- [ ] T056 Run `flutter analyze` (zero warnings); then `flutter run -d chrome` and execute the quickstart.md manual checklist (SC-001…SC-009) in both `en` and `ar` — **command for the user to run**

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately.
- **Foundational (Phase 2)**: Depends on Setup. Provides the upload-helper spike + shared core widgets — BLOCKS the stories that consume them. Specific consumers:
  - T003 (upload spike) → US4 (T020), US5 (T029), US13 (T053)
  - T004 (AppTable loading) → US1 (T011), US7 (T036), US10 (T046)
  - T005 (button spinner) → US4 (T023), US5 (T028)
  - T006 (AppDialogs) → US9 (T042), US12 (T052)
  - T007 (gender dropdown) → US5 (T026), US6 (T030), US7 (T034)
  - T008 (regex) → US4 (T024), US5 (T027), US6 (T032), US7 (T033)
  - T009 (theme values) → US1 (T010)
- **User Stories (Phases 3–15)**: Depend on Foundational; then proceed in parallel by priority.
- **Polish (Phase 16)**: Depends on all targeted stories being complete.

### User Story Independence

After Foundational, the 13 stories touch largely disjoint files and can proceed in parallel by
priority. Shared touch points to serialize (within story, not across):
- `users_cubit.dart`/`users_state.dart` are edited by US2 (T014/T015), US6 (T031), US7 → coordinate or serialize those edits.
- `products_cubit.dart` is edited by US4 (T020/T022/T023) and US10 → serialize.

### Within Each User Story

- Cubit/state changes before the screen wiring that consumes them.
- Models/request wiring before save/validation.
- Story complete before moving to the next priority.

---

## Parallel Opportunities

- **Foundational**: T003–T009 are all `[P]` (different files / independent spike) — run together.
- **US2**: T012, T014, T015 are `[P]` (profile vs users files; serialize the two users_cubit edits).
- **US4**: T021 `[P]` alongside T020.
- **US5**: T025, T026 `[P]`.
- **US7**: T033, T035 `[P]`.
- **US9**: T041, T043 `[P]`.
- **US10**: T047, T048 `[P]`.
- **Cross-story**: With capacity, P2 stories (US5–US10) and P3 stories (US11–US13) run in parallel by different developers once Foundational is done.

### Parallel Example: Foundational

```bash
Task: "T003 spike: locate upload helper in lib/"
Task: "T004 unified table loading in lib/core/widgets/app_table.dart"
Task: "T005 in-button spinner in lib/core/widgets/app_text_button.dart"
Task: "T006 safe-dismiss dialogs in lib/core/helpers/app_dialogs.dart"
Task: "T007 reusable gender dropdown in lib/core/widgets/gender_toggle.dart"
Task: "T008 validators in lib/core/helpers/app_regex.dart"
Task: "T009 theme values in lib/core/themes/app_colors.dart"
```

---

## Implementation Strategy

### MVP First (P1 stories)

1. Phase 1 Setup → Phase 2 Foundational.
2. US1 (theming/loading), US2 (save-reflect), US3 (order status), US4 (add/edit product).
3. **STOP and VALIDATE** each P1 story with its Independent Test, then demo.

### Incremental Delivery

1. Setup + Foundational → foundation ready.
2. Ship P1 (US1–US4) → validate → demo (MVP).
3. Add P2 (US5–US10) → validate → demo.
4. Add P3 (US11–US13) → validate → demo.
5. Polish (Phase 16) → final analyze + quickstart pass.

---

## Notes

- This is brownfield: prefer editing existing files; do **not** create new feature folders, Cubits, or
  enums. `cancellationRequested` stays in the `OrderStatus` enum (suppressed in UI only).
- No automated test tasks (testing is OPTIONAL under constitution v2.0.0 §IV). Verify via quickstart.
- Comment out deferred UI (returns status controls/advance buttons) with `// TODO(#<issue>):` — never delete.
- `static_ui/` is read-only design truth; wire values only, never restructure (Principle VII).
- Reuse core widgets; add missing params to the core widget rather than wrapping (Principle X).
- Commit after each task or logical group; stop at any checkpoint to validate a story independently.
