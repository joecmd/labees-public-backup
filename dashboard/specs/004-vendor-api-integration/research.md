# Research: Vendor API Integration

**Branch**: `004-vendor-api-integration` | **Date**: 2026-06-16  
**Source**: Spec clarifications (session 2026-06-16), API contract (`mobile-dashboard-api-contracts v4.0.md`), codebase analysis

---

## All NEEDS CLARIFICATION Items — Resolved

All architectural unknowns were resolved via the spec clarification session. No open questions remain.

---

## Decision Log

### 1. BrandService Architecture

**Decision**: A `BrandService` `@lazySingleton` in `lib/features/vendor/data/services/brand_service.dart` fetches `GET /brands/me` once on first vendor screen load. It caches the full `BrandModel` in memory. All vendor Cubits inject `BrandService` via GetIt and read `brandService.brandId` synchronously.

**Rationale**: Prevents N independent calls to `GET /brands/me` from N vendor Cubits. The session cache is invalidated on logout (dispose).

**Alternatives considered**:
- Store `brandId` in SharedPreferences after login → rejected: not included in login response; extra complexity
- Each Cubit fetches independently → rejected: wasteful N calls; spec clarification explicitly rejected this

---

### 2. Order Status State Machine Location

**Decision**: State machine is hardcoded in Flutter widgets — no `allowedTransitions[]` field in models.

**Implementation**:
- `pending` → renders "Mark as Preparing" button only
- `preparing` → renders "Mark as Out for Delivery" button only
- All other statuses → no advance button rendered

**Rationale**: Spec clarification confirmed: "Hardcode the valid state machine in Flutter." Backend enforces the same transitions and returns errors on invalid ones.

---

### 3. Issue Status State Machine Location

**Decision**: State machine is hardcoded in Flutter widgets.

**Implementation**:
- `submitted` → renders "Move to Under Review" button only
- `under_review` → renders "Resolve" and "Reject" buttons
- All other statuses (`resolved`, `rejected`) → no advance button

**Rationale**: Consistent with order status approach. Spec clarification confirmed.

---

### 4. Concurrent Image Upload Failure Handling

**Decision**: Retry each failed upload once automatically. If the retry also fails, silently remove that image from the displayed image list. Product save continues with successfully uploaded URLs.

**Implementation in ProductsCubit**:
```dart
Future<String?> _uploadWithRetry(File image) async {
  final r1 = await _uploadRepo.uploadImage(image);
  if (r1.isRight()) return r1.getOrElse((_) => null);
  final r2 = await _uploadRepo.uploadImage(image); // single retry
  return r2.getOrElse((_) => null);
}
// null return → silently drop from displayed list
```

**Rationale**: Spec clarification confirmed: "Retry each failed upload once. If retry still fails, silently drop that image."

---

### 5. BrandService Failure Handling

**Decision**: If `GET /brands/me` fails on first vendor screen load, show `ErrorRetryWidget` on that screen. The retry callback calls `BrandService.init()` again.

**Rationale**: Spec clarification confirmed: "Show ErrorRetryWidget on the first vendor screen that triggered the load; retry re-invokes BrandService.init()."

---

### 6. Domain Layer Decision

**Decision**: Domain layer **omitted** for ALL vendor sub-features.

**Rationale**:
- All repository methods are pure pass-through: the use case would do nothing but `return _repo.method(params)`
- Single stable backend; no need for test-double repo abstraction at domain level
- No cross-screen repository sharing

**Comment required** in each Cubit:
```dart
// Domain layer omitted: pure pass-through — no business logic required.
```

**Exception noted**: Product image upload retry is Cubit-level orchestration (not domain business logic). The retry logic lives in the Cubit, not a use case. Domain layer still omitted.

---

### 7. Upload Service Promotion to Core

**Decision**: `POST /uploads/images` is used by 3 features (products, store profile, profile). Per Principle X, the service must be in `lib/core/network/upload_api_service.dart` before the second usage.

**Impact**: `UploadResponseModel` promoted from `profile/data/models/` to `core/network/models/upload_response_model.dart`. The existing `profile_api_service.dart` upload method is removed in favor of the shared service.

---

### 8. Reviews Pagination Shape Difference

**Decision**: Create `ReviewsPaginationModel` with fields `{currentPage, totalPages, totalItems, limit}` separately from the standard `PaginationModel` in `core/network/models/` which uses `{page, limit, total, totalPages}`.

**Rationale**: Brand reviews and product reviews endpoints return a different pagination envelope. Creating a dedicated model avoids nullable field hacks on the core model.

---

### 9. VendorReturnsScreen vs ProcessReturnsScreen

**Decision**: `process_returns_screen.dart` is the admin returns screen (`GET /admin/orders/issues`). A new `vendor_returns_screen.dart` is created for vendor brand issues (`GET /brands/:brandId/issues`).

**Rationale**: The two screens serve different roles, call different endpoints, and show different contextual information (vendor sees `trackingId` + `customer.fullName`; admin sees broader info).

---

### 10. 003 AppDialogs → AppNotifications Migration

**Decision**: Included in scope as final phase of 004 per spec clarification. All screens from `003-auth-admin-api-impl` that use `AppDialogs.showDialogError()` / `AppDialogs.showDialogSuccess()` for item-level feedback (not screen-level load failures) must be replaced with `AppNotifications.showError()` / `AppNotifications.showSuccess()` via `BlocListener`.

**Scope boundary**: `ErrorRetryWidget` usages remain unchanged. Only item-level dialog feedback is migrated.

---

### 11. Vendor Orders — New Service vs. Extension

**Decision**: Create a separate `VendorOrdersApiService` for brand-scoped order endpoints (`GET /brands/:brandId/orders`, `GET /brands/:brandId/orders/:orderId`, `PATCH /brands/:brandId/orders/:orderId/status`). The existing `OrdersApiService` handles admin endpoints unchanged.

**Rationale**: Mixing admin (`/admin/orders`) and vendor (`/brands/:brandId/orders`) endpoints in one service creates confusion about auth scopes. Separate services keep the auth intent explicit.

---

### 12. `AddProductCollectionCard` and `AddProductTagsCard` Handling

**Decision**: These widgets have no corresponding fields in the `POST /products` or `PUT /products/:productId` API contract. They must be commented out in-place per FR-019a with `// TODO(#<issue>):` above each widget.

**Rationale**: Principle VII §4 and FR-006: silently deleting UI components is forbidden.

---

---

## Session 2026-06-19 — Decisions for US8, US9, US10

### 13. Two-Step Vendor + Brand Creation Flow

**Decision**: `UsersCubit` owns the two-step sequential flow. `POST /admin/brand-owners` is called first; on success the returned vendor `id` and the pending brand payload are retained in private Cubit fields. `POST /brands` is called second. On brand creation failure a "Retry Brand Creation" button triggers `UsersCubit.retryBrandCreation()`, which re-attempts `POST /brands` only — not vendor creation.

**Rationale**: Spec clarification confirmed: "Retry button — after brand creation fails the form stays open with all data intact; a 'Retry Brand Creation' button re-attempts only `POST /brands`." Both API calls go through `AdminApiService` (same service that handles other admin user operations) to keep the admin flow self-contained in the users feature.

**Alternatives considered**:
- Create a dedicated `VendorOnboardingCubit` → rejected: unnecessary Cubit; the flow fits naturally in `UsersCubit` which already manages user creation
- Rollback vendor on brand failure → rejected: spec clarification explicitly states "No automatic rollback of the vendor account is possible"

---

### 14. VendorProductsTable Navigation via Route Extra

**Decision**: Fix navigation by passing `product.id` as `state.extra` in `context.go(adminEditProductPath, extra: product.id)`. The `app_router.dart` builder for the `/admin/edit-product` route reads `state.extra as String?` and passes it to `AddEditProductScreen`. If `extra` is null, the screen opens in add-new mode. No new route path is created.

**Rationale**: The route already exists. Only the `extra` wiring is missing. `AddEditProductScreen` already has an optional `productId` parameter (used in vendor context) — the admin context uses the same screen and parameter without any layout changes.

---

### 15. Admin Product Delete Routed Through AdminApiService

**Decision**: `DELETE /products/:productId` for admin-context deletion is added to `AdminApiService` (not `ProductsApiService`). `UsersCubit` injects `AdminApiService` (already registered); `UsersRepoImpl.deleteVendorProduct()` calls `AdminApiService.deleteProduct()`.

**Rationale**: Constitution principle: "Cross-feature imports are forbidden; shared code MUST live in lib/core/." Having `users` feature import `ProductsApiService` from `products` feature violates this rule. `AdminApiService` already handles admin-level operations; admin has `admin | brand_owner` permission for product deletion per spec assumptions.

**Alternatives considered**:
- Inject `ProductsRepoImpl` into `UsersCubit` → rejected: cross-feature import violation
- Promote `ProductsApiService` to core → rejected: it serves the products feature exclusively; premature promotion

---

### 16. CategoryContent Promotion to Core Before Second Usage

**Decision**: `CategoryLocaleContent` and `CategoryContent` are promoted from `lib/features/store/data/models/brand_category_model.dart` to `lib/core/network/models/category_content_model.dart` in T101, before the categories feature uses them.

**Rationale**: Constitution Principle X ("Promote to core: Any feature widget/type needed by 2+ screens → move to core before second usage"). The categories feature is the second consumer. Promotion must happen in T101 before any categories models are created.

---

### 17. Category CRUD Stubbing Strategy

**Decision**: All CRUD Cubit methods are fully declared with correct signatures but their bodies are stubbed with `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints`. The stub returns `Left(ApiErrorHandler.handle(UnimplementedError()))` so error states are emitted (no silent no-ops). The UI shows all add/edit/delete buttons (linked to these stubbed methods) so the screen is fully reviewable without broken navigation.

**Rationale**: FR-044 and spec edge case: "When category CRUD endpoints are not yet available in the backend, the Categories screen shows the list (read-only via GET) and the add/edit/delete buttons are present but stubbed." The exact TODO comment text `// TODO(#categories-crud)` is a greppable marker the backend team will search for when endpoints are confirmed.

---

## Technology Best Practices Applied

| Technology | Applicable Pattern |
|---|---|
| `infinite_scroll_pagination` | All unbounded lists (orders, products, reviews, issues) use `PagingController<int, T>` owned by the Cubit, disposed in `close()` |
| `dartz Either` | Every repo method returns `Either<ApiErrorHandler, T>`; Cubit uses `result.fold(...)` |
| `freezed` | All Cubit states are `@freezed` sealed unions with loading/success/error triads per concern group |
| `retrofit` | All Retrofit services annotated `@RestApi(baseUrl: ApiConstants.baseUrl)`; no `baseUrl:` in GetIt registrations |
| `get_it` | `BrandService` and `UploadApiService` registered as `@lazySingleton`; Cubits as `registerFactory` (or `registerLazySingleton` when owning `PagingController`) |
| `cached_network_image` | All product images, brand logos, avatar images — never `Image.network` |
