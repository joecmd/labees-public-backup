# Implementation Plan: Auth (Login) and Admin API Integration

**Branch**: `003-auth-admin-api-impl` | **Date**: 2026-06-13 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/003-auth-admin-api-impl/spec.md`

## Summary

Replace the stub login with a real `POST /api/v1/auth/login` call, then wire every admin screen to its live backend endpoint. Each feature gets a Retrofit service, `@JsonSerializable` response models, and a concrete repository returning `Either<ApiErrorHandler, T>`. The domain layer is omitted across all nine features (pure pass-through). Two cross-cutting infrastructure changes are required before any feature work begins: the `DioClient` needs a bearer-token injector and a 401 auto-redirect interceptor, and `ApiErrorModel.fromJson` must be updated to handle both `"error"` and `"message"` response keys. Four enum changes in `constants.dart` are also required upfront to correctly decode the API's role and status strings.

---

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x (sdk: ^3.8.1)  
**Primary Dependencies**: flutter_bloc (Cubits only), get_it, go_router v17, retrofit + dio + pretty_dio_logger, freezed + json_serializable, dartz, easy_localization, flutter_screenutil, flutter_secure_storage, infinite_scroll_pagination  
**Storage**: `FlutterSecureStorage` (JWT token via `SharedPrefHelper.setSecuredString`); `SharedPreferences` (non-sensitive keys)  
**Testing**: flutter_test, bloc_test, mockito  
**Target Platform**: Flutter Web (primary admin UI) + Mobile  
**Project Type**: Flutter multi-screen dashboard / admin panel  
**Performance Goals**: Login < 3 s end-to-end; status updates reflected < 2 s; 60 fps throughout  
**Constraints**: ≤10 s connect timeout; ≤15 s receive timeout; zero hardcoded stub values in shipped code; zero crashes on 4xx/5xx responses  
**Scale/Scope**: 9 feature areas (auth + 8 admin screens), ~30 API endpoints consumed, one Cubit per feature

---

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Clean Architecture | ✅ PASS | Domain layer omitted throughout (pure pass-through); Cubit injects concrete repo directly with `// Domain layer omitted:` comment |
| II. SOLID | ✅ PASS | All DI via `get_it`; each repo owns one feature; no god classes |
| III. UX Consistency | ✅ PASS | All data screens: loading indicator + `ErrorRetryWidget`; `CustomScrollView` + `LabeesAppBar` inside `SliverToBoxAdapter` for scrollable screens |
| IV. Testing | ✅ PASS | Unit tests for every repo method; `bloc_test` assertions for loading/success/error state transitions |
| V. Code Quality | ⚠️ ACTION REQUIRED | `UserRole` enum: add `superAdmin`, rename `member` → `customer`; `OrderStatus.outForDelivery` `@JsonValue` is wrong (`'out for delivery'` → `'out_for_delivery'`); add `OrderStatus.cancellationRequested`; add new enums: `IssueType`, `IssueStatus`, `DashboardPeriod` |
| VI. Performance | ⚠️ ACTION REQUIRED | `DioClient` timeout is 30 s — reduce to 10 s connect / 15 s receive; all list screens use `infinite_scroll_pagination` |
| VIII. Loading/Error/Success | ✅ PASS | `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` + Pattern 1 `ErrorRetryWidget` for all screen-level data loads; Pattern 2 dialog for item-level mutations |
| IX. Cubit Conventions | ✅ PASS | One Cubit per feature; `@freezed` sealed state unions; `result.fold()` pattern from dartz; no bare try/catch |
| X. Core Infrastructure | ✅ PASS | Consume `DioClient`, `SharedPrefHelper`, `ApiErrorHandler`, `AppTextFormField`, `AppTextButton`, `AppColors`, `AppImages` from core |

### Pre-Implementation Gate Actions (mandatory before any feature code)

These changes are blocking because they affect shared infrastructure and generated code:

1. **`constants.dart`** — Enum fixes (run `build_runner` after):
   - Rename `UserRole.member` → `UserRole.customer` with `@JsonValue('customer')`
   - Add `UserRole.superAdmin` with `@JsonValue('super_admin')`
   - Fix `OrderStatus.outForDelivery` `@JsonValue` from `'out for delivery'` → `'out_for_delivery'`
   - Add `OrderStatus.cancellationRequested` with `@JsonValue('cancellation_requested')` and `percentage: 10`
   - Add `IssueType` enum: `missingItem`, `wrongItem`, `damagedItem`, `lateOrder`
   - Add `IssueStatus` enum: `submitted`, `underReview`, `resolved`, `rejected`
   - Add `DashboardPeriod` enum: `daily`, `weekly`, `monthly`

2. **`api_error_model.dart`** — Dual-key `fromJson`:
   - Use `@JsonSerializable(createFactory: false)` and write a custom `fromJson` that reads `json['error'] ?? json['message']` into `errorMessage`
   - Re-run `build_runner` to regenerate `_$ApiErrorModelToJson` only

3. **`dio_client.dart`** — Infrastructure updates:
   - Change timeout to `connectTimeout: Duration(seconds: 10)`, `receiveTimeout: Duration(seconds: 15)`
   - `DioClient` remains a **static singleton** (private constructor, static `getDio()`). Do NOT convert to an instance class.
   - Add separate `addAuthInterceptor()` method using `QueuedInterceptorsWrapper`: request handler reads `SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)` and sets `Authorization: Bearer <token>`; error handler on 401 calls `SharedPrefHelper.clearAllSecuredData()` then `GetIt.instance<GoRouter>().go('/login')` (router resolved lazily from GetIt — no constructor param needed).

4. **`api_constants.dart`** — Set base URL:
   - Add `static const String baseUrl = 'https://<backend-host>/api/v1';`

5. **`dependency_injection.dart`** — Wire DI:
   - Register `GoRouter` as `lazySingleton`: `getIt.registerLazySingleton<GoRouter>(() => appRouter)`
   - Capture Dio once at the top of `setupGetIt()`: `Dio dio = DioClient.getDio();`
   - Register every feature API service as `ServiceClass(dio)` — never pass `baseUrl:` here
   - All Retrofit services use `@RestApi(baseUrl: ApiConstants.baseUrl)` in their annotation

6. **Token storage change** — Switch login to secure storage:
   - Change all `SharedPrefHelper.setData(SharedPrefKeys.userToken, ...)` to `SharedPrefHelper.setSecuredString(SharedPrefKeys.userToken, ...)`
   - Change `DioClient` header reads from `getData` to `getSecuredString`

---

## Project Structure

### Documentation (this feature)

```text
specs/003-auth-admin-api-impl/
├── plan.md              # This file
├── research.md          # Phase 0 — decisions, unknowns resolved
├── data-model.md        # Phase 1 — all model types with field maps
├── contracts/
│   └── endpoint-registry.md   # All endpoints consumed, grouped by feature
├── quickstart.md        # Phase 1 — setup steps for implementors
└── tasks.md             # Phase 2 output (/speckit.tasks — not yet created)
```

### Source Code Impact

```text
lib/
├── core/
│   ├── helpers/
│   │   └── constants.dart              # ← enum additions + fixes (BLOCKING gate #1)
│   ├── network/
│   │   ├── api_constants.dart          # ← set baseUrl (gate #4)
│   │   ├── api_error_model.dart        # ← dual-key fromJson (gate #2)
│   │   └── dio_client.dart             # ← timeout + interceptors (gate #3)
│   └── di/
│       └── dependency_injection.dart   # ← wire DioClient + feature repos (gate #5)
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── apis/                   # NEW: auth_api.dart, auth_api_service.dart
│   │   │   ├── models/                 # NEW: login_response_model.dart
│   │   │   └── repos/                  # NEW: auth_repo_impl.dart
│   │   └── presentation/
│   │       └── cubits/
│   │           └── auth_cubit.dart     # UPDATE: inject AuthRepoImpl, replace stub login()
│   │
│   ├── admin/                          # UPDATE: AdminDashboardCubit data layer
│   │   └── data/apis/models/repos/     # NEW per feature
│   │
│   ├── users/                          # UPDATE: UsersCubit + data layer
│   ├── orders/                         # UPDATE: OrdersCubit + data layer
│   ├── returns/                        # UPDATE: ReturnsCubit + data layer
│   ├── settings/                       # UPDATE: SettingsCubit + data layer
│   └── profile/                        # UPDATE: ProfileCubit + data layer
```

---

## Complexity Tracking

> Violations requiring justification

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|--------------------------------------|
| `ApiErrorModel` uses custom `fromJson` (bypasses generated factory) | API returns errors under both `"error"` and `"message"` keys with no consistency | Dual `@JsonKey` annotation is not supported by `json_serializable`; separate error model types would require type-checking at every call site |
| `DioClient` uses a navigation callback for 401 redirect | Interceptor runs outside the widget tree and has no `BuildContext` | `NavigatorKey` or router instance is the only way to navigate from inside a Dio interceptor; this is the accepted Flutter pattern |
| Login response assumed to include `role` field | FR-002 requires role-based routing at login; no other post-login call is planned | Making a profile call after every login adds a round trip and complicates the success state; see Research §1 for the fallback plan |
