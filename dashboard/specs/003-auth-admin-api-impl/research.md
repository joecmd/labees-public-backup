# Research: Auth (Login) and Admin API Integration

**Branch**: `003-auth-admin-api-impl` | **Date**: 2026-06-13

---

## §1 — Login Response Role Field

**Question**: The `POST /api/v1/auth/login` sample response does not include a `role` field in the user object. FR-002 requires routing based on role immediately after login.

**Decision**: Assume the live API returns `role` in the user object (the sample was abbreviated). Add `role: UserRole?` to `LoginUserModel`; decode with `$enumDecodeNullable`.

**Rationale**: Every other endpoint that returns a user object (brand-owner list, users list) includes `role`. Omitting it from the login sample is consistent with documentation shorthand, not an API design decision.

**Fallback plan**: If the API does not return `role` in the login response, immediately call `GET /api/v1/users/profile` after storing the token, derive role from the profile, then emit `loginSuccess(role)`. This adds one round-trip but avoids a blocking API change. The Cubit's `login()` method should be structured to accommodate this without API changes.

**Alternatives considered**: Store role separately in `SharedPreferences` after a profile call — rejected because it introduces a second source of truth and complicates token-clear on logout.

---

## §2 — `ApiErrorModel` Dual-Key Mismatch

**Question**: The API returns error messages under `"error"` in some endpoints and `"message"` in others. The current `ApiErrorModel` only maps `@JsonKey(name: "error")`.

**Examples**:
- `POST /api/v1/auth/login` error: `{ "success": false, "message": "Invalid email or password" }`
- `GET /api/v1/admin/dashboard/stats` error: `{ "success": false, "error": "Failed to load dashboard stats" }`

**Decision**: Annotate `ApiErrorModel` with `@JsonSerializable(createFactory: false)` and write a custom `fromJson` that reads `json['error'] ?? json['message']` into `errorMessage`. The `toJson` method continues to use the generated `_$ApiErrorModelToJson`.

**Implementation**:
```dart
@JsonSerializable(createFactory: false)
class ApiErrorModel {
  final bool? success;
  @JsonKey(name: 'error')
  final String? errorMessage;

  ApiErrorModel({this.errorMessage, this.success});

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) => ApiErrorModel(
    success: json['success'] as bool?,
    errorMessage: json['error'] as String? ?? json['message'] as String?,
  );

  Map<String, dynamic> toJson() => _$ApiErrorModelToJson(this);
}
```

**Rationale**: The inconsistency originates in the backend; fixing it there would require a breaking change to all API consumers. A single-point override in the Dart model handles both cases transparently.

**Alternatives considered**: Create separate `ApiErrorWithErrorKey` and `ApiErrorWithMessageKey` models — rejected because every caller would need to know which type to use.

---

## §3 — Domain Layer Decision

**Question**: Should any feature in this integration include a domain layer (use cases + repo interfaces)?

**Decision**: Omit the domain layer for all nine features.

**Rationale**: All conditions for omission are met (see Constitution Principle I):
1. No business logic — every operation is a direct pass-through (fetch → return / mutate → return)
2. Single, stable data source (one backend)
3. No repo sharing across multiple Cubits

Each Cubit injects the concrete repo class directly via `get_it` and carries the comment:
```
// Domain layer omitted: pure pass-through — no business logic required.
```

**Alternatives considered**: Include domain layer for `auth` since it has role-based branching logic — rejected because the branching (`customer` role → error) is presentation logic, not domain business logic. It belongs in the Cubit's `login()` method.

---

## §4 — 401 Interceptor Navigation

**Question**: How does a Dio interceptor (which runs outside the widget tree) navigate to `/login` when it receives a 401?

**Decision**: Inject a `GoRouter` instance into `DioClient` as a named dependency via `get_it`. The interceptor calls `router.go('/login')` directly.

**Implementation sketch**:
```dart
// In dependency_injection.dart
sl.registerLazySingleton<GoRouter>(() => AppRouter.router);
sl.registerLazySingleton<DioClient>(() => DioClient(sl<GoRouter>()));
```

**Rationale**: `GoRouter` is a global singleton already declared in `core/routing/app_router.dart`. Passing it to `DioClient` is a one-line DI change and avoids any `GlobalKey<NavigatorState>` or `BuildContext` dependency in the network layer.

**Alternatives considered**:
- `GlobalKey<NavigatorState>` — heavier, less testable
- Stream-based event bus — adds indirection for a simple redirect
- Per-screen 401 handling — forbidden by FR-007; must be global

---

## §5 — Token Storage

**Question**: The current stub `login()` uses `SharedPrefHelper.setData(SharedPrefKeys.userToken, ...)` (plain SharedPreferences, not encrypted). Should the real implementation change this?

**Decision**: Yes. Store the JWT in `FlutterSecureStorage` via `SharedPrefHelper.setSecuredString(SharedPrefKeys.userToken, token)`. Read it with `SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)`.

**Rationale**: The constitution's technology stack lists `flutter_secure_storage` for tokens/credentials. `SharedPrefHelper.setSecuredString` / `getSecuredString` already wraps `FlutterSecureStorage` (confirmed in `shared_pref_helper.dart`). The app router's `_authRedirect` reads the token with `SharedPrefHelper.getData(...)` — this call site must also be updated to `getSecuredString`.

**Note**: The `app_router.dart` `_authRedirect` function currently reads the token synchronously via `SharedPrefHelper.getData()`. Since `getSecuredString` is async, the redirect guard will need to become async-aware. GoRouter v17 supports `redirect` returning a `Future<String?>` — use this.

---

## §6 — Missing API Endpoints (MISSING status in contracts)

**Question**: Several endpoints the UI needs are marked `MISSING` (not yet implemented on the backend). How should we handle them?

**Affected endpoints**:
| Endpoint | Feature | Approach |
|----------|---------|---------|
| `GET /api/v1/admin/users` | Users list | Wire Retrofit service; show `ErrorRetryWidget` until backend ships |
| `GET /api/v1/admin/users/stats` | Users stats | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/customers` | Customer list | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/customers/:id` | Customer detail | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/customers/:id/stats` | Customer stats | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/customers/:id/orders` | Customer orders | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/customers/:id/activity` | Customer activity | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/brand-owners/:id/stats` | Vendor stats | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/brand-owners/:id/revenue` | Vendor revenue chart | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/orders/stats` | Orders stats | Wire; show `ErrorRetryWidget` |
| `GET /api/v1/admin/orders/issues` | Returns list | Wire; show `ErrorRetryWidget` |
| `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | Return status update | Wire; surface API 404 as dialog error |
| `PATCH /api/v1/admin/settings/payment-methods` | Payment toggles | Wire; surface API 404 as dialog error |
| `PATCH /api/v1/admin/settings/notifications` | Notification toggles | Wire; surface API 404 as dialog error |

**Decision**: Create the full Retrofit service stub for every endpoint regardless of backend availability. When the backend returns 404, the repository propagates the error through `Either`; the Cubit emits an error state; the UI shows `ErrorRetryWidget` (Pattern 1) or an error dialog (Pattern 2). This satisfies SC-006 (zero crashes, readable errors) and positions the UI to "just work" the moment the backend ships each endpoint.

**Rationale**: Hardcoding `"API not available yet"` strings would violate SC-002 (zero stub values). Silently skipping the call would violate SC-003 (no silent empty states). Wiring the real endpoint and surfacing the server error cleanly satisfies all success criteria.

---

## §7 — Brand Owner `brandId` for Vendor Detail Screen

**Question**: FR-013 requires extracting `brandId` from the vendor detail response to call the products endpoint. The `GET /api/v1/admin/brand-owners/:id` sample response shows only the user object with no `brand` nested object.

**Decision**: Include a `brand` field (`BrandSummaryModel`) in `BrandOwnerDetailModel` and mark it nullable. If the live API returns `brand: { id, name, ... }` embedded in the brand owner profile, the model will deserialize it correctly. If the API doesn't embed it, the products panel shows an empty/error state (guarded by `if (brand?.id == null)`).

**Assumption**: Based on FR-013 language ("extract `brandId` from the response"), the backend is expected to embed a `brand` object. This should be **verified with the API team before implementation** of FR-013.

**Fallback**: If the API doesn't embed `brand`, add a follow-up call to `GET /api/v1/brands/me` (this only works when authenticated as that brand owner — not applicable for admin). Alternative: implement `GET /api/v1/admin/brand-owners/:id/brand` as a new backend endpoint.

---

## §8 — Admin User Creation Gaps (FR-012)

**Question**: FR-012 requires creating admin and customer accounts from the admin panel, but the API contracts have no `POST /api/v1/admin/users` or `POST /api/v1/admin/customers` endpoint.

**Decision**: For the "Add New User" flow, only brand-owner creation (`POST /api/v1/admin/brand-owners`) is wired to a real endpoint. Admin and customer creation flows are preserved in the UI but marked with `// TODO: Wire to POST /api/v1/admin/users when backend implements the endpoint.` per FR-030.

**Rationale**: Hardcoding fake success or silently swallowing would violate the spec. A visible `// TODO:` keeps the intent clear and does not introduce broken behavior.

---

## §9 — Brand Creation After Brand Owner (FR-012)

**Question**: FR-012 says creating a vendor is a two-step flow: (1) create brand owner account, (2) create brand store. The API contracts have no `POST /api/v1/brands` endpoint.

**Decision**: After a brand owner is created successfully, the brand creation step is commented out with `// TODO: Call POST /api/v1/brands when endpoint is available.` per FR-030.

---

## §10 — Unified Users Table vs. Role-Filtered Endpoints

**Question**: The users management screen shows a unified table of all users with role filtering. The contracts have `GET /api/v1/admin/users` (MISSING) for the unified list and `GET /api/v1/admin/brand-owners` (PARTIAL) for vendor-only.

**Decision**: Use `GET /api/v1/admin/users` as the primary endpoint for the users table (the unified list endpoint supports `role=` filtering). Accept that until the backend implements this endpoint, the users table will show an error state. Do NOT use `GET /api/v1/admin/brand-owners` as a fallback for the unified table — that would require two endpoints and role-merging logic in the Cubit.

---

## §11 — Pagination Strategy

**Decision**: Use `infinite_scroll_pagination` package's `PagingController` for all paginated list screens (users, orders, returns). The `PagingController` is owned by the Cubit and disposed in `close()`.

**Page defaults**: `page: 1`, `limit: 10` — matches backend defaults documented in all list endpoint contracts.

---

## §12 — `app_router.dart` Auth Redirect (Async Token Read)

**Question**: The current `_authRedirect` in `app_router.dart` reads the token synchronously with `SharedPrefHelper.getData(...)`. After switching to secure storage, the read becomes async.

**Decision**: Convert `redirect` in `GoRouter` to an async function:
```dart
redirect: (context, state) async {
  final token = await SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken);
  // ...existing logic...
}
```

GoRouter v17 supports async `redirect` — no workaround needed.
