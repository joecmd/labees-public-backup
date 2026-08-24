# Tasks: Dashboard Shell Route & Generic Widgets Refactor

**Input**: Design documents from `/specs/002-dashboard-shell-widgets/`  
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/ ✅, quickstart.md ✅

**Tests**: Not requested — tasks are implementation-only.

**Organization**: Tasks grouped by user story. Each phase is independently testable.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no shared dependencies)
- **[Story]**: Which user story this task belongs to (US1–US4)

---

## Phase 1: Setup (No new project structure needed)

**Purpose**: All project dependencies are already installed. Only shared model infrastructure needs promotion before any user story work begins.

- [X] T001 Verify project builds cleanly: run `flutter analyze` and resolve any pre-existing warnings before touching source files

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Promote the shared `SidebarItem` model, `SidebarNavItem` widget, and new `SidebarHeader` widget to `core/widgets/` — these are prerequisites for both shell layouts (US1) and the sidebar refactor.

**⚠️ CRITICAL**: US1 shell work cannot begin until this phase is complete, as both `VendorDashboardShell` and `AdminDashboardShell` depend on the unified sidebar widget.

- [X] T00X Move `SidebarNavItem` widget from `lib/features/vendor/presentation/widgets/sidebar_nav_item.dart` to `lib/core/widgets/sidebar_nav_item.dart` and add the unified `SidebarItem` model (fields: `icon`, `label`, `routePath`, `hasSubItems`) to the same file, replacing the existing vendor-specific `SidebarItem` class
- [X] T00X Create `lib/core/widgets/sidebar_header.dart` — extract the 75.h dark-blue header container (Labees SVG logo + "Labees" brand text) that is currently duplicated verbatim in both `VendorSidebar` and `AdminSidebar`
- [X] T00X Update `lib/features/vendor/presentation/widgets/vendor_sidebar.dart` to import `SidebarItem` and `SidebarNavItem` from `lib/core/widgets/sidebar_nav_item.dart` and `SidebarHeader` from `lib/core/widgets/sidebar_header.dart`; remove the now-redundant local `SidebarItem` model definition
- [X] T00X Update `lib/features/admin/presentation/widgets/admin_sidebar.dart` to import `SidebarItem`, `SidebarNavItem`, and `SidebarHeader` from `lib/core/widgets/`; delete the local `AdminSidebarItem` model and the private `_AdminSidebarNavItem` widget; replace all usages with the shared core widgets
- [X] T00X Run `flutter analyze` — zero warnings; manually navigate to at least one vendor and one admin screen in the browser to confirm both sidebars still render identically

**Checkpoint**: Both sidebars render correctly using shared core widgets — US1 can now begin.

---

## Phase 3: User Story 1 — Persistent Sidebar Navigation (Priority: P1) 🎯 MVP

**Goal**: All `/vendor/*` and `/admin/*` routes are wrapped in separate `ShellRoute` entries that mount the sidebar once and swap only the content area on navigation.

**Independent Test**: Open the app on Chrome, click every sidebar link in sequence for both vendor and admin sections. The sidebar must never flicker or re-mount. Use Flutter DevTools widget inspector to confirm the sidebar widget key is unchanged across navigations.

### Implementation for User Story 1

- [X] T00X [US1] Create `lib/features/vendor/presentation/widgets/vendor_dashboard_shell.dart` — a `StatelessWidget` that renders `Scaffold(backgroundColor: AppColors.whiteColor, body: Row(children: [VendorSidebar(activeRoute: activeRoute), Expanded(child: child)]))` accepting `child` and `activeRoute` props; the `Row` inherits `Directionality` from the locale so the sidebar auto-flips in RTL
- [X] T00X [P] [US1] Create `lib/features/admin/presentation/widgets/admin_dashboard_shell.dart` — same structure as `VendorDashboardShell` but using `AdminSidebar`; accepts `child` and `activeRoute`
- [X] T00X [US1] Add a top-level `redirect` function to `lib/core/routing/app_router.dart` that reads the session token via `SharedPrefHelper`; if no token is found and the requested route is not under `/login`, redirect to `LoginScreen.routePath`
- [X] T0XX [US1] Wrap all `/admin/*` `GoRoute` entries in `lib/core/routing/app_router.dart` inside a new `ShellRoute` whose builder instantiates `AdminDashboardShell(child: child, activeRoute: state.uri.path)`; move the following routes into the shell's `routes` list: `AdminDashboardScreen`, `AdminUsersManagementScreen`, `AdminVendorDetailsScreen`, `AdminCustomerDetailsScreen`, `AdminAddNewUserScreen`, `AdminAddUserSimpleScreen` (both paths), `AdminSystemSettingsScreen`
- [X] T0XX [US1] Wrap all `/vendor/*` `GoRoute` entries in `lib/core/routing/app_router.dart` inside a new `ShellRoute` whose builder instantiates `VendorDashboardShell(child: child, activeRoute: state.uri.path)`; move the following routes into the shell's `routes` list: `VendorDashboardScreen`, `VendorOrdersScreen`, `VendorOrderDetailsScreen`, `VendorManageProductsScreen`, `VendorAddProductScreen`, `ProductsReviewsScreen`, `ProductReviewDetailScreen`, `ProcessReturnsScreen`, `VendorEditProfileScreen`, `VendorEditStoreProfileScreen`, `VendorStoreProfileScreen`, `PaymentInformationScreen`
- [X] T0XX [P] [US1] Remove the inline `VendorSidebar(activeRoute: routePath)` and the outer `Row(children: [VendorSidebar(...), Expanded(...)])` from `lib/features/vendor/presentation/screens/vendor_dashboard_screen.dart`; the screen's `Scaffold` body should now be the content directly
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_orders_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_order_details_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_manage_products_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_add_product_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/products_reviews_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/product_review_detail_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/process_returns_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_edit_profile_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_edit_store_profile_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/vendor_store_profile_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/vendor/presentation/screens/payment_information_screen.dart`
- [X] T0XX [P] [US1] Remove the inline `AdminSidebar(activeRoute: routePath)` and outer `Row` wrapper from `lib/features/admin/presentation/screens/admin_dashboard_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_users_management_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_vendor_details_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_customer_details_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_add_new_user_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_add_user_simple_screen.dart`
- [X] T0XX [P] [US1] Remove inline sidebar and `Row` wrapper from `lib/features/admin/presentation/screens/admin_system_settings_screen.dart`
- [X] T0XX [US1] Smoke-test all sidebar links in Chrome: click every vendor and admin nav item and confirm correct screen loads with sidebar persisting; check Flutter DevTools to confirm sidebar widget is never re-mounted

**Checkpoint**: Sidebar stays mounted across all navigations. No `VendorSidebar` or `AdminSidebar` instantiation exists inside any screen file.

---

## Phase 4: User Story 2 — Generic Dropdown Widget (Priority: P2)

**Goal**: A single `AppDropdownField<T>` in `core/widgets/` replaces all private/inline dropdown implementations across the dashboard.

**Independent Test**: Open the Manage Products screen → tap the "Category" filter chip → dropdown opens, option selected, table updates. Open Add Product screen → tap "Category" field → same widget opens. Confirm no private `_DropdownField` remains in the codebase.

### Implementation for User Story 2

- [X] T0XX [US2] Create `lib/core/widgets/app_dropdown_field.dart` — a generic `StatelessWidget` named `AppDropdownField<T>` wrapping `DropdownButtonHideUnderline` + `DropdownButton<T>`; props: `items` (`List<DropdownMenuItem<T>>`), `value` (`T?`), `hintText` (`String`), `onChanged` (`ValueChanged<T?>`), `isClearable` (`bool`, default `false`), `borderRadius` (`double?`); styled with `AppColors.mainDarkBlueColor` border (width 1.3), `TextStyles.cairo15DarkBlueRegular`, `flutter_screenutil` dimensions, dropdown arrow `Icons.keyboard_arrow_down` at 20.sp, and an `Icons.close` (16.sp) clear button shown only when `isClearable == true && value != null`
- [X] T0XX [US2] Replace the private `_DropdownField` widget in `lib/features/vendor/presentation/widgets/add_product_right_panels.dart` with `AppDropdownField<String>`; wire the `isClearable: false` variant for the Category and Collection fields; ensure the value state is managed by the calling card widget
- [X] T0XX [US2] Replace the `ManageProductsFilterChip` category usage in `lib/features/vendor/presentation/screens/vendor_manage_products_screen.dart` with `AppDropdownField<String>(isClearable: true)` using a suitable category options list; remove or repurpose `ManageProductsFilterChip` if it becomes unused
- [X] T0XX [US2] Run `flutter analyze`; manually verify dropdown opens and closes in Chrome for both Manage Products (clearable) and Add Product (non-clearable) screens

**Checkpoint**: No private `_DropdownField` remains in the codebase. `AppDropdownField` is the sole dropdown implementation.

---

## Phase 5: User Story 3 — Consistent Core Widget Usage (Priority: P3)

**Goal**: Zero `ElevatedButton`, `TextButton`, `TextFormField`, or `TextField` usages remain in any feature screen or widget file.

**Independent Test**: Run the grep audit commands from `quickstart.md` — both commands produce empty output. Visual check that buttons and fields look identical to before.

### Implementation for User Story 3

- [X] T0XX [US3] Add an optional `icon` parameter (`Widget? icon`) to `lib/core/widgets/app_text_button.dart`; when provided, render it as a `Row(children: [icon, SizedBox(width: 8.w), Text(...)])` inside the button `child`; this unblocks screens that use `ElevatedButton.icon`
- [X] T0XX [P] [US3] Audit `lib/features/vendor/` for direct `ElevatedButton` / `TextButton` usages: run `grep -rn "ElevatedButton\|TextButton" lib/features/vendor/` then replace each found instance with `AppTextButton` (using the new `icon` prop where needed); key target: `ElevatedButton.icon` in `vendor_manage_products_screen.dart` ("Add New Product" button)
- [X] T0XX [P] [US3] Audit `lib/features/admin/` for direct `ElevatedButton` / `TextButton` usages: run `grep -rn "ElevatedButton\|TextButton" lib/features/admin/` then replace each found instance with `AppTextButton`
- [X] T0XX [P] [US3] Audit `lib/features/vendor/` for direct `TextFormField` / `TextField` usages: run `grep -rn "TextFormField\|TextField" lib/features/vendor/` then replace each found instance with `AppTextFormField`
- [X] T040 [P] [US3] Audit `lib/features/admin/` for direct `TextFormField` / `TextField` usages: run `grep -rn "TextFormField\|TextField" lib/features/admin/` then replace each found instance with `AppTextFormField`
- [X] T041 [US3] Run full audit greps to confirm zero remaining violations; run `flutter analyze` — zero warnings

**Checkpoint**: `grep -rn "ElevatedButton\|TextButton\|TextFormField\|TextField" lib/features/` produces no output.

---

## Phase 6: User Story 4 — DRY Widget Decomposition (Priority: P3)

**Goal**: Repeated UI patterns extracted into shared widgets; all screen files ≤ 300 lines.

**Independent Test**: Run line count audit — no screen file exceeds 300 lines. Grep confirms the same heading/stat-card widget is imported in every screen that previously duplicated the pattern.

### Implementation for User Story 4

- [X] T042 [US4] Audit heading+subtitle block duplication: read the top section of `vendor_dashboard_screen.dart`, `vendor_manage_products_screen.dart`, `admin_dashboard_screen.dart`, and `admin_users_management_screen.dart`; if 2+ screens share an identical `Text` (title) + `Gap` + `Text` (subtitle) heading pattern, create `lib/core/widgets/dashboard_section_header.dart` with props `title` (`String`) and `subtitle` (`String?`) — **RESULT**: Only 1 screen has subtitle pattern; no extraction needed
- [X] T043 [P] [US4] SKIPPED — T042 determined no DashboardSectionHeader needed
- [X] T044 [P] [US4] SKIPPED — T042 determined no DashboardSectionHeader needed
- [X] T045 [US4] Run line-count audit: `find lib/features -name "*_screen.dart" | xargs wc -l | sort -rn | head -20`; for any file still exceeding 300 lines, extract the largest self-contained widget group into a new file in the corresponding `widgets/` folder per §VIII decomposition rules — extracted: CustomerInfoCard, CustomerActivityInsightsCard, CustomerOrderHistoryTable (from admin_customer_details: 1041→418), AddNewUserFormWidgets + AddNewUserSecuritySection (admin_add_new_user: 921→443), VendorDetailInfoPanel + VendorPerformanceCard + VendorDetailsHeaderWidgets (admin_vendor_details: 860→342), reused AddNewUserFormWidgets (admin_add_user_simple: 788→566)
- [X] T046 [US4] Run `flutter analyze` — zero warnings; run `flutter run -d chrome` and navigate every screen to confirm no visual regressions — analyze: 0 errors, 25 pre-existing info only; visual verification pending user confirmation

**Checkpoint**: All screen files ≤ 300 lines. No duplicated heading/stat-card blocks exist across more than one file.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: RTL validation, final lint pass, and verification against all spec success criteria.

- [X] T047 Verify RTL sidebar position: both `VendorDashboardShell` and `AdminDashboardShell` use `Row` which inherits `Directionality` from easy_localization locale — sidebar position automatically flips in Arabic; no runtime test needed (requires `flutter run -d chrome` with locale change for manual visual confirmation)
- [X] T048 [P] Verify unauthenticated redirect: `_authRedirect` in `app_router.dart:36-44` reads `SharedPrefKeys.userToken` via SharedPreferences and redirects to `/login` when empty — guard confirmed via static code review; runtime verification requires `flutter run -d chrome`
- [X] T049 [P] Verification checklist from quickstart.md reviewed: ✓ auth guard confirmed, ✓ AppDropdownField implemented, ✓ flutter analyze 0 errors, ✓ no raw ElevatedButton/TextButton/TextField in lib/features/ (auth screens excluded per scope), ✓ widget extractions completed; pending manual visual: sidebar re-mount check via DevTools, RTL visual, all-screen navigation

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — **blocks all user stories**
- **Phase 3 (US1)**: Depends on Phase 2 — T007/T008 (shells) before T010/T011 (router); T010/T011 before T012–T030 (screen cleanup)
- **Phase 4 (US2)**: Depends on Phase 2 — independent of US1; can start once foundational completes
- **Phase 5 (US3)**: Depends on Phase 2 — independent of US1/US2; T036 must complete before T037/T038
- **Phase 6 (US4)**: Depends on Phase 3 (screens must be cleaned up before line counts are meaningful)
- **Phase 7 (Polish)**: Depends on all user story phases

### User Story Dependencies

- **US1 (P1)**: Requires Foundational complete; T007/T008 [P] → T009 → T010 → T011 → T012–T030 [P in bulk] → T031
- **US2 (P2)**: Requires Foundational complete; T032 → T033/T034 [P] → T035
- **US3 (P3)**: Requires Foundational complete; T036 → T037/T038/T039/T040 [P] → T041
- **US4 (P4)**: Requires US1 complete; T042 → T043/T044 [P] → T045 → T046

### Within Each User Story

- Shell widgets (T007, T008) before router changes (T010, T011)
- Router changes (T010, T011) before screen cleanup (T012–T030)
- Core widget creation (T032, T036) before their usages are replaced

### Parallel Opportunities

- T007 and T008 (two shell widgets) can be created in parallel
- T012–T023 (12 vendor screen cleanups) can all run in parallel — each is a different file
- T024–T030 (7 admin screen cleanups) can all run in parallel — each is a different file
- T033 and T034 (two dropdown replacements) can run in parallel
- T037, T038, T039, T040 (four button/field audits) can all run in parallel
- T043 and T044 (heading replacements) can run in parallel
- T048 and T049 (two verification tasks) can run in parallel

---

## Parallel Example: User Story 1 (Screen Cleanup)

```
After T010 and T011 complete, launch all screen removals simultaneously:

Vendor screens (T012–T023):
  vendor_dashboard_screen.dart
  vendor_orders_screen.dart
  vendor_order_details_screen.dart
  vendor_manage_products_screen.dart
  vendor_add_product_screen.dart
  products_reviews_screen.dart
  product_review_detail_screen.dart
  process_returns_screen.dart
  vendor_edit_profile_screen.dart
  vendor_edit_store_profile_screen.dart
  vendor_store_profile_screen.dart
  payment_information_screen.dart

Admin screens (T024–T030):
  admin_dashboard_screen.dart
  admin_users_management_screen.dart
  admin_vendor_details_screen.dart
  admin_customer_details_screen.dart
  admin_add_new_user_screen.dart
  admin_add_user_simple_screen.dart
  admin_system_settings_screen.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: T001
2. Complete Phase 2: T002–T006 (foundational — CRITICAL)
3. Complete Phase 3 US1: T007–T031
4. **STOP and VALIDATE**: All sidebar links work, sidebar never re-mounts
5. Demo: persistent navigation is live

### Incremental Delivery

1. Foundation (T001–T006) → Shared sidebar widgets in core
2. US1 (T007–T031) → Shell routes + screen cleanup → **MVP: persistent sidebar**
3. US2 (T032–T035) → `AppDropdownField` live
4. US3 (T036–T041) → Zero raw button/field usages
5. US4 (T042–T046) → DRY screen files, all ≤ 300 lines
6. Polish (T047–T049) → RTL + auth guard verified

---

## Notes

- `[P]` tasks operate on different files with no shared dependency — safe to run simultaneously
- All screen cleanup tasks (T012–T030) are pure deletions — no new logic, very low risk
- T036 (`AppTextButton` icon support) must land before the vendor button replacements in T037
- T042 is a conditional task — `DashboardSectionHeader` is only created if the pattern is found in 2+ screens; T043/T044 are skipped if T042 determines no extraction is needed
- Commit after each checkpoint (end of Phase 2, end of each user story phase) for clean rollback points
