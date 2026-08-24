# Implementation Plan: Vendor API Integration

**Branch**: `004-vendor-api-integration` | **Date**: 2026-06-19 | **Spec**: `specs/004-vendor-api-integration/spec.md`  
**Input**: Feature specification from `/specs/004-vendor-api-integration/spec.md`

---

## Summary

Wire existing static vendor UI screens (Dashboard, Orders, Products, Store Profile, Reviews, Returns, Edit Profile) to live backend APIs; add three admin-side features: sequential vendor+brand account creation, product action wiring in VendorProductsTable, and a new Categories management screen. All data flows through Retrofit services → repository impls → Cubits → BlocBuilder/BlocListener. Domain layer is omitted throughout (pure pass-through). Authentication is handled by the existing DioClient 401 interceptor.

Phases 1–10 are complete (see `tasks.md`). This document focuses on **Phases 11–13** added 2026-06-19.

---

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x  
**Primary Dependencies**: flutter_bloc (Cubits), get_it, go_router, retrofit + dio, freezed, json_serializable, easy_localization, flutter_screenutil, infinite_scroll_pagination, dartz  
**Storage**: N/A (all data from REST API; session cache via BrandService singleton)  
**Testing**: flutter_test, bloc_test, mockito  
**Target Platform**: Web (Flutter Web, Chrome) + mobile (iOS/Android)  
**Project Type**: Mobile/web admin + vendor dashboard  
**Performance Goals**: 60 fps; cold start ≤ 3 s; Dio connect ≤ 10 s, receive ≤ 15 s  
**Constraints**: All dimensions via flutter_screenutil; all strings via easy_localization; no inline hex/TextStyle  
**Scale/Scope**: ~15 vendor/admin screens; ~30 API endpoints

---

## Constitution Check

*GATE: Must pass before implementation. All gates confirmed passing.*

| Gate | Status | Notes |
|------|--------|-------|
| Clean Architecture layers | ✅ PASS | Domain omitted (pure pass-through); Cubit comment required |
| No cross-feature imports | ✅ PASS | Admin product delete goes through `AdminApiService`, not `ProductsApiService` |
| `UserRole.brandOwner` (not `.vendor`) | ✅ PASS | Confirmed throughout |
| `Either<ApiErrorHandler, T>` on all repo returns | ✅ PASS | Left is `ApiErrorHandler.handle(e)`; no Failure wrapper |
| `result.fold()` in Cubit (no bare try/catch) | ✅ PASS | All methods use fold |
| Enums in `constants.dart` with `@JsonValue` | ✅ PASS | UserGender, OrderStatus, IssueType, IssueStatus already there |
| `@freezed` states | ✅ PASS | All Cubit states are sealed unions |
| `AppNotifications` for item-level feedback | ✅ PASS | No `AppDialogs` for item-level |
| `ErrorRetryWidget` for screen-level errors | ✅ PASS | First-page failures use ErrorRetryWidget |
| `infinite_scroll_pagination` for unbounded lists | ✅ PASS | Categories uses PagingController |
| No new structural widget types | ✅ PASS | Categories uses AppTable/AppTextFormField/AppTextButton only |
| Retry on brand creation failure (not full re-submit) | ✅ PASS | Only POST /brands retried; vendor user not re-created |

---

## Project Structure

### Documentation (this feature)

```text
specs/004-vendor-api-integration/
├── plan.md              # This file
├── research.md          # Phase 0 output (updated 2026-06-19 for US8–10 decisions)
├── data-model.md        # Phase 1 output (updated 2026-06-19 for US8–10 models)
├── quickstart.md        # Phase 1 output
├── contracts/
│   └── api-contracts.md # Updated 2026-06-19 with admin/categories endpoints
└── tasks.md             # All phases (1–10 existing + 11–13 new)
```

### Source Code — New Directories for Phases 11–13

```text
lib/features/categories/          ← NEW feature (US10)
├── data/
│   ├── apis/
│   │   ├── categories_api.dart
│   │   └── categories_api_service.dart
│   ├── models/
│   │   ├── category_model.dart
│   │   └── category_request_model.dart
│   └── repos/
│       └── categories_repo_impl.dart
└── presentation/
    ├── cubits/
    │   ├── categories_cubit.dart
    │   └── categories_state.dart
    └── screens/
        └── categories_management_screen.dart

lib/core/network/models/
└── category_content_model.dart   ← PROMOTED from store/data/models/ (US10)

lib/features/users/data/models/   ← EXTENDED (US8)
├── vendor_create_request_model.dart
└── brand_create_request_model.dart

lib/features/users/presentation/widgets/
└── add_new_user_vendor_info_section.dart  ← NEW (US8)
```

### Modified Files — Phases 11–13

```text
lib/features/admin/data/apis/admin_api_service.dart        ← +createBrandOwner, +createBrand, +deleteProduct
lib/features/users/data/repos/users_repo_impl.dart         ← +createBrandOwner, +createBrand, +deleteVendorProduct
lib/features/users/presentation/cubits/users_state.dart    ← +vendor+brand creation states, +vendorProductDelete states
lib/features/users/presentation/cubits/users_cubit.dart    ← +createVendorWithBrand, +retryBrandCreation, +deleteVendorProduct
lib/features/users/presentation/screens/add_new_user_screen.dart  ← +vendor info section, wired submit
lib/features/users/presentation/widgets/vendor_products_table.dart ← fixed navigation + delete
lib/features/store/data/models/brand_category_model.dart   ← import from core instead of local defs
lib/core/routing/app_router.dart                           ← +/admin/categories, +extra on edit-product
lib/features/admin/presentation/widgets/admin_sidebar.dart ← +Categories item
lib/core/di/dependency_injection.dart                      ← +CategoriesApiService/Repo/Cubit
assets/langs/en.json                                       ← new keys for US8–10
assets/langs/ar.json                                       ← new keys for US8–10
```

---

## Complexity Tracking

No constitution violations. All decisions justified below.

| Decision | Justification |
|----------|---------------|
| Admin product delete via `AdminApiService` (not `ProductsApiService`) | Avoids cross-feature import; `DELETE /products/:id` is accessible with admin auth; keeps admin flow self-contained in `AdminApiService` |
| `CategoryContent` promoted to `core/network/models/` | Used by both `store` feature (BrandCategoryModel) and new `categories` feature — promotion required before second usage per Principle X |
| Category CRUD methods stubbed | Backend endpoints not yet in v4.0 API contracts; stubbing preserves complete UI and blocks no implementation work |
| `UsersCubit` owns vendor+brand creation | Admin vendor onboarding is a users-management concern; avoids adding an unrelated admin Cubit for a single multi-step flow |

---

## Phase 11: User Story 8 — Admin Creates Vendor Account and Brand (Priority: P1)

**Goal**: Wire the currently no-op vendor submit form to sequentially create a vendor user (`POST /admin/brand-owners`) and a brand (`POST /brands`). Handle the partial-failure retry scenario where vendor creation succeeds but brand creation fails.

**Key Decisions**:
- Two-step sequential flow owned entirely by `UsersCubit` using `result.fold()` from dartz
- `_createdVendorId` retained in Cubit for brand-creation retry without re-submitting vendor data
- "Basic Vendor Information" section inserted as first section in vendor form (before Visual Identity); single-page scroll preserved
- `AdminApiService` hosts both `createBrandOwner` and `createBrand` — no cross-feature imports
- Brand payload sends English name/description only (`name.en`); Arabic fields filled by vendor later

**State variants added to `UsersState`**:
```dart
const factory UsersState.createVendorWithBrandLoading() = CreateVendorWithBrandLoading;
const factory UsersState.createVendorWithBrandSuccess() = CreateVendorWithBrandSuccess;
const factory UsersState.createVendorError({required String message}) = CreateVendorError;
const factory UsersState.createBrandError({required String message}) = CreateBrandError;
```

**New models**:
- `VendorCreateRequestModel` — payload for `POST /admin/brand-owners`
- `CreateBrandOwnerResponseModel` + `CreateBrandOwnerApiResponse` — response from vendor creation (carries new vendor `id`)
- `BrandCreateRequestModel` — payload for `POST /brands` (en-only name; imports `BrandName`/`BrandNameLocale` from core)

**Independent Test**: Fill all vendor + brand fields on AddNewUserScreen (Vendor type) → tap "Create Vendor User" → verify AppNotifications.showSuccess() → verify vendor appears in users list. Then repeat with `POST /brands` returning 500 → verify "Retry Brand Creation" button appears and retry re-attempts brand creation only.

*Tasks*: T087–T095 — see `tasks.md`

---

## Phase 12: User Story 9 — Product Action Wiring in VendorProductsTable (Priority: P1)

**Goal**: Fix the three broken product actions in `VendorProductsTable`: View and Edit currently navigate to `/admin/edit-product` with no product ID (opening a blank screen); Delete has `onTap: null`.

**Key Decisions**:
- Navigation fix: `context.go(adminEditProductPath, extra: product.id)` — no new route, only extra passing added
- `app_router.dart` route reads `state.extra as String?` and passes it to `AddEditProductScreen`; null extra = add mode
- Delete flow: confirmation dialog → `UsersCubit.deleteVendorProduct(id)` → update displayed list state
- `AdminApiService` extended with `deleteProduct(productId)` to avoid cross-feature dependency on `ProductsApiService`
- `UsersCubit` re-emits `vendorProductsSuccess` with the deleted item removed on success

**State variants added to `UsersState`**:
```dart
const factory UsersState.vendorProductDeleteLoading() = VendorProductDeleteLoading;
const factory UsersState.vendorProductDeleteSuccess() = VendorProductDeleteSuccess;
const factory UsersState.vendorProductDeleteError({required String message}) = VendorProductDeleteError;
```

**Independent Test**: Open VendorDetailsScreen for a vendor with products → tap "Edit" on any row → verify AddEditProductScreen opens with all fields pre-filled → tap "Delete" on another row → confirm dialog → verify row removed + AppNotifications.showSuccess().

*Tasks*: T096–T100 — see `tasks.md`

---

## Phase 13: User Story 10 — Admin Categories Management (Priority: P2)

**Goal**: New "Categories" section in admin sidebar. Screen lists all categories (main + sub) from `GET /api/v1/categories`, partitions flat list by `level` into main categories and their sub-categories (grouped by `parentId`). CRUD stubs in place for when backend confirms endpoints.

**Key Decisions**:
- `CategoryContent` / `CategoryLocaleContent` promoted to `lib/core/network/models/category_content_model.dart` before second usage (already used by `BrandCategoryModel`; categories feature = second usage)
- Flat list partition: `level == 0` → main categories; `level > 0` → sub-categories keyed by `parentId` — no second API call
- CRUD methods fully declared but body-stubbed with `// TODO(#categories-crud)` until backend confirms endpoint paths
- UI: expand-in-place `ExpansionTile` accordion for sub-categories; no new structural widget types introduced
- Categories `SidebarItem` added between "Process Returns" and "System Settings"

**`CategoriesState` variants**:
```dart
const factory CategoriesState.initial() = _Initial;
const factory CategoriesState.fetchLoading() = CategoriesFetchLoading;
const factory CategoriesState.fetchSuccess(List<CategoryModel> categories) = CategoriesFetchSuccess;
const factory CategoriesState.fetchError({required String message}) = CategoriesFetchError;
const factory CategoriesState.createLoading() = CategoryCreateLoading;
const factory CategoriesState.createSuccess() = CategoryCreateSuccess;
const factory CategoriesState.createError({required String message}) = CategoryCreateError;
const factory CategoriesState.updateLoading() = CategoryUpdateLoading;
const factory CategoriesState.updateSuccess() = CategoryUpdateSuccess;
const factory CategoriesState.updateError({required String message}) = CategoryUpdateError;
const factory CategoriesState.deleteLoading() = CategoryDeleteLoading;
const factory CategoriesState.deleteSuccess() = CategoryDeleteSuccess;
const factory CategoriesState.deleteError({required String message}) = CategoryDeleteError;
```

**Independent Test**: Open /admin/categories → verify main categories list loads from GET /api/v1/categories → expand a main category → verify sub-categories appear → tap "Add Main Category" → verify form appears (stub response acceptable until backend confirms).

*Tasks*: T101–T111 — see `tasks.md`

---

## Dependencies & Execution Order (Phases 11–13)

- **Phase 11 (US8)**: Can start immediately — depends only on `AdminApiService` (already registered) and `BrandName`/`BrandNameLocale` from core (already exists from Phase 1). T087, T088, T089 are parallel.
- **Phase 12 (US9)**: Can start in parallel with Phase 11 — T096 (router) and T097 (state) are parallel with each other; T098 depends on T097; T099 depends on T096 and T098.
- **Phase 13 (US10)**: Can start in parallel with Phases 11 and 12 — T101, T102, T103, T104 are parallel; T105 depends on T102; T106 depends on T105; T107 depends on T104 and T106; T108 depends on T107; T109 depends on T108; T110 depends on T109.

### Parallel Team Strategy (after Phase 10)

- Developer A: Phase 11 (US8 — Admin Vendor+Brand Creation)
- Developer B: Phase 12 (US9 — VendorProductsTable Wiring)
- Developer C: Phase 13 (US10 — Categories Management)
- All three converge on final `flutter analyze` + PR

---

## Notes

- Run `build_runner` after T090 (AdminApiService Retrofit changes), after T105 (CategoriesApiService), and at phase-end checkpoints T095, T100, T111
- Run localization generation after T094, T099, T109 (when locale keys are added)
- `UserRole.brandOwner` is the sole vendor identity — `UserRole.vendor` is forbidden in any new code
- Category CRUD stubs must include `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints` — not silent no-ops
- The `AddEditProductScreen` `productId` parameter name must match what is already used in vendor context — verify before wiring the admin route extra
