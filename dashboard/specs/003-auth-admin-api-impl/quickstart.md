# Quickstart: Auth and Admin API Integration

**Branch**: `003-auth-admin-api-impl` | **Updated**: 2026-06-13

---

## Prerequisites

- Dart 3.8+ / Flutter 3.x installed
- Backend API reachable at its deployment URL
- `flutter pub get` completed

---

## Phase 0 — Gate Actions (Do These First)

All five gate actions are blocking. Do them in order before writing any feature code.

### Step 1 — Fix Enums in `constants.dart`

In `lib/core/helpers/constants.dart`:

1. Add `superAdmin` to `UserRole` (`@JsonValue('super_admin')`)
2. Rename `member` → `customer` (`@JsonValue('customer')`)
3. Fix `OrderStatus.outForDelivery` `@JsonValue` from `'out for delivery'` → `'out_for_delivery'`
4. Add `OrderStatus.cancellationRequested` with `@JsonValue('cancellation_requested')` and `percentage: 30`
5. Add `DashboardPeriod` enum: `daily`, `weekly`, `monthly`
6. Add `IssueType` enum: `missingItem`, `wrongItem`, `damagedItem`, `lateOrder`
7. Add `IssueStatus` enum: `submitted`, `underReview`, `resolved`, `rejected`

### Step 2 — Fix `ApiErrorModel` Dual-Key `fromJson`

In `lib/core/network/api_error_model.dart`:

Change `@JsonSerializable()` to `@JsonSerializable(createFactory: false)` and replace the `fromJson` factory:

```dart
factory ApiErrorModel.fromJson(Map<String, dynamic> json) => ApiErrorModel(
  success: json['success'] as bool?,
  errorMessage: json['error'] as String? ?? json['message'] as String?,
);
```

### Step 3 — Set Base URL

In `lib/core/network/api_constants.dart`:

```dart
class ApiConstants {
  static const String baseUrl = 'https://<your-backend-host>/api/v1';
}
```

### Step 4 — Update `DioClient`

In `lib/core/network/dio_client.dart`:

1. Reduce timeout: `connectTimeout: Duration(seconds: 10)`, `receiveTimeout: Duration(seconds: 15)`
2. Accept `GoRouter` in constructor
3. Add `InterceptorsWrapper` for:
   - **Request**: read `SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)` and set `Authorization: Bearer <token>`
   - **Error**: on 401 → `SharedPrefHelper.clearAllSecuredData()` then `router.go('/login')`

### Step 5 — Wire DI

In `lib/core/di/dependency_injection.dart`:

```dart
sl.registerLazySingleton<GoRouter>(() => AppRouter.router);
sl.registerLazySingleton<DioClient>(() => DioClient(sl<GoRouter>()));
```

### Step 6 — Update Auth Router Redirect

In `lib/core/routing/app_router.dart`, change `_authRedirect` to async:

```dart
redirect: (context, state) async {
  final token = await SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken);
  // ... existing logic using token ...
}
```

### Step 7 — Run Code Generation

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Verify zero errors before proceeding.

### Step 8 — Run Analysis

```bash
flutter analyze
```

Fix all warnings (especially broken references to `UserRole.member` — update to `UserRole.customer`).

---

## Phase 1 — Auth Feature (User Story 1)

1. Create `lib/features/auth/data/apis/auth_api.dart` — endpoint path constants
2. Create `lib/features/auth/data/apis/auth_api_service.dart` — Retrofit `@RestApi` service
3. Create `lib/features/auth/data/models/login_request_model.dart`
4. Create `lib/features/auth/data/models/login_response_model.dart` (`LoginUserModel` + `LoginResponseModel`)
5. Create `lib/features/auth/data/repos/auth_repo_impl.dart` — calls service, handles `Either`
6. Register `AuthRepoImpl` and inject `DioClient.getDio()` in `dependency_injection.dart`
7. Update `AuthCubit`:
   - Inject `AuthRepoImpl` via constructor
   - Uncomment the real `login()` method
   - Remove stub constants and fake credentials
   - Add `customer` role check → emit `loginError` with generic message
8. Run `build_runner` and `flutter analyze`
9. Test login screen manually on Chrome

---

## Phase 2 — Admin Dashboard (User Story 2)

1. Create `lib/features/admin/data/apis/admin_dashboard_api_service.dart`
2. Create models: `AdminDashboardStatsModel`, `SalesChartResponseModel`, `SalesChartPoint`
3. Create `lib/features/admin/data/repos/admin_dashboard_repo_impl.dart`
4. Update `AdminDashboardCubit`:
   - Remove any hardcoded stats
   - Add `fetchStats(DashboardPeriod period)` and `fetchSalesChart(DashboardPeriod period)` methods
   - Wire `@freezed` states: `dashboardStatsLoading/Success/Error`, `salesChartLoading/Success/Error`
5. Update `AdminDashboardScreen` to consume live states

---

## Phase 3 — Users Management (User Story 3)

**Note**: `GET /admin/users` and `GET /admin/users/stats` are MISSING — the UI will show `ErrorRetryWidget` until the backend ships.

1. Create models: `AdminUserModel`, `UsersListResponseModel`, `UserStatsModel`
2. Create `UsersApiService` with methods for `getUsers(...)`, `getUserStats(...)`, `createBrandOwner(...)`
3. Create `UsersRepoImpl`
4. Update `UsersCubit` — wire paginated users table, stats cards, create-vendor flow
5. Wire `PagingController` in `UsersCubit` for the users table; dispose in `close()`
6. Comment out "Suspended Users" card with `// TODO: No API equivalent — deferred.`

---

## Phase 4 — Vendor Details (User Story 4)

**Note**: `GET /admin/brand-owners/:id/stats` and `revenue` are MISSING.

1. Create models: `BrandOwnerDetailModel`, `BrandOwnerStatsModel`, `VendorRevenueChartModel`
2. Create `VendorDetailApiService` and `VendorDetailRepoImpl`
3. Update `VendorDetailCubit`:
   - `fetchVendorProfile(brandOwnerId)` → extract `brandId` from response
   - `fetchVendorStats(brandOwnerId)` — will error until backend ships
   - `fetchVendorRevenue(brandOwnerId)` — will error until backend ships
   - `fetchVendorProducts(brandId)` — uses `GET /brands/:brandId/products` (AVAILABLE)

---

## Phase 5 — Customer Details (User Story 5)

**Note**: All customer endpoints are MISSING.

1. Create models: `CustomerDetailModel`, `CustomerStatsModel`, `CustomerOrderSummaryModel`, `CustomerActivityModel`
2. Create `CustomerDetailApiService` and `CustomerDetailRepoImpl`
3. Update `CustomerDetailCubit` — all methods will surface `ErrorRetryWidget` until backend ships

---

## Phase 6 — Orders Management (User Story 6)

1. Create models: `OrderListItemModel`, `OrderDetailModel`, `OrderItemModel`, `OrderTimelineModel`
2. Create `OrdersApiService` and `OrdersRepoImpl`
3. Update `OrdersCubit`:
   - `fetchOrders(page, status, search, sort)` — AVAILABLE
   - `fetchOrderDetail(orderId)` — AVAILABLE
   - `updateOrderStatus(orderId, status)` — AVAILABLE
   - `fetchOrderStats()` — MISSING, will error
4. Wire `PagingController` for orders table

---

## Phase 7 — Returns Management (User Story 7)

1. Create models: `IssueListItemModel`, `IssueDetailModel`, `UpdateIssueStatusRequestModel`
2. Create `ReturnsApiService` and `ReturnsRepoImpl`
3. Update `ReturnsCubit`:
   - `fetchIssues(page, status, type)` — `GET /admin/orders/issues` MISSING, will error
   - `fetchIssueDetail(orderId, issueId)` — AVAILABLE
   - `updateIssueStatus(orderId, issueId, status, adminNote)` — MISSING, will error

---

## Phase 8 — Settings (User Story 8)

1. Create models: `AdminSettingsModel`, `UpdateSettingsRequestModel`
2. Create `SettingsApiService` and `SettingsRepoImpl`
3. Update `SettingsCubit`:
   - `fetchSettings()` — AVAILABLE
   - `updateSettings(request)` — AVAILABLE (403 on non-super_admin surfaced as dialog error)
   - `updatePaymentMethods(...)` — MISSING, will error
   - `updateNotifications(...)` — MISSING, will error

---

## Phase 9 — Profile (User Story 9)

1. Create models: `ProfileUserModel`, `UpdateProfileRequestModel`, `ChangePasswordRequestModel`, `UploadResponseModel`
2. Create `ProfileApiService` and `ProfileRepoImpl`
3. Update `ProfileCubit`:
   - `fetchProfile()` — AVAILABLE
   - `updateProfile(request)` — AVAILABLE
   - `uploadAvatar(file)` — AVAILABLE
   - `changePassword(request)` — AVAILABLE

---

## After Each Phase

```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze           # zero warnings required
flutter test              # all tests pass
flutter run -d chrome     # verify on target device
```

---

## Quick Reference — Code Conventions

```dart
// Repo method pattern:
Future<Either<ApiErrorHandler, T>> fetchSomething() async {
  try {
    final response = await _service.getSomething();
    return Right(response.data!);
  } catch (e) {
    return Left(ApiErrorHandler.handle(e));
  }
}

// Cubit method pattern:
Future<void> loadSomething() async {
  emit(const FeatureState.loadLoading());
  final result = await _repo.fetchSomething();
  result.fold(
    (error) => emit(FeatureState.loadError(
      message: error.apiErrorModel.errorMessage ?? 'An error occurred.',
    )),
    (data) => emit(FeatureState.loadSuccess(data)),
  );
}

// BlocBuilder pattern:
BlocBuilder<FeatureCubit, FeatureState>(
  buildWhen: (prev, curr) =>
    curr is FeatureLoadLoading || curr is FeatureLoadSuccess || curr is FeatureLoadError,
  builder: (context, state) => state.maybeWhen(
    loadLoading: () => Center(child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor)),
    loadSuccess: (data) => /* render data */,
    loadError: (msg) => ErrorRetryWidget(message: msg, onRetry: () => context.read<FeatureCubit>().loadSomething()),
    orElse: () => const SizedBox.shrink(),
  ),
)
```

---

## Localization Keys to Add (per feature)

Add to both `assets/langs/en.json` and `assets/langs/ar.json`:

```
users_noUsersFound
users_tableEmpty
orders_noOrdersFound
returns_noIssuesFound
settings_updatedSuccessfully
profile_updatedSuccessfully
profile_passwordChangedSuccessfully
profile_avatarUploadFailed
common_apiUnavailable
```

After adding keys, run:

```bash
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization
```
