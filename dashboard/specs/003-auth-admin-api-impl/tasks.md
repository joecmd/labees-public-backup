# Tasks: Auth (Login) and Admin API Integration

**Input**: Design documents from `/specs/003-auth-admin-api-impl/`
**Feature Branch**: `003-auth-admin-api-impl` | **Revised**: 2026-06-13
**Prerequisites**: plan.md ✅ · spec.md ✅ · research.md ✅ · data-model.md ✅ · contracts/endpoint-registry.md ✅ · quickstart.md ✅

**Tests**: Not included (not requested in spec).
**Organization**: Tasks grouped by user story for independent implementation and testing.

## Applied Decisions (from /speckit.analyze remediation)

| ID | Decision |
|----|----------|
| C1 | **Single UsersCubit** — VendorDetailCubit and CustomerDetailCubit consolidated as concern groups inside UsersCubit; no separate Cubit files for those screens |
| C2 | **`OrderBrandModel` → `lib/core/network/models/`** — created in Phase 2 (T006); all features import from `core/` |
| C3 | **`VariantDetailsModel` → `lib/core/network/models/`** — created in Phase 2 (T007); all features import from `core/` |
| C4 | Constitution V amended: `// TODO(#<issue>):` single-line stubs allowed for deferred UI call sites |
| H1 | **`Either<ApiErrorHandler, T>`** — all repo return types; error message accessed via `error.apiErrorModel.errorMessage` |
| H2 | `totalAdmins` absent from API — stat card commented out with TODO stub; not in UserStatsModel |
| H3 | FR-031 label audit added explicitly to each screen-update task |
| M1 | **No user/vendor creation APIs implemented** — Add New User submit is a `// TODO(#<issue>):` stub |
| M2 | `AppNotifications.showSuccess()` used for settings and profile success (toast); `AppDialogs` for blocking confirmations |
| M3 | Empty-state rendering explicitly required in all list screen tasks |
| M4 | **`[feature]_api.dart` endpoint-constants file** added for every feature (8 tasks) |
| M5 | Same as M1 — brand store creation also deferred with TODO stub |
| L1 | Cross-phase dependency T055 → T065 noted explicitly in dependency table |
| L2 | `CachedNetworkImage` explicitly required in all screen tasks that render image fields |
| L3 | `ApiErrorHandler` used throughout (consistent with H1) |
| U1 | **Static-to-dynamic wiring — preserve widget tree** (Constitution VII): when wiring any screen to real data, the existing widget hierarchy, layout, component types, and visual patterns MUST remain intact. Only hardcoded values are replaced. No structural rewrites, layout changes, or component substitutions are permitted during the wiring task. |
| U2 | **Comment out, never delete, unmatched UI** (Constitution VII §4 + Principle V): any static UI component with no corresponding field in any API model MUST be commented out in-place (full code preserved in comments) with a `// TODO(#issue):` line directly above it. Silent deletion of UI components is forbidden. |

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Parallelizable — different files, no intra-phase dependency
- **[Story]**: Maps task to a user story (US1–US9)

---

## Phase 1: Setup (Baseline Verification)

- [x] T001 Run `flutter pub get` and `flutter pub run build_runner build --delete-conflicting-outputs`; confirm zero errors before any gate work begins

---

## Phase 2: Foundational (Blocking Gate Actions)

**⚠️ CRITICAL**: All Phase 2 tasks MUST complete before any user story work begins. They affect shared infrastructure, generated code, and shared models referenced by all features.

- [x] T002 Fix enums in `lib/core/helpers/constants.dart`: rename `UserRole.member` → `UserRole.customer` (`@JsonValue('customer')`); add `UserRole.superAdmin` (`@JsonValue('super_admin')`); fix `OrderStatus.outForDelivery` `@JsonValue` from `'out for delivery'` → `'out_for_delivery'`; add `OrderStatus.cancellationRequested` with `@JsonValue('cancellation_requested')` and `percentage: 30`; add `DashboardPeriod` enum (`daily`, `weekly`, `monthly`); add `IssueType` enum (`missingItem`, `wrongItem`, `damagedItem`, `lateOrder`); add `IssueStatus` enum (`submitted`, `underReview`, `resolved`, `rejected`)
- [x] T003 Fix `ApiErrorModel` dual-key `fromJson` in `lib/core/network/api_error_model.dart`: change to `@JsonSerializable(createFactory: false)`; write custom `fromJson` reading `json['error'] ?? json['message']` into `errorMessage`; keep generated `toJson` via `_$ApiErrorModelToJson`
- [x] T004 Set base URL in `lib/core/network/api_constants.dart`: `static const String baseUrl = 'https://<backend-host>/api/v1';`
- [x] T005 [P] Add shared `PaginationModel` in `lib/core/network/models/pagination_model.dart`: `@JsonSerializable` with `int page`, `int limit`, `int total`, `int totalPages`
- [x] T006 [P] Add shared `OrderBrandModel` in `lib/core/network/models/order_brand_model.dart`: `@JsonSerializable` with `String id`, `String name` — used by orders, users, and returns features (C2)
- [x] T007 [P] Add shared `VariantDetailsModel` in `lib/core/network/models/variant_details_model.dart`: `@JsonSerializable` with `String? size`, `String? color`, `String? colorHex` — used by orders and returns features (C3)
- [x] T008 Update `lib/core/network/dio_client.dart`: reduce timeouts to `connectTimeout: Duration(seconds: 10)` and `receiveTimeout: Duration(seconds: 15)`; keep as **static singleton** (private constructor, no GoRouter param); add separate `addAuthInterceptor()` using `QueuedInterceptorsWrapper` — request handler reads `SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)` and sets `Authorization: Bearer <token>`; error handler on 401 calls `SharedPrefHelper.clearAllSecuredData()` then `GetIt.instance<GoRouter>().go('/login')` (router resolved lazily from GetIt)
- [x] T009 Wire DI in `lib/core/di/dependency_injection.dart`: register `GoRouter` as `lazySingleton` (`() => appRouter`); capture Dio once at top of `setupGetIt()` via `Dio dio = DioClient.getDio();`; **do NOT register DioClient itself** — it is a static singleton
- [x] T010 Update auth redirect in `lib/core/routing/app_router.dart`: convert `_authRedirect` to `async`; replace `SharedPrefHelper.getData(SharedPrefKeys.userToken)` with `await SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)`; GoRouter v17 supports async `redirect` natively — no workaround needed
- [x] T011 Add localization keys to `assets/langs/en.json` and `assets/langs/ar.json`: `users_noUsersFound`, `users_tableEmpty`, `orders_noOrdersFound`, `returns_noIssuesFound`, `settings_updatedSuccessfully`, `profile_updatedSuccessfully`, `profile_passwordChangedSuccessfully`, `profile_avatarUploadFailed`, `common_apiUnavailable`; run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization` and `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`
- [x] T012 Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings (especially broken `UserRole.member` references → `UserRole.customer`)

**Checkpoint**: Gate actions complete — user story work can now begin.

---

## Phase 3: User Story 1 — Admin Login with Real Backend (Priority: P1) 🎯 MVP

**Goal**: Replace stub login with a real `POST /api/v1/auth/login` call; store JWT in secure storage; route based on returned role.

**Independent Test**: Submit valid admin credentials → routed to Admin Dashboard; invalid credentials → inline error banner; `customer` role → same generic error, no navigation.

- [x] T013 [P] [US1] Create `LoginRequestModel` in `lib/features/auth/data/models/login_request_model.dart`: `@JsonSerializable` with `String email`, `String password`
- [x] T014 [P] [US1] Create `LoginUserModel` and `LoginResponseModel` in `lib/features/auth/data/models/login_response_model.dart`: `LoginUserModel` with `String id`, `String fullName`, `String email`, `Gender? gender`, `String? phoneNumber`, `DateTime? dob`, `UserRole? role` (nullable fallback — see Research §1), `DateTime? createdAt`; `LoginResponseModel` with `LoginUserModel user`, `String token`
- [x] T015 [US1] Create auth endpoint constants in `lib/features/auth/data/apis/auth_api.dart`: `static const String login = '/auth/login';` and any other auth-scoped path constants
- [x] T016 [US1] Create Retrofit `AuthApiService` in `lib/features/auth/data/apis/auth_api_service.dart`: `@POST(AuthApi.login)` method accepting `@Body LoginRequestModel` returning the login response wrapper
- [x] T017 [US1] Implement `AuthRepoImpl` in `lib/features/auth/data/repos/auth_repo_impl.dart`: inject `AuthApiService`; `login(email, password)` returns `Either<ApiErrorHandler, LoginResponseModel>`; catch block calls `ApiErrorHandler.handle(e)` and returns `Left(result)`; add comment `// Domain layer omitted: pure pass-through — no business logic required.`
- [x] T018 [US1] Register `AuthApiService` and `AuthRepoImpl` in `lib/core/di/dependency_injection.dart`: `getIt.registerLazySingleton<AuthApiService>(() => AuthApiService(dio))`; register `AuthRepoImpl` as `lazySingleton`; **no `baseUrl:` in registration** — it is set via `@RestApi(baseUrl: ApiConstants.baseUrl)` on the service class
- [x] T019 [US1] Update `AuthCubit` in `lib/features/auth/presentation/cubits/auth_cubit.dart`: inject `AuthRepoImpl` via constructor; implement real `login(email, password)` — emit `loginLoading`, call repo, fold result: on error emit `loginError(message: error.apiErrorModel.errorMessage ?? 'Invalid email or password')`, on success store token via `SharedPrefHelper.setSecuredString(SharedPrefKeys.userToken, data.token)`, check `data.user.role`: `admin`/`superAdmin` → emit `loginSuccess(role: UserRole.admin)`, `brandOwner` → emit `loginSuccess(role: UserRole.brandOwner)`, `customer`/null/other → emit `loginError(message: 'Invalid email or password')`; mark `createAccount`, `forgotPassword`, `verifyOtp`, `newPassword` Cubit call sites with `// TODO(#<issue>): Stub — awaits real API integration.`; add comment `// Domain layer omitted: pure pass-through — no business logic required.`
- [x] T020 [US1] Run `flutter pub run build_runner build --delete-conflicting-outputs`; verify `AuthState` has `loginLoading`, `loginSuccess`, `loginError` variants; run `flutter analyze`

**Checkpoint**: Login works end-to-end. US1 is independently shippable.

---

## Phase 4: User Story 2 — Admin Dashboard Statistics (Priority: P2)

**Goal**: Replace stub stats and chart with live data from the dashboard endpoints.

**Independent Test**: Log in as admin; dashboard shows live stat cards and sales chart; loading indicator on fetch; `ErrorRetryWidget` on failure; period defaults to `monthly`.

- [x] T021 [P] [US2] Create `AdminDashboardStatsModel` and `OrderStatusCountModel` in `lib/features/admin/data/models/admin_dashboard_stats_model.dart`: `@JsonSerializable`; `AdminDashboardStatsModel` with `DashboardPeriod period`, `int totalUsers`, `int totalOrders`, `double totalRevenue`, `int activeVendors`, `List<OrderStatusCountModel> statusBreakdown`; `OrderStatusCountModel` with `OrderStatus status`, `int count`
- [x] T022 [P] [US2] Create `SalesChartResponseModel` and `SalesChartPoint` in `lib/features/admin/data/models/sales_chart_model.dart`: `@JsonSerializable`; `SalesChartPoint` with `String date`, `double sales`, `int orderCount`; `SalesChartResponseModel` with `DashboardPeriod period`, `List<SalesChartPoint> data`
- [x] T023 [P] [US2] Create admin endpoint constants in `lib/features/admin/data/apis/admin_api.dart`: path constants for `/admin/dashboard/stats` and `/admin/dashboard/sales-chart` (M4)
- [x] T024 [US2] Create Retrofit `AdminApiService` in `lib/features/admin/data/apis/admin_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET` for stats with `@Query('period')`; `@GET` for sales-chart with `@Query('period')`; both referencing `AdminApi` path constants
- [x] T025 [US2] Implement `AdminDashboardRepoImpl` in `lib/features/admin/data/repos/admin_dashboard_repo_impl.dart`: `fetchStats(DashboardPeriod)` and `fetchSalesChart(DashboardPeriod)` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T026 [US2] Register `AdminApiService` and `AdminDashboardRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T027 [US2] Update `AdminDashboardCubit` in `lib/features/admin/presentation/cubits/admin_dashboard_cubit.dart`: inject `AdminDashboardRepoImpl`; add `fetchStats(DashboardPeriod period)` emitting `dashboardStatsLoading/Success/Error` and `fetchSalesChart(DashboardPeriod period)` emitting `salesChartLoading/Success/Error`; fold errors via `error.apiErrorModel.errorMessage`; remove all hardcoded stats
- [x] T028 [US2] Update `AdminDashboardScreen` in `lib/features/admin/presentation/screens/admin_dashboard_screen.dart`: replace stub data with `BlocBuilder` scoped to stats states (use `buildWhen`); loading → `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`; success → stat cards; error → `ErrorRetryWidget(onRetry: () => context.read<AdminDashboardCubit>().fetchStats(DashboardPeriod.monthly))`; same pattern for chart; period defaults to `DashboardPeriod.monthly` on init; audit UI labels against API field names and rename any that don't match (`totalUsers`, `totalOrders`, `totalRevenue`, `activeVendors`) per FR-031 (H3)
- [x] T029 [US2] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Admin Dashboard shows live data. US2 independently testable after login.

---

## Phase 5: User Story 3 — Admin Users Management (Priority: P3)

**Goal**: Wire users table (paginated, searchable, role-filterable) and user stats cards. User/vendor creation is deferred (M1). `GET /admin/users` and `GET /admin/users/stats` are MISSING — UI shows `ErrorRetryWidget`.

**Independent Test**: Navigate to Users Management; stat cards load (or show retry); users table paginates; search and role filter wire through to API; tapping a row navigates to Vendor or Customer detail.

- [x] T030 [P] [US3] Create `AdminUserModel` in `lib/features/users/data/models/admin_user_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `Gender? gender`, `String? phoneNumber`, `UserRole role`, `DateTime createdAt`, `DateTime? updatedAt`
- [x] T031 [P] [US3] Create `UsersListResponseModel` in `lib/features/users/data/models/users_list_response_model.dart`: `@JsonSerializable` with `List<AdminUserModel> users`, `PaginationModel pagination`
- [x] T032 [P] [US3] Create `UserStatsModel` in `lib/features/users/data/models/user_stats_model.dart`: `@JsonSerializable` with `DashboardPeriod period`, `int totalCustomers`, `int totalBrandOwners`, `int newRegistrations` — **no `totalAdmins` field** (absent from API response; H2)
- [x] T033 [P] [US3] Create `BrandOwnerListItemModel` in `lib/features/users/data/models/brand_owner_list_item_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `String? phoneNumber`, `UserRole role`, `DateTime createdAt`
- [x] T034 [P] [US3] Create users endpoint constants in `lib/features/users/data/apis/users_api.dart`: path constants for `/admin/users`, `/admin/users/stats`, `/admin/brand-owners` (M4)
- [x] T035 [US3] Create Retrofit `UsersApiService` in `lib/features/users/data/apis/users_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/admin/users')` with query params `page`, `limit`, `search`, `role`, `sort`, `order`; `@GET('/admin/users/stats')`; `@GET('/admin/brand-owners')` with `page`, `limit`, `search`, `sort`, `order`; **NO createBrandOwner method** — user/vendor creation deferred to future feature (M1)
- [x] T036 [US3] Implement `UsersRepoImpl` in `lib/features/users/data/repos/users_repo_impl.dart`: `getUsers(...)`, `getUserStats()`, `getBrandOwners(...)` each returning `Either<ApiErrorHandler, T>`; catch block uses `ApiErrorHandler.handle(e)`; add `// TODO(#<issue>): wire createBrandOwner when POST /admin/brand-owners is in scope`; add domain-omitted comment
- [x] T037 [US3] Register `UsersApiService` and `UsersRepoImpl` in `lib/core/di/dependency_injection.dart`; register `UsersCubit` as `@lazySingleton` (shared across Users, Vendor Detail, and Customer Detail screens per C1)
- [x] T038 [US3] Update `UsersCubit` in `lib/features/users/presentation/cubits/users_cubit.dart`: inject `UsersRepoImpl`; own and dispose `PagingController<int, AdminUserModel>` in `close()`; add concern group **— Users List —**: `fetchUserStats()` emitting `userStatsLoading/Success/Error`; `fetchUsers({String? search, UserRole? role, String? sort})` appending pages to `PagingController`; add `// TODO(#<issue>): createBrandOwner stub — defer to future feature` comment where creation was previously wired
- [x] T039 [US3] Update `UsersManagementScreen` in `lib/features/users/presentation/screens/users_management_screen.dart`: `BlocBuilder<UsersCubit, UsersState>` scoped to `userStats` states with `buildWhen`; `ErrorRetryWidget` for stat cards (MISSING endpoint); comment out `totalAdmins` stat card with `// TODO(#<issue>): populate when totalAdmins added to API` (H2); comment out "Suspended Users" card with `// TODO(#<issue>): No API equivalent`; wire search/filter/sort controls to `context.read<UsersCubit>().fetchUsers(...)`; `ListenableBuilder` on Cubit's `PagingController` driving `AppTable<AdminUserModel>`; empty state on empty page (M3); `ErrorRetryWidget` on first-page error; on row tap navigate to Vendor or Customer detail based on `role`; **FR-031 label audit**: "Total Vendors" → "Total Brand Owners" (H3)
- [x] T040 [US3] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Users Management is wired; MISSING endpoints surface `ErrorRetryWidget`; user creation is a visible TODO stub.

---

## Phase 6: User Story 4 — Admin Vendor Details (Priority: P4)

**Goal**: Vendor detail screen fetches real profile (extracting `brandId`), stats, revenue chart, and products. Stats and revenue endpoints are MISSING. **Implemented as a concern group inside `UsersCubit`** (C1 — no separate VendorDetailCubit).

**Independent Test**: Tap a vendor row; Vendor Details screen shows live profile info and brand name; products panel populates from `brandId`; stats and chart panels show `ErrorRetryWidget`.

- [x] T041 [P] [US4] Create `BrandOwnerDetailModel` and `BrandSummaryModel` in `lib/features/users/data/models/brand_owner_detail_model.dart`: `@JsonSerializable`; `BrandSummaryModel` with `String id`, `String name`; `BrandOwnerDetailModel` with `String id`, `String fullName`, `String email`, `Gender? gender`, `String? phoneNumber`, `DateTime? dob`, `UserRole role`, `BrandSummaryModel? brand`, `DateTime createdAt`, `DateTime? updatedAt`
- [x] T042 [P] [US4] Create `BrandOwnerStatsModel` in `lib/features/users/data/models/brand_owner_stats_model.dart`: `@JsonSerializable` with `String brandOwnerId`, `DashboardPeriod period`, `int totalOrders`, `double totalRevenue`, `int totalProducts`, `double avgRating`, `int returnCount`
- [x] T043 [P] [US4] Create `VendorRevenueChartModel` and `RevenueChartPoint` in `lib/features/users/data/models/vendor_revenue_chart_model.dart`: `@JsonSerializable`; `RevenueChartPoint` with `String date`, `double revenue`, `int orderCount`; `VendorRevenueChartModel` with `DashboardPeriod period`, `List<RevenueChartPoint> data`
- [x] T044 [P] [US4] Create vendor-detail endpoint constants in `lib/features/users/data/apis/vendor_detail_api.dart`: path constants for `/admin/brand-owners/{id}`, `/admin/brand-owners/{id}/stats`, `/admin/brand-owners/{id}/revenue`, `/brands/{brandId}/products` (M4)
- [x] T045 [US4] Create Retrofit `VendorDetailApiService` in `lib/features/users/data/apis/vendor_detail_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET` for brand-owner profile, stats, revenue (with `@Query('period')`), and products (with `page`, `limit`); all paths from `VendorDetailApi` constants
- [x] T046 [US4] Implement `VendorDetailRepoImpl` in `lib/features/users/data/repos/vendor_detail_repo_impl.dart`: `fetchVendorProfile`, `fetchVendorStats`, `fetchVendorRevenue`, `fetchVendorProducts` each returning `Either<ApiErrorHandler, T>`; catch uses `ApiErrorHandler.handle(e)`; add domain-omitted comment
- [x] T047 [US4] Register `VendorDetailApiService` and `VendorDetailRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T048 [US4] Add **vendor-detail concern group** to `UsersCubit` in `lib/features/users/presentation/cubits/users_cubit.dart` and `UsersState` in `lib/features/users/presentation/cubits/users_state.dart`: inject `VendorDetailRepoImpl`; add `@freezed` state variants `// — Vendor Detail —` with `vendorProfileLoading/Success/Error`, `vendorStatsLoading/Success/Error`, `vendorRevenueLoading/Success/Error`, `vendorProductsLoading/Success/Error`; add methods `fetchVendorProfile(brandOwnerId)` — on success extracts `brand?.id` as `brandId` stored in cubit field; `fetchVendorStats(brandOwnerId)`; `fetchVendorRevenue(brandOwnerId)`; `fetchVendorProducts(brandId)` guarded by `if (brandId == null)` emitting `vendorProductsError`; fold errors via `error.apiErrorModel.errorMessage`; **delete `vendor_detail_cubit.dart` if it exists** from the temporary UI (C1)
- [x] T049 [US4] Update `VendorDetailScreen` in `lib/features/users/presentation/screens/vendor_detail_screen.dart`: replace any `VendorDetailCubit` / `BlocProvider<VendorDetailCubit>` references with `UsersCubit`; `BlocBuilder<UsersCubit, UsersState>` per panel each with concern-specific `buildWhen` (e.g., `buildWhen: (p, c) => c is UsersVendorProfileLoading || c is UsersVendorProfileSuccess || c is UsersVendorProfileError`); `ErrorRetryWidget` for stats and revenue panels (MISSING endpoints); products panel gated on `brandId != null`; all image fields (`avatarUrl`, `logoUrl`) rendered via `CachedNetworkImage` with placeholder and error fallback (L2); **FR-031 label audit**: compare all visible labels against brand-owner API response fields and rename non-matching ones (H3)
- [x] T050 [US4] Update `app_router.dart` to ensure `VendorDetailScreen`'s route accesses the same `UsersCubit` singleton: since `UsersCubit` is registered as `@lazySingleton` in get_it (T037), provide it via `BlocProvider(create: (_) => getIt<UsersCubit>(), child: VendorDetailScreen(...))` in the route's `pageBuilder`; the same instance is already active for UsersScreen
- [x] T051 [US4] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Vendor Details shows live profile and products; MISSING stats/chart surface `ErrorRetryWidget`; single UsersCubit confirmed.

---

## Phase 7: User Story 5 — Admin Customer Details (Priority: P5)

**Goal**: Customer detail screen fetches real profile, stats, paginated orders, and activity feed. All customer endpoints are MISSING. **Implemented as a concern group inside `UsersCubit`** (C1).

**Independent Test**: Tap a customer row; all panels show `ErrorRetryWidget` (all MISSING); no crashes on 404 responses.

- [x] T052 [P] [US5] Create `CustomerListItemModel` in `lib/features/users/data/models/customer_list_item_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `String? phoneNumber`, `int? totalOrders`, `double? totalSpent`, `DateTime createdAt`
- [x] T053 [P] [US5] Create `CustomerDetailModel` in `lib/features/users/data/models/customer_detail_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `String? phoneNumber`, `Gender? gender`, `DateTime? dob`, `String? avatarUrl`, `int? totalOrders`, `double? totalSpent`, `DateTime createdAt`
- [x] T054 [P] [US5] Create `CustomerStatsModel` in `lib/features/users/data/models/customer_stats_model.dart`: aligned with API — `Map<String, int>? ordersByStatus`, `double avgOrderValue`, `int totalReturns`
- [x] T055 [P] [US5] Create `CustomerOrderSummaryModel` in `lib/features/users/data/models/customer_order_summary_model.dart`: `@JsonSerializable` with `String id`, `String trackingId`, `OrderStatus status`, `double total`, `OrderBrandModel brand` (imported from `lib/core/network/models/order_brand_model.dart` — C2), `int itemCount`, `DateTime createdAt`
- [x] T056 [P] [US5] Create `CustomerActivityModel` in `lib/features/users/data/models/customer_activity_model.dart`: `@JsonSerializable` with `String type`, `String description`, `DateTime timestamp` (API shape — no id, uses timestamp)
- [x] T057 [P] [US5] Create customer-detail endpoint constants in `lib/features/users/data/apis/customer_detail_api.dart`: path constants for all five customer endpoints (M4)
- [x] T058 [US5] Create Retrofit `CustomerDetailApiService` in `lib/features/users/data/apis/customer_detail_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/admin/customers')` with `page`, `limit`, `search`, `sort`, `order`; `@GET('/admin/customers/{customerId}')`; `@GET('/admin/customers/{customerId}/stats')`; `@GET('/admin/customers/{customerId}/orders')` with `page`, `limit`, `status`; `@GET('/admin/customers/{customerId}/activity')` with `page`, `limit`
- [x] T059 [US5] Implement `CustomerDetailRepoImpl` in `lib/features/users/data/repos/customer_detail_repo_impl.dart`: `getCustomers(...)`, `getCustomerDetail`, `getCustomerStats`, `getCustomerOrders`, `getCustomerActivity` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T060 [US5] Register `CustomerDetailApiService` and `CustomerDetailRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T061 [US5] Add **customer-detail concern group** to `UsersCubit` and `UsersState`: inject `CustomerDetailRepoImpl`; add `@freezed` state variants `// — Customer Detail —` with `customerProfileLoading/Success/Error`, `customerStatsLoading/Success/Error`, `customerActivityLoading/Success/Error`, `customerOrdersError({required String message})`; own additional `PagingController<int, CustomerOrderSummaryModel>` disposed in `close()`; add methods `fetchCustomerDetail`, `fetchCustomerStats`, `fetchCustomerOrders`, `fetchCustomerActivity`
- [x] T062 [US5] Update `CustomerDetailsScreen` in `lib/features/users/presentation/screens/customer_details_screen.dart`: wired `BlocBuilder<UsersCubit, UsersState>` per panel with concern-specific `buildWhen`; `PagedListView` bound to `customerOrdersPagingController`; empty state on empty orders; activity in reverse-chronological order; `avatarUrl` via `CachedNetworkImage`; FR-031 labels applied
- [x] T063 [US5] Update `app_router.dart` to provide `UsersCubit` via `BlocProvider.value` to `CustomerDetailsScreen`; updated `UsersManagementScreen` to pass `extra: user.id` on customer row tap
- [x] T064 [US5] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Customer Details wired; all MISSING endpoints surface readable errors; single UsersCubit confirmed.

---

## Phase 8: User Story 6 — Admin Orders Management (Priority: P6)

**Goal**: Paginated orders list with search/sort/status filter; order detail with full timeline; admin can update order status. Order stats endpoint is MISSING. Shared models (`OrderBrandModel`, `VariantDetailsModel`) imported from `lib/core/network/models/`.

**Independent Test**: Orders table paginates live; search and status filter update results; tap order → detail with timeline; update order status → UI reflects change within 2 s.

- [x] T065 [P] [US6] Create `OrderCustomerModel` in `lib/features/orders/data/models/order_customer_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `String? phone`
- [x] T066 [P] [US6] Create `OrderListItemModel` in `lib/features/orders/data/models/order_list_item_model.dart`: `@JsonSerializable` with `String id`, `String trackingId`, `OrderStatus status`, `double total`, `OrderBrandModel brand` (from `lib/core/network/models/`), `OrderCustomerModel customer`, `int itemCount`, `DateTime createdAt`
- [x] T067 [P] [US6] Create `OrderProductModel` in `lib/features/orders/data/models/order_product_model.dart`: `@JsonSerializable` with `String id`, `String name`, `String? imagePath`
- [x] T068 [P] [US6] Create `ShippingAddressModel` in `lib/features/orders/data/models/shipping_address_model.dart`: `@JsonSerializable` with `String fullName`, `String street`, `String city`, `String? postalCode`, `String country`, `String? phone`
- [x] T069 [P] [US6] Create `OrderItemModel` in `lib/features/orders/data/models/order_item_model.dart`: `@JsonSerializable` with `OrderProductModel product`, `VariantDetailsModel? variantDetails` (from `lib/core/network/models/`), `int quantity`, `double priceAtPurchase`, `double lineTotal`
- [x] T070 [P] [US6] Create `OrderTimelineModel` in `lib/features/orders/data/models/order_timeline_model.dart`: `@JsonSerializable` with `OrderStatus status`, `DateTime timestamp`
- [x] T071 [P] [US6] Create `OrderDetailModel` in `lib/features/orders/data/models/order_detail_model.dart`: `@JsonSerializable` with `String id`, `String trackingId`, `OrderStatus status`, `double subtotal`, `double shippingCost`, `double total`, `OrderBrandModel brand` (from `lib/core/network/models/`), `OrderCustomerModel customer`, `ShippingAddressModel shippingAddress`, `List<OrderItemModel> items`, `List<OrderTimelineModel> timeline`, `DateTime createdAt`, `DateTime updatedAt`
- [x] T072 [P] [US6] Create `UpdateOrderStatusRequestModel` in `lib/features/orders/data/models/update_order_status_request_model.dart`: `@JsonSerializable` with `OrderStatus status`
- [x] T073 [P] [US6] Create orders endpoint constants in `lib/features/orders/data/apis/orders_api.dart`: path constants for all four orders endpoints (M4)
- [x] T074 [US6] Create Retrofit `OrdersApiService` in `lib/features/orders/data/apis/orders_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/admin/orders')` with `page`, `limit`, `status`, `search`, `sort`; `@GET('/admin/orders/stats')`; `@GET('/admin/orders/{orderId}')`; `@PATCH('/admin/orders/{orderId}/status')` with `@Body UpdateOrderStatusRequestModel`
- [x] T075 [US6] Implement `OrdersRepoImpl` in `lib/features/orders/data/repos/orders_repo_impl.dart`: `getOrders(...)`, `getOrderStats()`, `getOrderDetail(orderId)`, `updateOrderStatus(orderId, request)` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T076 [US6] Register `OrdersApiService` and `OrdersRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T077 [US6] Update `OrdersCubit` in `lib/features/orders/presentation/cubits/orders_cubit.dart`: inject `OrdersRepoImpl`; own and dispose `PagingController<int, OrderListItemModel>`; `fetchOrderStats()` emitting `statsLoading/Success/Error`; `fetchOrders({status, search, sort})` updating PagingController; `fetchOrderDetail(orderId)` emitting `detailLoading/Success/Error`; `updateOrderStatus(orderId, request)` emitting `updateLoading/Success/Error`; fold all errors via `error.apiErrorModel.errorMessage`; add domain-omitted comment
- [x] T078 [US6] Update `OrdersScreen` and `OrderDetailScreen` in `lib/features/orders/presentation/screens/`: **(U1) preserve the existing widget tree exactly — only replace hardcoded values with live model/state data; no layout restructuring, component renames, or widget substitutions permitted**; `PagedListView` bound to PagingController; empty-state on empty page: `Center(child: Text(context.tr(LocaleKeys.orders_noOrdersFound), style: TextStyles.cairo16BlackMedium))` (M3); search/status-filter/sort controls call `fetchOrders(...)`; `ErrorRetryWidget` for stats panel (MISSING); `OrderDetailScreen` uses `BlocBuilder` scoped to detail states; `OrderProgressTimeline` widget receives `timeline[]` data; status-update wrapped in `AppDialogs` confirmation dialog; update error shown via `AppDialogs.showDialogError()`; update success reflected immediately via state rebuild; all `imagePath` fields via `CachedNetworkImage` (L2); **(U2) any existing static UI component with no corresponding field in the order models MUST be commented out in-place with `// TODO(#issue):` directly above it — never silently deleted**; **FR-031 label audit**: rename any labels not matching API field names (`trackingId`, `shippingCost`, etc.) (H3)
- [x] T079 [US6] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Orders Management end-to-end functional; status updates reflect within 2 s.

---

## Phase 9: User Story 7 — Admin Returns Management (Priority: P7)

**Goal**: Paginated issues list with status/type filters; issue detail with admin note field; status update. List and status-update endpoints are MISSING. `VariantDetailsModel` imported from `lib/core/network/models/` (C3).

**Independent Test**: Returns screen shows `ErrorRetryWidget` for list (MISSING); open a known issue detail via direct route; status update dialog surfaces API error gracefully.

- [x] T080 [P] [US7] Create `IssueCustomerModel` and `IssueListItemModel` in `lib/features/returns/data/models/issue_list_item_model.dart`: `@JsonSerializable`; `IssueCustomerModel` with `String id`, `String fullName`; `IssueListItemModel` with `String id`, `String ticketNumber`, `IssueType type`, `IssueStatus status`, `String orderId`, `String trackingId`, `IssueCustomerModel customer`, `DateTime createdAt`
- [x] T081 [P] [US7] Create `IssueOrderItemModel` and `IssueDetailModel` in `lib/features/returns/data/models/issue_detail_model.dart`: `@JsonSerializable`; `IssueOrderItemModel` with `String name`, `String? imagePath`, `VariantDetailsModel? variantDetails` (imported from `lib/core/network/models/variant_details_model.dart` — C3); `IssueDetailModel` with `String id`, `String ticketNumber`, `IssueType type`, `IssueStatus status`, `IssueOrderItemModel orderItem`, `String? notes`, `List<String> attachmentUrls`, `String? adminNote`, `DateTime createdAt`, `DateTime updatedAt`
- [x] T082 [P] [US7] Create `UpdateIssueStatusRequestModel` in `lib/features/returns/data/models/update_issue_status_request_model.dart`: `@JsonSerializable` with `IssueStatus status`, `String? adminNote`
- [x] T083 [P] [US7] Create returns endpoint constants in `lib/features/returns/data/apis/returns_api.dart`: path constants for all three returns endpoints (M4)
- [x] T084 [US7] Create Retrofit `ReturnsApiService` in `lib/features/returns/data/apis/returns_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/admin/orders/issues')` with `page`, `limit`, `status`, `type`; `@GET('/orders/{orderId}/issues/{issueId}')`; `@PATCH('/orders/{orderId}/issues/{issueId}/status')` with `@Body UpdateIssueStatusRequestModel`
- [x] T085 [US7] Implement `ReturnsRepoImpl` in `lib/features/returns/data/repos/returns_repo_impl.dart`: `getIssues(...)`, `getIssueDetail(orderId, issueId)`, `updateIssueStatus(orderId, issueId, request)` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T086 [US7] Register `ReturnsApiService` and `ReturnsRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T087 [US7] Update `ReturnsCubit` in `lib/features/returns/presentation/cubits/returns_cubit.dart`: inject `ReturnsRepoImpl`; own and dispose `PagingController<int, IssueListItemModel>`; `fetchIssues({IssueStatus? status, IssueType? type})` updating PagingController; `fetchIssueDetail(orderId, issueId)` emitting `detailLoading/Success/Error`; `updateIssueStatus(orderId, issueId, request)` emitting `updateLoading/Success/Error`; fold errors via `error.apiErrorModel.errorMessage`; add domain-omitted comment
- [x] T088 [US7] Update `ReturnsScreen` and issue detail screen in `lib/features/returns/presentation/screens/`: **(U1) preserve the existing widget tree exactly — only replace hardcoded values with live model/state data; no layout restructuring, component renames, or widget substitutions permitted**; `PagedListView` bound to PagingController with `ErrorRetryWidget` for MISSING list; status/type filter dropdowns call `fetchIssues(...)`; empty-state on empty page: `Center(child: Text(context.tr(LocaleKeys.returns_noIssuesFound), style: TextStyles.cairo16BlackMedium))` (M3); detail panel shows all `IssueDetailModel` fields; `attachmentUrls` rendered as image list via `CachedNetworkImage` (L2); `adminNote` `AppTextFormField`; status-update dialog (`AppDialogs.showDialogError()` for invalid transitions); update success reflected via state rebuild; **(U2) any existing static UI component with no corresponding field in the returns models MUST be commented out in-place with `// TODO(#issue):` directly above it — never silently deleted**; **FR-031 label audit**: rename labels not matching API (`ticketNumber`, `attachmentUrls`, etc.) (H3)
- [x] T089 [US7] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Returns screen handles MISSING list gracefully; detail and status-update flow correct.

---

## Phase 10: User Story 8 — Admin System Settings (Priority: P8)

**Goal**: Settings screen loads current config and saves changes. Payment-method and notification toggle endpoints are MISSING.

**Independent Test**: Load Settings; current values populated; update a value and save; `AppNotifications.showSuccess()` appears (M2); non-super_admin gets readable 403 dialog.

- [x] T090 [P] [US8] Create `AdminSettingsModel` in `lib/features/settings/data/models/admin_settings_model.dart`: `@JsonSerializable` with `double shippingFee`, `double freeShippingThreshold`, `double taxPercent`, `String supportPhone`, `String supportEmail`, `DateTime? updatedAt`
- [x] T091 [P] [US8] Create `UpdateSettingsRequestModel` in `lib/features/settings/data/models/update_settings_request_model.dart`: `@JsonSerializable` with all fields nullable: `double? shippingFee`, `double? freeShippingThreshold`, `double? taxPercent`, `String? supportPhone`, `String? supportEmail`
- [x] T092 [P] [US8] Create settings endpoint constants in `lib/features/settings/data/apis/settings_api.dart`: path constants for `/admin/settings`, `/admin/settings/payment-methods`, `/admin/settings/notifications` (M4)
- [x] T093 [US8] Create Retrofit `SettingsApiService` in `lib/features/settings/data/apis/settings_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/admin/settings')`; `@PATCH('/admin/settings')` with `@Body UpdateSettingsRequestModel`; `@PATCH('/admin/settings/payment-methods')` placeholder; `@PATCH('/admin/settings/notifications')` placeholder
- [x] T094 [US8] Implement `SettingsRepoImpl` in `lib/features/settings/data/repos/settings_repo_impl.dart`: `getSettings()`, `updateSettings(request)`, `updatePaymentMethods(...)`, `updateNotifications(...)` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T095 [US8] Register `SettingsApiService` and `SettingsRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T096 [US8] Update `SettingsCubit` in `lib/features/settings/presentation/cubits/settings_cubit.dart`: inject `SettingsRepoImpl`; `fetchSettings()` emitting `settingsLoading/Success/Error`; `updateSettings(request)` emitting `updateLoading/Success/Error`; `updatePaymentMethods(...)` and `updateNotifications(...)` wired to repo but call sites in screen marked `// TODO(#<issue>): MISSING endpoint` (M5); fold errors via `error.apiErrorModel.errorMessage`; add domain-omitted comment
- [x] T097 [US8] Update `SettingsScreen` in `lib/features/settings/presentation/screens/settings_screen.dart`: **(U1) preserve the existing widget tree exactly — only replace hardcoded values with live model/state data; no layout restructuring, component renames, or widget substitutions permitted**; `BlocBuilder` scoped to `settingsLoading/Success/Error`; `ErrorRetryWidget` on load failure; save button calls `updateSettings`; on `updateSuccess` → `BlocListener` triggers `AppNotifications.showSuccess(context.tr(LocaleKeys.settings_updatedSuccessfully))` (M2); on `updateError` → `BlocListener` triggers `AppDialogs.showDialogError(context, error.message)`; 403 error surfaced as readable dialog; payment/notification toggle call sites in Cubit marked `// TODO(#<issue>): MISSING` (M5); **(U2) any existing static UI component with no corresponding field in the settings models MUST be commented out in-place with `// TODO(#issue):` directly above it — never silently deleted**; **FR-031 label audit**: rename any UI labels not matching API field names (`shippingFee`, `taxPercent`, `supportPhone`, etc.) (H3)
- [x] T098 [US8] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Settings loads and saves correctly; 403 and MISSING endpoints surface readable feedback.

---

## Phase 11: User Story 9 — Shared Edit Profile and Change Password (Priority: P9)

**Goal**: Any authenticated user can fetch their profile, update fields, upload an avatar, and change their password. All endpoints are AVAILABLE.

**Independent Test**: Navigate to Edit Profile; current data pre-filled; update a field and save; `AppNotifications.showSuccess()` appears; upload avatar; change password and confirm form clears.

- [x] T099 [P] [US9] Create `ProfileUserModel` in `lib/features/profile/data/models/profile_user_model.dart`: `@JsonSerializable` with `String id`, `String fullName`, `String email`, `Gender? gender`, `String? phoneNumber`, `DateTime? dob`, `String? avatarUrl`, `DateTime? createdAt`, `DateTime? updatedAt`
- [x] T100 [P] [US9] Create `UpdateProfileRequestModel` in `lib/features/profile/data/models/update_profile_request_model.dart`: `@JsonSerializable` with `String? fullName`, `String? phoneNumber`, `String? dob` (`yyyy-MM-dd`), `Gender? gender`, `String? avatarUrl`
- [x] T101 [P] [US9] Create `ChangePasswordRequestModel` in `lib/features/profile/data/models/change_password_request_model.dart`: `@JsonSerializable` with `String currentPassword`, `String newPassword`
- [x] T102 [P] [US9] Create `UploadResponseModel` in `lib/features/profile/data/models/upload_response_model.dart`: `@JsonSerializable` with `String url`
- [x] T103 [P] [US9] Create profile endpoint constants in `lib/features/profile/data/apis/profile_api.dart`: path constants for `/users/profile`, `/auth/change-password`, `/uploads/images` (M4)
- [x] T104 [US9] Create Retrofit `ProfileApiService` in `lib/features/profile/data/apis/profile_api_service.dart`: annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; `@GET('/users/profile')`; `@PUT('/users/profile')` with `@Body UpdateProfileRequestModel`; `@MultiPart @POST('/uploads/images')` with `@Part` file field returning `UploadResponseModel`; `@POST('/auth/change-password')` with `@Body ChangePasswordRequestModel`
- [x] T105 [US9] Implement `ProfileRepoImpl` in `lib/features/profile/data/repos/profile_repo_impl.dart`: `fetchProfile()`, `updateProfile(request)`, `uploadAvatar(file)`, `changePassword(request)` each returning `Either<ApiErrorHandler, T>`; add domain-omitted comment
- [x] T106 [US9] Register `ProfileApiService` and `ProfileRepoImpl` in `lib/core/di/dependency_injection.dart`
- [x] T107 [US9] Update `ProfileCubit` in `lib/features/profile/presentation/cubits/profile_cubit.dart`: inject `ProfileRepoImpl`; `fetchProfile()` emitting `profileLoading/Success/Error` and pre-filling controllers on success; `updateProfile(request)` emitting `updateLoading/Success/Error`; `uploadAvatar(file)` emitting `uploadLoading/Success/Error` — on success passes returned `url` to `UpdateProfileRequestModel.avatarUrl` for a subsequent `updateProfile` call; `changePassword(request)` emitting `changePasswordLoading/Success/Error` — on success clears password controllers; fold all errors via `error.apiErrorModel.errorMessage`; add domain-omitted comment
- [x] T108 [US9] Update `EditProfileScreen` and `ChangePasswordScreen` in `lib/features/profile/presentation/screens/`: **(U1) preserve the existing widget tree exactly — only replace hardcoded values with live model/state data; no layout restructuring, component renames, or widget substitutions permitted**; `BlocListener<ProfileCubit, ProfileState>` for side-effects: `updateSuccess` → `AppNotifications.showSuccess(context.tr(LocaleKeys.profile_updatedSuccessfully))` (M2); `changePasswordSuccess` → `AppNotifications.showSuccess(context.tr(LocaleKeys.profile_passwordChangedSuccessfully))` then clear controllers; `uploadError` → `AppNotifications.showError(context.tr(LocaleKeys.profile_avatarUploadFailed))` without losing other form edits; `updateError`/`changePasswordError` → `AppDialogs.showDialogError()`; `BlocBuilder` for loading state on action buttons; current `avatarUrl` displayed via `CachedNetworkImage` (L2); **(U2) any existing static UI component with no corresponding field in the profile models MUST be commented out in-place with `// TODO(#issue):` directly above it — never silently deleted**; **FR-031 label audit**: rename any labels not matching API field names (H3)
- [x] T109 [US9] Run `flutter pub run build_runner build --delete-conflicting-outputs` and `flutter analyze`

**Checkpoint**: Profile management fully functional; avatar upload correctly chained to profile update.

---

## Phase 12: Polish & Cross-Cutting Concerns

- [x] T110 [P] [POLISH] FR-031 full label audit: review all modified screens against `contracts/endpoint-registry.md`; produce a list of any remaining label mismatches and rename them in-place; no new widgets — rename existing label strings only
- [ ] T111 [P] [POLISH] Run `flutter analyze` across entire project; achieve zero warnings (requirement for SC-006)
- [ ] T112 [P] [POLISH] Run `flutter test`; confirm all existing tests pass with updated enums (`UserRole.member` → `customer`), corrected `@JsonValue` strings, and new `Either<ApiErrorHandler, T>` return types
- [ ] T113 [POLISH] Run `flutter run -d chrome`; manually verify full login → admin dashboard flow end-to-end; confirm at least one data screen shows live data (SC-001, SC-002)
- [x] T114 [POLISH] Search codebase for any remaining hardcoded stub values, fake credentials, or mock data outside vendor-specific screens; remove or replace with `// TODO(#<issue>):` stubs (SC-002)
- [x] T115 [POLISH] Verify all non-login auth flows (`createAccount`, `forgotPassword`, `verifyOtp`, `newPassword`) have `// TODO(#<issue>):` stubs at their Cubit call sites and do NOT reach the real API (SC-007)
- [ ] T116 [POLISH] Run final localization generation: `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization` and `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — **BLOCKS all user stories**
- **Phases 3–11 (User Stories)**: All depend on Phase 2 completion; proceed in priority order or in parallel if staffed
- **Phase 12 (Polish)**: Depends on all desired user stories being complete

### User Story Dependencies

| Story | Depends On | Notes |
|-------|------------|-------|
| US1 (Auth) | Phase 2 | Fully independent; MUST ship first — gates navigation to all screens |
| US2 (Dashboard) | Phase 2 | Independent data layer; needs login to navigate |
| US3 (Users) | Phase 2 | Independent data layer; US4/US5 navigate FROM here |
| US4 (Vendor Detail) | US3 | `brandOwnerId` comes from users-table row tap; UsersCubit extended in T048 |
| US5 (Customer Detail) | US3 | `customerId` comes from users-table row tap; UsersCubit extended in T061; **T055 uses `OrderBrandModel` created in T006 (Phase 2)** — already satisfied (L1) |
| US6 (Orders) | Phase 2 | Independent; `OrderBrandModel` and `VariantDetailsModel` from Phase 2 T006/T007 |
| US7 (Returns) | Phase 2 | `VariantDetailsModel` from Phase 2 T007 |
| US8 (Settings) | Phase 2 | Fully independent |
| US9 (Profile) | Phase 2 | Fully independent |

**Cross-phase dependency resolved (L1)**: `CustomerOrderSummaryModel` (T055, Phase 7/US5) references `OrderBrandModel`. This model is created in **T006 (Phase 2)** — not in a feature phase — so it is always available before any user story begins.

### Within Each User Story

- Model tasks marked `[P]` can be created in parallel (different files)
- API service depends on models and endpoint-constants
- Repo depends on API service
- DI registration depends on repo and service
- Cubit/screen update depends on DI

### Parallel Opportunities

```bash
# Phase 2 — T005, T006, T007 can run in parallel (independent files):
T005  lib/core/network/models/pagination_model.dart
T006  lib/core/network/models/order_brand_model.dart
T007  lib/core/network/models/variant_details_model.dart

# Phase 5 — parallel model creation:
T030  admin_user_model.dart
T031  users_list_response_model.dart
T032  user_stats_model.dart
T033  brand_owner_list_item_model.dart
T034  users_api.dart (endpoint constants)

# Phase 8 — all 9 model/constants tasks parallelizable:
T065  order_customer_model.dart
T066  order_list_item_model.dart
T067  order_product_model.dart
T068  shipping_address_model.dart
T069  order_item_model.dart
T070  order_timeline_model.dart
T071  order_detail_model.dart
T072  update_order_status_request_model.dart
T073  orders_api.dart
```

---

## Implementation Strategy

### MVP First (US1 Only)

1. Complete Phase 1 (T001)
2. Complete Phase 2 (T002–T012) — CRITICAL GATE
3. Complete Phase 3 (T013–T020) — US1 Login
4. **STOP and VALIDATE**: `flutter run -d chrome`; test login with real credentials
5. Demo login-gated dashboard

### Incremental Delivery

1. Setup + Foundational → gates open
2. US1 → validate → demo (MVP)
3. US2 → validate → demo
4. US3 → then US4 → then US5 (Cubit grows incrementally each phase)
5. US6 → US7 → US8 + US9 (parallel if staffed)
6. Phase 12 Polish → merge

### After Each Phase

```bash
flutter pub run build_runner build --delete-conflicting-outputs
flutter analyze          # zero warnings required
flutter test             # all tests pass
flutter run -d chrome    # verify on target device
```

---

## Notes

- `[P]` = different files, no intra-phase dependency — safe to parallelize
- `[Story]` label maps each task to a user story for independent traceability
- **`Either<ApiErrorHandler, T>`** throughout (H1); access message via `error.apiErrorModel.errorMessage`
- **Single `UsersCubit`** manages Users list, Vendor Detail, and Customer Detail concerns (C1); registered as `@lazySingleton` and provided to all three screens via `BlocProvider(create: (_) => getIt<UsersCubit>(), ...)`
- **Shared core models** — `OrderBrandModel` and `VariantDetailsModel` live in `lib/core/network/models/` (C2/C3); never in a feature folder
- **No user/vendor creation APIs** — Add New User submit and brand creation are `// TODO(#<issue>):` stubs only (M1/M5)
- **14 MISSING endpoints** are wired with full Retrofit services; they surface API errors via `ErrorRetryWidget` (Pattern 1) or `AppDialogs.showDialogError()` (Pattern 2) — never silent empty states (SC-003, SC-006)
- **All `PagingController` instances** owned by `UsersCubit` (two: users-list + customer-orders) and `OrdersCubit` (one) and `ReturnsCubit` (one) — all disposed in `close()`
- **JWT stored via `SharedPrefHelper.setSecuredString`** (secure storage) — not plain SharedPreferences
- Every repo carries `// Domain layer omitted: pure pass-through — no business logic required.`
