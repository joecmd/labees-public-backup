# Implementation Plan: Dashboard Screen UI & Functional Fixes

**Branch**: `007-dashboard-screen-fixes` | **Date**: 2026-06-25 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/007-dashboard-screen-fixes/spec.md`

## Summary

A batch of corrective fixes across already-wired dashboard screens. The work is overwhelmingly
**brownfield modification, not new construction**: every target feature (orders, products, reviews,
returns, users, store, categories, profile) already has a Cubit, repo, API service, and screens in
`lib/features/`. The plan addresses (1) two global theme/loading defects, (2) save-then-reflect data
flow on three edit screens, (3) order-status lifecycle controls, (4) a fully functional Add/Edit
Product flow, (5) validation + control consistency on the Add New User and detail screens, (6) returns
issue-type/status presentation parity between admin and vendor, (7) categories/store dialog-cancel
crashes and theming, and (8) Manage Products / Product Reviews parity with the `static_ui/` reference
plus server-side review rating filtering.

Technical approach: reuse existing core infrastructure (`AppTable`, `AppDropdownField`,
`GenderToggle`, `AppTextFormField`, `AppTextButton`, `ErrorRetryWidget`, `app_regex`, `AppColors`),
add a global `textSelectionTheme` to the app `ThemeData`, and follow the Static-to-Dynamic Wiring
principle (VII) when bringing Manage Products / Product Reviews to design parity from `static_ui/`.
No new feature folders, no new Cubits, no new enums (the `OrderStatus` enum already contains
`cancellationRequested`, which the spec mandates be retained in the enum but suppressed in the UI).

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x
**Primary Dependencies**: flutter_bloc (Cubits), get_it, go_router, retrofit + dio + pretty_dio_logger, freezed, json_serializable, easy_localization (ar/en), flutter_screenutil, dartz, cached_network_image, image_picker/file_picker (existing upload mechanism)
**Storage**: Remote REST API; SharedPreferences (via `shared_pref_helper`) and flutter_secure_storage for tokens — unchanged by this feature
**Testing**: flutter_test, bloc_test, mockito
**Target Platform**: Flutter Web (dashboard, run via `-d chrome`); design size 1280×900
**Project Type**: Single Flutter application (admin/vendor dashboard)
**Performance Goals**: 60 fps; Dio timeouts ≤10 s connect / ≤15 s receive; paginated lists via the app table pagination row
**Constraints**: Zero `flutter analyze` warnings; RTL (ar/en) correctness; no hard-coded pixels/colors/strings; no files > 300 lines; static UI is visual source of truth for Manage Products & Product Reviews item layouts
**Scale/Scope**: ~13 user stories spanning 9 existing feature folders; ~20 screens/widgets touched; no new backend

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Clean Architecture | ✅ PASS | All edits stay within existing presentation/data layers; no cross-feature imports. Reviews `rating` filter and vendor-returns endpoint use existing repos/api services. Domain layer remains omitted where already omitted (pure pass-through). |
| II. SOLID / DI | ✅ PASS | No `new ConcreteClass()` outside DI; all new wiring (logo upload, rating filter) reuses existing `get_it`-registered services. |
| III. UX Consistency | ✅ PASS | Reuses `AppColors`, `AppTextStyles`, `flutter_screenutil`, `easy_localization`. New: global `textSelectionTheme` in `labees_app.dart` ThemeData (FR-001). Any new color/text style added to theme files first. |
| IV. Testing | ✅ PASS | Constitution v2.0.0 §IV makes automated testing OPTIONAL (no MUST-level test requirements). This feature verifies correctness manually via the quickstart.md checklist + `flutter analyze`. No test tasks required; this is fully compliant, not a deviation. |
| V. Code Quality | ✅ PASS | Deferred/removed UI commented in-place with `// TODO(#<issue>):` per the dead-code exception (returns status-advance buttons, issue/return status controls). No new enums; `cancellationRequested` retained in `OrderStatus`. Files kept ≤300 lines via existing widget decomposition. |
| VI. Performance | ✅ PASS | Manage Products listing uses the app table + pagination row; images via `cached_network_image`; uploads off main isolate via existing picker/upload path. |
| VII. Static-to-Dynamic Wiring | ✅ PASS (CRITICAL) | Manage Products, Product Reviews, Add/Edit Product, vendor products table mirror `static_ui/` widget trees. Wire values only; do not restructure. Components lacking model backing → comment out with `// TODO(#<issue>):`. |
| VIII. Loading/Error/Success States | ✅ PASS | Table loading unified to Users Management presentation (FR-002); order-history/vendor-product loading reused; errors via `ErrorRetryWidget` (screen) or `AppDialogs` (item); save-success reflects via state-driven rebuild + `AppNotifications`. |
| IX. Cubit & State Conventions | ✅ PASS | One Cubit per feature preserved; new operations added as loading/success/error triads with `buildWhen`/`listenWhen`; `maybeWhen`/`whenOrNull` in builders/listeners. Simple UI toggles (gender read/edit, expansion) stay `setState` where they qualify. |
| X. Core Infrastructure Reuse | ✅ PASS | `AppTable`, `AppDropdownField`, `GenderToggle`, `AppTextFormField`, `AppTextButton`, `app_regex`, `app_dialogs`, existing upload helper reused. Missing params added to core widgets, not duplicated. |

**Result**: PASS — all principles satisfied (testing is OPTIONAL under constitution v2.0.0 §IV; manual
verification used). No violations requiring Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/007-dashboard-screen-fixes/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (endpoint touchpoints)
│   └── api-touchpoints.md
├── checklists/
│   └── requirements.md  # (already present)
└── tasks.md             # Phase 2 output (/speckit.tasks — NOT created here)
```

### Source Code (repository root)

Existing feature folders are modified in place. No new feature folders are created.

```text
lib/
├── labees_app.dart                       # FR-001: add textSelectionTheme to ThemeData
├── core/
│   ├── themes/app_colors.dart            # selection/highlight color (reuse or add)
│   ├── themes/app_text_styles.dart       # any new style added here first
│   ├── widgets/app_table.dart            # FR-002 unified loading presentation
│   ├── widgets/app_table_pagination_row.dart
│   ├── widgets/app_dropdown_field.dart   # category dropdowns, gender dropdown
│   ├── widgets/gender_toggle.dart        # vendor-form gender control reused on customer/details
│   ├── widgets/app_text_form_field.dart  # add missing params if needed (no wrappers)
│   ├── widgets/app_text_button.dart      # in-button spinner state (FR-029)
│   ├── widgets/error_retry_widget.dart
│   └── helpers/{app_regex,app_dialogs,constants}.dart
│
├── features/
│   ├── orders/      presentation/{screens/order_details_screen.dart, widgets/order_details_widgets.dart, order_progress_timeline.dart}  # US3
│   ├── products/    data/{models,repos,apis}/* + presentation/{screens/add_edit_product_screen.dart, screens/manage_products_screen.dart, widgets/*}  # US4, US10
│   ├── reviews/     data/{apis,repos}/* + presentation/{cubits, screens/products_reviews_screen.dart, widgets/*}  # US11
│   ├── returns/     presentation/{screens/process_returns_screen.dart, vendor_returns_screen.dart, widgets/return_card.dart, return_filter_row.dart, return_status_badge.dart}  # US8
│   ├── users/       presentation/{screens/add_new_user_screen.dart, customer_details_screen.dart, vendor_details_screen.dart, widgets/*}  # US2,5,6,7
│   ├── store/       presentation/{screens/store_profile_screen.dart, edit_store_profile_screen.dart, widgets/store_profile_hero.dart}  # US12,13
│   ├── categories/  presentation/{screens/categories_management_screen.dart, widgets/category_expansion_tile.dart}  # US9
│   └── profile/     presentation/{screens/edit_profile_screen.dart, widgets/*}  # US2

static_ui/lib/features/...   # READ-ONLY visual reference for Manage Products & Product Reviews
```

**Structure Decision**: Single Flutter application; modify existing feature folders in place following
Clean Architecture (presentation/data) already established. The `static_ui/` project is treated as a
read-only design source of truth (Principle VII) for the Manage Products and Product Reviews item
layouts only — its code is referenced, never imported.

## Complexity Tracking

> No constitution violations. Section intentionally empty.
