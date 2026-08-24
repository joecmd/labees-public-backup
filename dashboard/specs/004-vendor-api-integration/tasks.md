# Tasks: Vendor API Integration

**Feature**: `004-vendor-api-integration` | **Generated**: 2026-06-16  
**Input**: plan.md, spec.md, data-model.md, contracts/api-contracts.md, research.md, quickstart.md  
**Branch**: `004-vendor-api-integration`

---

## Format: `[ID] [P?] [Story] Description — file path`

- **[P]**: Can run in parallel (different files, no cross-task dependencies within the same phase)
- **[USx]**: Which user story this task belongs to
- All tasks are immediately executable — no additional context required

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Shared infrastructure required before any user story can be implemented. No story dependencies.

- [x] T001 Add `yearly` variant to `DashboardPeriod` enum with `@JsonValue('yearly')` in `lib/core/helpers/constants.dart`
- [x] T002 [P] Delete `lib/features/profile/data/models/upload_response_model.dart` and `lib/features/profile/data/models/upload_response_model.g.dart` if they exist (the profile feature was using a partial version of this model — the promoted core version replaces it); then create `UploadResponseData` (fields: `fileId: String`, `url: String` — both non-nullable) and `UploadApiResponse` (fields: `success: bool?`, `data: UploadResponseData?`) in `lib/core/network/models/upload_response_model.dart`
- [x] T003 [P] Create `UploadApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `@POST('/uploads/images') @MultiPart() Future<UploadApiResponse> uploadImage(@Part(name: 'image') File image)` in `lib/core/network/upload_api_service.dart`
- [x] T004 [P] Create two files: (1) `lib/core/network/models/brand_name_model.dart` — containing `BrandNameLocale` (fields: `en: String?`, `ar: String?`) and `BrandName` (fields: `en: BrandNameLocale?`, `ar: BrandNameLocale?`) — shared by both vendor and store features; (2) `lib/features/vendor/data/models/brand_model.dart` — containing `BrandModel`, `GetMyBrandData`, and `GetMyBrandApiResponse` — importing `BrandName` and `BrandNameLocale` from `lib/core/network/models/brand_name_model.dart`

**Checkpoint**: Core upload infrastructure (`UploadApiService`, `UploadResponseData`) and shared brand name models (`BrandNameLocale`, `BrandName`) are ready — vendor story implementation can now begin. `BrandService` is created in Phase 3 after `VendorDashboardApiService` exists.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: DI registration for core shared infrastructure. MUST complete before any user story Cubit can be registered.

**⚠️ CRITICAL**: No user story DI or screen wiring can begin until this phase is complete.

- [x] T006 Register `UploadApiService` as `getIt.registerLazySingleton<UploadApiService>(() => UploadApiService(dio))` at the top of `setupGetIt()` in `lib/core/di/dependency_injection.dart`

**Checkpoint**: UploadApiService is available for injection — proceed to user story phases.

---

## Phase 3: User Story 1 — Vendor Views Dashboard Overview (Priority: P1) 🎯 MVP

**Goal**: Replace static vendor dashboard data with live stats and sales chart from the backend. First screen a vendor sees on login delivers real KPIs.

**Independent Test**: Log in as a brand owner → navigate to Vendor Dashboard → verify stat cards show live `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount` → switch period to `weekly` → verify both stats and chart update → disconnect network → verify `ErrorRetryWidget` appears with retry action.

### Implementation for User Story 1

- [x] T007 [P] [US1] Create `VendorStatsData` and `VendorStatsApiResponse` models (fields: `period: DashboardPeriod`, `totalSales: int`, `totalOrders: int`, `totalRevenue: double`, `avgRating: double`, `returnCount: int`) in `lib/features/vendor/data/models/vendor_stats_model.dart`
- [x] T008 [P] [US1] Create `SalesChartDataPoint`, `SalesChartData`, and `SalesChartApiResponse` models (fields on `SalesChartDataPoint`: `date: String`, `sales: double`, `orderCount: int`; fields on `SalesChartData`: `period: DashboardPeriod`, `data: List<SalesChartDataPoint>`) in `lib/features/vendor/data/models/sales_chart_model.dart`
- [x] T009 [P] [US1] Create `VendorDashboardState` as `@freezed` sealed union with triads for `brandInit` (loading/success/error), `stats` (loading/success carrying `VendorStatsData`/error), and `chart` (loading/success carrying `SalesChartData`/error) in `lib/features/vendor/presentation/cubits/vendor_dashboard_state.dart`
- [x] T010 [US1] Create endpoint path constants (`vendorDashboardStats`, `vendorDashboardSalesChart`, `getMyBrand`) in `lib/features/vendor/data/apis/vendor_dashboard_api.dart`
- [x] T011 [US1] Create `VendorDashboardApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `getStats({@Query('period') String? period})`, `getSalesChart({@Query('period') String? period})`, and `getMyBrand()` methods in `lib/features/vendor/data/apis/vendor_dashboard_api_service.dart`
- [x] T011b [US1] Create `BrandService` class in `lib/features/vendor/data/services/brand_service.dart`; constructor accepts `VendorDashboardApiService`; exposes `String? get brandId`, `BrandModel? get brand`, `Future<Either<ApiErrorHandler, BrandModel>> init()` (returns cached model if already loaded), and `void dispose()` method; will be registered as `getIt.registerLazySingleton<BrandService>(() => BrandService(getIt<VendorDashboardApiService>()))` in T014
- [x] T012 [US1] Create `VendorDashboardRepoImpl` with `getStats(String? period)` and `getSalesChart(String? period)` methods each returning `Either<ApiErrorHandler, T>`; catch block calls `ApiErrorHandler.handle(e)` in `lib/features/vendor/data/repos/vendor_dashboard_repo_impl.dart`
- [x] T013 [US1] Create `VendorDashboardCubit` with comment `// Domain layer omitted: pure pass-through — no business logic required.`; implement `initVendorDashboard()` that calls `_brandService.init()` first, emits `brandInitLoading/Error/Success`, then fires `loadStats()` and `loadChart()` concurrently; implement `loadStats({String period = 'monthly'})` and `loadChart({String period = 'monthly'})` using `result.fold(...)`; use `buildWhen`/`listenWhen` by concern in `lib/features/vendor/presentation/cubits/vendor_dashboard_cubit.dart`
- [x] T014 [US1] Register `VendorDashboardApiService`, `BrandService` (injecting `VendorDashboardApiService`), `VendorDashboardRepoImpl`, and `VendorDashboardCubit` (injecting repo + BrandService) as lazySingleton/factory in `lib/core/di/dependency_injection.dart`
- [x] T015 [US1] Wire `VendorDashboardScreen` — wrap with `BlocProvider<VendorDashboardCubit>`; call `initVendorDashboard()` in `initState`; add `BlocBuilder` with `buildWhen` for brandInit states showing `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` on loading, `ErrorRetryWidget` on error; add separate `BlocBuilder` for stats states replacing static stat card values with live `VendorStatsData` fields; add separate `BlocBuilder` for chart states replacing static chart data with live `SalesChartData`; add period-switcher callbacks that call `loadStats(period:)` and `loadChart(period:)`; add locale keys: `vendor_dashboard_period_daily`, `vendor_dashboard_period_weekly`, `vendor_dashboard_period_monthly`, `vendor_dashboard_period_yearly`, `vendor_dashboard_brand_init_error`, `vendor_dashboard_stats_error`, `vendor_dashboard_chart_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/vendor/presentation/screens/vendor_dashboard_screen.dart`
- [ ] T016 [US1] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 4

**Checkpoint**: Vendor Dashboard is fully functional with live data — independently testable and demonstrable as MVP.

---

## Phase 4: User Story 2 — Vendor Manages Orders (Priority: P1)

**Goal**: Replace static orders list and detail with live brand-scoped data; enable order status advancement through valid transitions.

**Independent Test**: Browse Orders screen as brand owner → verify each row shows live `trackingId`, `status`, `total`, `createdAt`, `customer.fullName` → search by tracking ID → filter by `pending` → sort by `createdAt_desc` → open an order → verify `items[]`, `shippingAddress`, `subtotal`, `shippingCost`, `total`, `timeline[]` are visible → tap advance-status button on a `pending` order → verify status becomes `preparing` → verify `AppNotifications.showSuccess()` appears → verify empty-state message for an empty filter.

### Implementation for User Story 2

- [x] T017 [P] [US2] Create `VendorOrderPreviewProduct`, `VendorOrderPreviewItem`, `VendorOrderCustomer`, `VendorOrderListItem`, `VendorOrdersListData`, and `VendorOrdersListApiResponse` models (reuse `OrderStatus` enum and `PaginationModel` from core) in `lib/features/orders/data/models/vendor_order_list_item_model.dart`
- [x] T018 [P] [US2] Create `VendorOrderDetailCustomer` and `VendorOrderDetailModel` models (reuse existing `OrderItemModel`, `ShippingAddressModel`, `OrderTimelineModel`, `OrderStatus` from `features/orders/data/models/`) with `VendorOrderDetailApiResponse` in `lib/features/orders/data/models/vendor_order_detail_model.dart`
- [x] T019 [P] [US2] Create vendor endpoint path constants (`vendorOrders`, `vendorOrderDetail`, `vendorOrderStatus`) in `lib/features/orders/data/apis/vendor_orders_api.dart`
- [x] T020 [US2] Create `VendorOrdersApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `getOrders(brandId, {page, limit, status, search, sort})`, `getOrderDetail(brandId, orderId)`, and `updateOrderStatus(brandId, orderId, body)` methods in `lib/features/orders/data/apis/vendor_orders_api_service.dart`
- [x] T021 [US2] Create `VendorOrdersRepoImpl` with `getOrders`, `getOrderDetail`, and `updateOrderStatus` methods each returning `Either<ApiErrorHandler, T>`; catch block calls `ApiErrorHandler.handle(e)` in `lib/features/orders/data/repos/vendor_orders_repo_impl.dart`
- [x] T022 [US2] Extend `OrdersState` with vendor concern groups: add `vendorOrdersLoading/Success(orders, pagination)/Error`, `vendorOrderDetailLoading/Success(order)/Error`, and `vendorOrderStatusLoading/Success/Error` factory constructors to the existing `@freezed` class in `lib/features/orders/presentation/cubits/orders_state.dart`
- [x] T023 [US2] Extend `OrdersCubit` to inject `VendorOrdersRepoImpl` and `BrandService` via constructor; add `PagingController<int, VendorOrderListItem> vendorOrdersPagingController` with `firstPageKey: 1` (parallel to the existing admin `pagingController`); wire `loadVendorOrders({status, search, sort})` as the page request listener via `vendorOrdersPagingController.addPageRequestListener`; use `vendorOrdersPagingController.appendPage/appendLastPage` in fold success, `vendorOrdersPagingController.error(error)` on fold error, `vendorOrdersPagingController.refresh()` on filter change, `vendorOrdersPagingController.dispose()` in `close()` — matching the existing admin `pagingController` pattern; add `loadVendorOrderDetail(orderId)` and `updateVendorOrderStatus(orderId, newStatus)` methods using `result.fold(...)`; use `buildWhen`/`listenWhen` by concern in `lib/features/orders/presentation/cubits/orders_cubit.dart`
- [x] T024 [US2] Register `VendorOrdersApiService` and `VendorOrdersRepoImpl` as lazySingleton; update `OrdersCubit` factory registration to inject `VendorOrdersRepoImpl` and `BrandService` in `lib/core/di/dependency_injection.dart`
- [x] T025 [US2] Wire `VendorOrdersScreen` — replace static table with `PagedListView` (or `PagedSliverList` if inside a `CustomScrollView`) connected to `OrdersCubit.vendorOrdersPagingController`; set `newPageProgressIndicatorBuilder` to `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`, `newPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `vendorOrdersPagingController.retryLastFailedRequest()`, `noItemsFoundIndicatorBuilder` to empty-state text (`TextStyles.cairo16BlackMedium`, locale key: `vendor_orders_empty`), `firstPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `vendorOrdersPagingController.refresh()`; wire `status`/`search`/`sort` UI controls to call `vendorOrdersPagingController.refresh()` after updating filter state in the cubit; add `BlocListener` with `listenWhen` for `vendorOrderStatus` states showing `AppNotifications.showSuccess/Error`; implement order advance-status button as `switch (status) { OrderStatus.pending → "Mark as Preparing" button, OrderStatus.preparing → "Mark as Out for Delivery" button, _ → SizedBox.shrink() }`; add locale keys: `vendor_orders_empty`, `vendor_orders_mark_preparing`, `vendor_orders_mark_out_for_delivery`, `vendor_orders_status_success`, `vendor_orders_status_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/orders/presentation/screens/vendor_orders_screen.dart`
- [ ] T026 [US2] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 5

**Checkpoint**: Vendor Orders list, detail, and status advancement are fully functional — independently testable.

---

## Phase 5: User Story 3 — Vendor Manages Products (Priority: P1)

**Goal**: Replace static product catalog with live data; enable full product CRUD with image upload, variant management, and stats card.

**Independent Test**: Open Products screen → verify stats card shows live `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `averageRating`, `topSelling[]` → verify product list loads with name/price/imageUrl/category/brand → search by name → filter by categoryId → tap "Add Product" → fill form → upload an image → tap "Save" → verify `AppNotifications.showSuccess()` appears and product is in list → open same product in edit mode → verify form is pre-filled → delete the product → verify navigation back to list.

### Implementation for User Story 3

- [x] T027 [P] [US3] Create `ProductBrandRef`, `ProductCategoryRef`, `ProductListItem`, `ProductsListData`, and `ProductsListApiResponse` models in `lib/features/products/data/models/product_list_item_model.dart`
- [x] T028 [P] [US3] Create `ProductVariantModel` (fields: `id: String?`, `size: String?`, `color: String?`, `colorHex: String?`, `stock: int`, `sku: String?`) in `lib/features/products/data/models/product_variant_model.dart`
- [x] T029 [P] [US3] Create `ProductDetailModel` (reusing `ProductBrandRef`, `ProductCategoryRef`, `ProductVariantModel`) and `ProductDetailApiResponse` in `lib/features/products/data/models/product_detail_model.dart`
- [x] T030 [P] [US3] Create `TopSellingProductModel`, `ProductStatsModel`, and `ProductStatsApiResponse` models in `lib/features/products/data/models/product_stats_model.dart`
- [x] T031 [P] [US3] Create `CreateProductRequestModel` (fields: `name`, `price`, `description`, `categoryId`, `imageUrls: List<String>`) in `lib/features/products/data/models/create_product_request_model.dart`
- [x] T032 [P] [US3] Create `ProductVariantBody`, `CreateVariantRequestModel`, `UpdateVariantRequestModel`, and `DeleteVariantRequestModel` in `lib/features/products/data/models/product_variant_request_model.dart`
- [x] T033 [P] [US3] Create `ProductsState` as `@freezed` sealed union with triads for `stats` (loading/success carrying `ProductStatsModel`/error), `list` (loading/success carrying `List<ProductListItem>` + `PaginationModel`/error), `detail` (loading/success carrying `ProductDetailModel`/error), `upload` (loading/success carrying `List<String> urls`/error), `save` (loading/success/error), `delete` (loading/success/error), `variantSave` (loading/success/error), and `variantDelete` (loading/success/error) in `lib/features/products/presentation/cubits/products_state.dart`
- [x] T034 [US3] Create endpoint path constants (`products`, `productDetail`, `productVariants`, `productStats`, `categories`) in `lib/features/products/data/apis/products_api.dart`
- [x] T035 [US3] Create `ProductsApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `getProductStats()`, `getProducts({brandId, page, limit, categoryId, search})`, `getProductDetail(productId)`, `createProduct(body)`, `updateProduct(productId, body)`, `deleteProduct(productId)`, `getCategories()`, `createVariant(body)`, `updateVariant(body)`, and `deleteVariant(body)` in `lib/features/products/data/apis/products_api_service.dart`
- [x] T036 [US3] Create `ProductsRepoImpl` injecting `ProductsApiService` and `UploadApiService`; implement all product and variant CRUD methods plus `uploadImage(File image)` — each returning `Either<ApiErrorHandler, T>` with `ApiErrorHandler.handle(e)` in the catch block in `lib/features/products/data/repos/products_repo_impl.dart`
- [x] T037 [US3] Create `ProductsCubit` with comment `// Domain layer omitted: pure pass-through — no business logic required.`; inject `ProductsRepoImpl` and `BrandService`; add `PagingController<int, ProductListItem> productsPagingController` with `firstPageKey: 1`; wire `loadProducts({categoryId, search})` as the page request listener via `productsPagingController.addPageRequestListener`; use `productsPagingController.appendPage/appendLastPage` in fold success, `productsPagingController.error(error)` on fold error, `productsPagingController.refresh()` on filter change, `productsPagingController.dispose()` in `close()`; implement `loadProductStats()`, `loadProductDetail(productId)`, `saveProduct({productId? for edit mode})`, `deleteProduct(productId)`, variant CRUD methods, and `uploadProductImages(List<File> images)` with retry: `Future<String?> _uploadWithRetry(File)` retries once on failure then returns `null` (null → silently dropped from displayed list); use `result.fold(...)` throughout; include `buildWhen`/`listenWhen` guidance in comments in `lib/features/products/presentation/cubits/products_cubit.dart`
- [x] T038 [US3] Register `ProductsApiService` and `ProductsRepoImpl` as lazySingleton; register `ProductsCubit` as factory injecting `ProductsRepoImpl` and `BrandService` in `lib/core/di/dependency_injection.dart`
- [x] T039 [US3] Wire `ManageProductsScreen` — add `BlocBuilder` with `buildWhen` for stats states to populate the product stats card; replace static `ProductListingTable` with `PagedSliverList` (inside the existing `CustomScrollView`) connected to `ProductsCubit.productsPagingController`; set `newPageProgressIndicatorBuilder` to `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`, `newPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `productsPagingController.retryLastFailedRequest()`, `noItemsFoundIndicatorBuilder` to empty-state text (`TextStyles.cairo16BlackMedium`, locale key: `manage_products_empty`), `firstPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `productsPagingController.refresh()`; wire search and `categoryId` filter controls to call `productsPagingController.refresh()` after updating filter state in the cubit; add `BlocListener` for `save`/`delete` states showing `AppNotifications.showSuccess/Error`; add delete confirmation dialog before calling `deleteProduct`; add locale keys: `manage_products_empty`, `manage_products_delete_confirm`, `manage_products_delete_success`, `manage_products_delete_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/products/presentation/screens/manage_products_screen.dart`
- [x] T040 [US3] Wire `AddEditProductScreen` — in edit mode call `loadProductDetail(productId)` in `initState` and pre-fill all form cards (`GeneralInfo`, `Pricing`, `Colors`, `SKU`, `Upload`, `Category`) via `BlocBuilder` for detail state; wire image picker to `uploadProductImages` showing `uploadLoading` indicator; add `BlocListener` for `upload`/`save` states showing success/error notifications; add `BlocListener` with `listenWhen` for `delete` concern: on `deleteSuccess` call `context.pop()` to navigate back to the product list; comment out `AddProductCollectionCard` and `AddProductTagsCard` in-place with `// TODO(#<issue>): Collection and tag fields are absent from the current product API contract (POST/PUT /products). Re-enable when the backend exposes these fields.` above each; wire variant add/edit/delete actions to cubit variant methods; wire "Save changes" button to `saveProduct`; add locale keys: `add_product_save_success`, `add_product_save_error`, `add_product_upload_error`, `add_product_delete_success`, `add_product_variant_save_success`, `add_product_variant_delete_success` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/products/presentation/screens/add_edit_product_screen.dart`
- [ ] T041 [US3] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 6

**Checkpoint**: Full product lifecycle (stats, list, create, edit with image upload, variant management, delete) is functional — independently testable.

---

## Phase 6: User Story 4 — Vendor Manages Store Profile (Priority: P2)

**Goal**: Replace static store profile with live brand data; enable bilingual name/description update, logo upload, and category assignment.

**Independent Test**: Open Store Profile screen → verify brand `name` (bilingual), `imageUrl`, and assigned categories with `productCount` are displayed → tap edit → change English and Arabic name → upload a new logo → assign a new category → tap save → verify `AppNotifications.showSuccess()` → attempt to remove a category with linked products → verify `AppNotifications.showError()` with 422 message and other form state is preserved.

### Implementation for User Story 4

- [x] T042 [P] [US4] Create `BrandDetailModel` (full brand profile, importing `BrandName` and `BrandNameLocale` from `lib/core/network/models/brand_name_model.dart`) in `lib/features/store/data/models/brand_detail_model.dart`
- [x] T043 [P] [US4] Create `CategoryLocaleContent`, `CategoryContent`, `BrandCategoryModel`, `BrandCategoriesData`, and `BrandCategoriesApiResponse` models in `lib/features/store/data/models/brand_category_model.dart`
- [x] T044 [P] [US4] Create `UpdateBrandRequestModel` (fields: `name: BrandName?`, `description: BrandName?`, `imageUrl: String?`, `logoUrl: String?`, `coverUrl: String?`, `categoryIds: List<String>?`; import `BrandName` from `lib/core/network/models/brand_name_model.dart`) in `lib/features/store/data/models/update_brand_request_model.dart`
- [x] T045 [P] [US4] Create `StoreState` as `@freezed` sealed union with triads for `profile` (loading/success carrying `BrandDetailModel`/error), `categories` (loading/success carrying `List<BrandCategoryModel>`/error), and `update` (loading/success/error) in `lib/features/store/presentation/cubits/store_state.dart`
- [x] T046 [US4] Create endpoint path constants (`brandMe`, `brandById`, `brandCategories`) in `lib/features/store/data/apis/store_api.dart`
- [x] T047 [US4] Create `StoreApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `getBrandCategories(brandId)` and `updateBrand(brandId, body: UpdateBrandRequestModel)` methods (brand profile is read from BrandService) in `lib/features/store/data/apis/store_api_service.dart`
- [x] T048 [US4] Create `StoreRepoImpl` injecting `StoreApiService` and `UploadApiService`; implement `getBrandCategories(brandId)`, `updateBrand(brandId, request)`, and `uploadImage(File image)` — each returning `Either<ApiErrorHandler, T>` with `ApiErrorHandler.handle(e)` in `lib/features/store/data/repos/store_repo_impl.dart`
- [x] T049 [US4] Create `StoreCubit` with comment `// Domain layer omitted: pure pass-through — no business logic required.`; inject `StoreRepoImpl` and `BrandService`; implement `loadStoreProfile()` (reads brand from `BrandService.brand`), `loadCategories()`, `updateBrand(request)`, and `uploadLogo(File)` using `result.fold(...)` in `lib/features/store/presentation/cubits/store_cubit.dart`
- [x] T050 [US4] Register `StoreApiService` and `StoreRepoImpl` as lazySingleton; register `StoreCubit` as factory injecting `StoreRepoImpl` and `BrandService` in `lib/core/di/dependency_injection.dart`
- [x] T051 [US4] Wire `StoreProfileScreen` — add `BlocProvider<StoreCubit>`; call `loadStoreProfile()` and `loadCategories()` in `initState`; add `BlocBuilder` with `buildWhen` for profile states showing `CircularProgressIndicator` on loading, `ErrorRetryWidget` on error, then brand `name`/`imageUrl` from live data; add `BlocBuilder` for categories states showing assigned categories with `productCount`; add locale keys: `store_profile_error`, `store_categories_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/store/presentation/screens/store_profile_screen.dart`
- [x] T052 [US4] Wire `EditStoreProfileScreen` — pre-fill bilingual name/description fields from `BrandDetailModel`; wire logo upload button to `StoreCubit.uploadLogo` showing `uploadLoading` indicator; wire category assignment controls; add `BlocListener` with `listenWhen` for update states showing `AppNotifications.showSuccess/Error` (surface 422 validation errors without losing other form state); wire save button to `updateBrand`; add locale keys: `store_update_success`, `store_update_error`, `store_upload_logo_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/store/presentation/screens/edit_store_profile_screen.dart`
- [ ] T053 [US4] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 7

**Checkpoint**: Store profile view and edit (with logo upload and category management) are functional — independently testable.

---

## Phase 7: User Story 5 — Vendor Moderates Product Reviews (Priority: P2)

**Goal**: Replace static reviews screen with live brand reviews including summary, filtering by product/rating/search, and review deletion.

**Independent Test**: Open Reviews screen → verify summary shows `averageRating`, `totalReviews`, `ratingDistribution` → verify paginated review list loads → filter by `productId` → filter by `rating=1` → search by reviewer name → delete a review after confirmation → verify review is removed and `AppNotifications.showSuccess()` appears → open product review detail → verify per-product `ratingDistribution` and individual reviews are shown.

### Implementation for User Story 5

- [x] T054 [P] [US5] Create `ReviewSummaryModel` (fields: `averageRating: double`, `totalReviews: int`, `ratingDistribution: Map<String, int>`) in `lib/features/reviews/data/models/review_summary_model.dart`
- [x] T055 [P] [US5] Create `ReviewsPaginationModel` (fields: `currentPage: int`, `totalPages: int`, `totalItems: int`, `limit: int`) — distinct shape from core `PaginationModel` per ADR-004 in `lib/features/reviews/data/models/reviews_pagination_model.dart`
- [x] T056 [P] [US5] Create `ReviewUserModel`, `ReviewProductModel`, `ReviewListItemModel`, `ReviewsData`, and `ReviewsApiResponse` models in `lib/features/reviews/data/models/review_list_item_model.dart`
- [x] T057 [P] [US5] Create `ReviewsState` as `@freezed` sealed union with triads for `brandReviewsSummary` (loading/success carrying `ReviewSummaryModel`/error — emitted on first-page brand-reviews load), `productReviewsSummary` (loading/success carrying `ReviewSummaryModel`/error — emitted on first-page product-reviews load), and `delete` (loading/success/error); both brand and product reviews list pagination are handled by their respective `PagingController`s in `ReviewsCubit` — no list-level state triads are emitted for either in `lib/features/reviews/presentation/cubits/reviews_state.dart`
- [x] T058 [US5] Create endpoint path constants (`brandReviews`, `productReviews`, `deleteReview`) in `lib/features/reviews/data/apis/reviews_api.dart`
- [x] T059 [US5] Create `ReviewsApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with `getBrandReviews(brandId, {page, limit, productId, rating, search})`, `getProductReviews(productId, {page, limit})`, and `deleteReview(productId, reviewId)` methods in `lib/features/reviews/data/apis/reviews_api_service.dart`
- [x] T060 [US5] Create `ReviewsRepoImpl` injecting `ReviewsApiService`; implement `getBrandReviews`, `getProductReviews`, and `deleteReview` — each returning `Either<ApiErrorHandler, T>` with `ApiErrorHandler.handle(e)` in `lib/features/reviews/data/repos/reviews_repo_impl.dart`
- [x] T061 [US5] Create `ReviewsCubit` with comment `// Domain layer omitted: pure pass-through — no business logic required.`; inject `ReviewsRepoImpl` and `BrandService`; add `PagingController<int, ReviewListItemModel> brandReviewsPagingController` and `PagingController<int, ReviewListItemModel> productReviewsPagingController` (each with `firstPageKey: 1`); wire `loadBrandReviews({productId, rating, search})` as the page request listener for `brandReviewsPagingController` and `loadProductReviews(productId)` for `productReviewsPagingController`; use `appendPage/appendLastPage` in fold success, `.error(error)` on fold error, `.refresh()` on filter change; dispose both in `close()`; on first page (pageKey == 1) for brand reviews also emit `brandReviewsSummarySuccess` state carrying `averageRating`, `totalReviews`, `ratingDistribution` (since these come from the same API response); on first page (pageKey == 1) for product reviews also emit `productReviewsSummarySuccess` state carrying `ratingDistribution` from the product-reviews API response; implement `deleteReview(productId, reviewId)` using `result.fold(...)` in `lib/features/reviews/presentation/cubits/reviews_cubit.dart`
- [x] T062 [US5] Register `ReviewsApiService` and `ReviewsRepoImpl` as lazySingleton; register `ReviewsCubit` as lazySingleton injecting `ReviewsRepoImpl` and `BrandService` in `lib/core/di/dependency_injection.dart`
- [x] T063 [US5] Wire `ProductsReviewsScreen` — add `BlocProvider<ReviewsCubit>`; call `brandReviewsPagingController.refresh()` in `initState` to trigger initial load; add `BlocBuilder` with `buildWhen` for `brandReviewsSummary` states to render summary section (`averageRating`, `totalReviews`, `ratingDistribution`) — showing `CircularProgressIndicator` on summaryLoading, `ErrorRetryWidget` on summaryError; replace static review list with `PagedListView` connected to `ReviewsCubit.brandReviewsPagingController`; set `newPageProgressIndicatorBuilder` to `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`, `newPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `brandReviewsPagingController.retryLastFailedRequest()`, `noItemsFoundIndicatorBuilder` to empty-state text (`TextStyles.cairo16BlackMedium`, locale key: `reviews_empty`); wire `productId`/`rating`/`search` filter controls to call `brandReviewsPagingController.refresh()` after updating filter state in the cubit; add `BlocListener` with `listenWhen` for delete states showing `AppNotifications.showSuccess/Error`; add delete confirmation dialog before calling `deleteReview`; add locale keys: `reviews_empty`, `reviews_delete_success`, `reviews_delete_error`, `reviews_delete_confirm` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/reviews/presentation/screens/products_reviews_screen.dart`
- [x] T064 [US5] Wire `ProductReviewDetailScreen` — call `productReviewsPagingController.refresh()` in `initState` to trigger initial load; add `BlocBuilder` with `buildWhen` for `productReviewsSummary` states to render the per-product `ratingDistribution` section (showing `CircularProgressIndicator` on loading, `ErrorRetryWidget` on error, live distribution on success); replace static review list with `PagedListView` connected to `ReviewsCubit.productReviewsPagingController`; set `newPageProgressIndicatorBuilder` to `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`, `newPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `productReviewsPagingController.retryLastFailedRequest()`, `noItemsFoundIndicatorBuilder` to empty-state text (`TextStyles.cairo16BlackMedium`, locale key: `product_reviews_empty`), `firstPageErrorIndicatorBuilder` to `ErrorRetryWidget` calling `productReviewsPagingController.refresh()`; add locale key `product_reviews_empty` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/reviews/presentation/screens/product_review_detail_screen.dart`
- [ ] T065 [US5] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 8

**Checkpoint**: Brand reviews with summary, filtering, and deletion; and product review detail are functional — independently testable.

---

## Phase 8: User Story 6 — Vendor Handles Returns / Issues (Priority: P2)

**Goal**: Create a new vendor returns screen showing brand-scoped issues with filtering and status advancement state machine.

**Independent Test**: Open Returns screen as brand owner → verify each row shows live `ticketNumber`, `type`, `status`, `trackingId`, `customer.fullName` → filter by `status=submitted` → filter by `type=damaged_item` → open an issue detail → verify `orderItem`, `notes`, `attachmentUrls[]`, `status` are shown → advance status from `submitted` to `under_review` → verify `AppNotifications.showSuccess()` and status updates in both list and detail.

### Implementation for User Story 6

- [x] T066 [P] [US6] Create `VendorIssueCustomerRef`, `VendorIssueListItemModel` (reuse `IssueType` and `IssueStatus` enums from `constants.dart`), `VendorIssuesListData`, and `VendorIssuesListApiResponse` in `lib/features/returns/data/models/vendor_issue_list_item_model.dart`
- [x] T066b [P] [US6] Create `VendorIssueOrderItemModel` (fields: `name: String?`, `quantity: int?`, `price: double?`, `imageUrl: String?`) and `VendorIssueDetailModel` (fields: `id: String`, `ticketNumber: String`, `type: IssueType`, `status: IssueStatus`, `notes: String?`, `attachmentUrls: List<String>?`, `orderItem: VendorIssueOrderItemModel?`) and `VendorIssueDetailApiResponse` in `lib/features/returns/data/models/vendor_issue_detail_model.dart` — RESOLVED: `IssueDetailModel` reused per data-model.md note and API contract alignment (`orderItem` shape is `name/imagePath/variantDetails`, matching existing model)
- [x] T067 [US6] Add endpoint path constants `vendorBrandIssues`, `vendorIssueDetail`, and `vendorIssueUpdateStatus` to `lib/features/returns/data/apis/returns_api.dart`
- [x] T068 [US6] Extend `ReturnsApiService` with: `getBrandIssues(brandId, {page, limit, status, type})` annotated `@GET('/brands/{brandId}/issues')`; existing `getIssueDetail` and `updateIssueStatus` reused for vendor (same endpoint, same response shape) in `lib/features/returns/data/apis/returns_api_service.dart`
- [x] T069 [US6] Extend `ReturnsState` with vendor concern groups: added `issueDetailLoading`, `issueDetailSuccess(IssueDetailModel issue)`, `issueDetailError`, `updateIssueStatusLoading`, `updateIssueStatusSuccess`, and `updateIssueStatusError` factory constructors in `lib/features/returns/presentation/cubits/returns_state.dart`
- [x] T070 [US6] Extend `ReturnsCubit` to inject `BrandService` via constructor; added `vendorIssuesPagingController`, `loadVendorIssues`, `loadIssueDetail`, and `updateVendorIssueStatus` methods in `lib/features/returns/presentation/cubits/returns_cubit.dart`
- [x] T071 [US6] Created `VendorReturnsScreen` with two-panel layout (list + detail), `vendorIssuesPagingController`, filter controls, locale keys added in `lib/features/returns/presentation/screens/vendor_returns_screen.dart`
- [x] T071b [US6] Vendor issue detail panel wired inline in `VendorReturnsScreen` with `issueDetailLoading/Success/Error` states, status advance buttons, `BlocListener` for `updateIssueStatus` states with `AppNotifications`
- [x] T072 [US6] Registered `VendorReturnsScreen.routePath` in `app_router.dart` with `BlocProvider.value<ReturnsCubit>`; wired vendor sidebar to `VendorReturnsScreen.routePath`; updated DI to inject `BrandService` into `ReturnsCubit`
- [ ] T073 [US6] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 9

**Checkpoint**: Vendor returns screen (list + filtering), issue detail with live data, and status advancement state machine (submitted → under_review → resolved/rejected) are all functional — independently testable.

---

## Phase 9: User Story 7 — Vendor Edits Personal Profile (Priority: P3)

> **Scope note**: `GET /users/profile` (FR-030) and `POST /auth/change-password` (FR-032) were wired in `003-auth-admin-api-impl` and the same implementation serves vendors unchanged — no 004 tasks are required for these endpoints. Phase 9 adds only what 003 did not cover: address CRUD and avatar upload via the shared `UploadApiService`.

**Goal**: Wire the addresses section in Edit Profile screen; ensure avatar upload uses the shared `UploadApiService` from core.

**Independent Test**: Open Edit Profile as vendor → verify form is pre-filled with `fullName`, `email`, `phoneNumber`, `dob`, `gender`, `avatarUrl`, `role` → upload a new avatar → verify it appears via `UploadApiService` → update `fullName` and save → verify `AppNotifications.showSuccess()` → change password → verify success confirmation → view addresses → add a new address → set as default → delete an address → verify list updates.

### Implementation for User Story 7

- [x] T074 [P] [US7] Create `AddressModel` (fields: `id: String`, `city: String`, `street: String`, `buildingNumber: String?`, `floor: String?`, `isDefault: bool`) in `lib/features/profile/data/models/address_model.dart`
- [x] T075 [P] [US7] Create `CreateAddressRequestModel` (fields: `city: String`, `street: String`, `buildingNumber: String?`, `floor: String?`, `isDefault: bool`) in `lib/features/profile/data/models/create_address_request_model.dart`
- [x] T076 [US7] Add address endpoint path constants (`addresses`, `addressById`) to `lib/features/profile/data/apis/profile_api.dart`
- [x] T077 [US7] Extend `ProfileApiService` with `getAddresses()`, `createAddress(body)`, `updateAddress(addressId, body)`, and `deleteAddress(addressId)` methods; remove any existing upload method from `ProfileApiService` (upload now handled by shared `UploadApiService`) in `lib/features/profile/data/apis/profile_api_service.dart`
- [x] T078 [US7] Extend `ProfileRepoImpl` to inject `UploadApiService`; add `getAddresses()`, `createAddress(request)`, `updateAddress(addressId, request)`, and `deleteAddress(addressId)` methods — each returning `Either<ApiErrorHandler, T>` with `ApiErrorHandler.handle(e)` in `lib/features/profile/data/repos/profile_repo_impl.dart`; update the `ProfileRepoImpl` registration in `lib/core/di/dependency_injection.dart` to pass `getIt<UploadApiService>()` as its second constructor argument
- [x] T079 [US7] Extend `ProfileState` with address concern groups: add `addressesLoading/Success(List<AddressModel>)/Error`, `addressSaveLoading/Success/Error`, and `addressDeleteLoading/Success/Error` factory constructors to the existing `@freezed` class in `lib/features/profile/presentation/cubits/profile_state.dart`
- [x] T080 [US7] Extend `ProfileCubit` to inject `UploadApiService`; add `loadAddresses()`, `saveAddress({addressId? for update})`, and `deleteAddress(addressId)` methods using `result.fold(...)`; update avatar upload method to call `UploadApiService.uploadImage` (remove any inline upload logic); use `buildWhen`/`listenWhen` by concern in `lib/features/profile/presentation/cubits/profile_cubit.dart`
- [x] T081 [US7] Wire address section in `EditProfileScreen` — add `BlocBuilder` with `buildWhen` for addresses states showing `CircularProgressIndicator` on loading, `ErrorRetryWidget` on error, address list with `city`, `street`, `buildingNumber`, `floor`, `isDefault` on success; add add/edit/delete address action buttons; add `BlocListener` with `listenWhen` for `addressSave`/`addressDelete` states showing `AppNotifications.showSuccess/Error`; add locale keys: `profile_addresses_empty`, `profile_address_save_success`, `profile_address_save_error`, `profile_address_delete_success`, `profile_address_delete_error`, `profile_address_delete_confirm` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/profile/presentation/screens/edit_profile_screen.dart`
- [ ] T082 [US7] Run `flutter pub run build_runner build --delete-conflicting-outputs` then `flutter analyze`; fix all warnings before proceeding to Phase 10

**Checkpoint**: Profile editing with avatar upload (via shared UploadApiService) and full address CRUD is functional — independently testable.

---

## Phase 10: Polish — 003 AppDialogs → AppNotifications Migration

**Purpose**: Final phase before PR — migrate all item-level dialog feedback from the 003 branch to `AppNotifications`. Completes the cross-cutting concern required by the spec before this branch is raised.

- [x] T083 Search all files under `lib/features/` for `AppDialogs.showDialogError` and `AppDialogs.showDialogSuccess` calls; log each occurrence with file path and line number; identify which are item-level (non-screen-level) — only these require migration; `ErrorRetryWidget` usages are correct and MUST remain unchanged
- [x] T084 [P] Replace every item-level `AppDialogs.showDialogError(...)` call with `AppNotifications.showError(context, message)` inside a `BlocListener`'s `listener` callback (using `state.whenOrNull(...)`) in each affected screen from the 003 branch
- [x] T085 [P] Replace every item-level `AppDialogs.showDialogSuccess(...)` call with `AppNotifications.showSuccess(context, message)` inside a `BlocListener`'s `listener` callback (using `state.whenOrNull(...)`) in each affected screen from the 003 branch
- [ ] T086 Remove unused `AppDialogs` imports from all migrated screens; run `flutter analyze` and `flutter test`; fix any warnings or test failures; confirm zero warnings and all tests passing

**Checkpoint**: All 003 item-level feedback migrated to AppNotifications — branch is ready for PR.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately; T002, T003, T004 are parallel (T011b/BrandService placed in Phase 3 after T011)
- **Phase 2 (Foundational DI)**: Depends on T003 (UploadApiService file must exist before registering)
- **Phase 3 (US1 Dashboard)**: Depends on Phase 1 and Phase 2 — T007, T008, T009 are parallel
- **Phase 4 (US2 Orders)**: Depends on Phase 1 and Phase 2 — can start after Phase 3 T014 (BrandService registered) — T017, T018, T019 are parallel
- **Phase 5 (US3 Products)**: Depends on Phase 1 and Phase 2 — can start after Phase 3 T014 — T027–T033 are parallel
- **Phase 6 (US4 Store Profile)**: Depends on Phase 1 and Phase 2 — can start after Phase 3 T014 — T042–T045 are parallel
- **Phase 7 (US5 Reviews)**: Depends on Phase 1 and Phase 2 — can start after Phase 3 T014 — T054–T057 are parallel
- **Phase 8 (US6 Returns)**: Depends on Phase 1 and Phase 2 — can start after Phase 3 T014 — T066 and T066b are parallel
- **Phase 9 (US7 Profile)**: Depends on Phase 1 and T006 (UploadApiService registered) — T074, T075 are parallel
- **Phase 10 (Polish)**: Depends on ALL vendor user story phases being complete — T084 and T085 are parallel after T083

### User Story Dependencies

- **US1 (P1)**: Can start after Phase 2 — MVP story, no dependencies on other stories
- **US2 (P1)**: Can start after Phase 3 T014 (BrandService and VendorDashboardApiService registered)
- **US3 (P1)**: Can start after Phase 3 T014 — independent of US2
- **US4 (P2)**: Can start after Phase 3 T014 — independent of US2 and US3
- **US5 (P2)**: Can start after Phase 3 T014 — independent
- **US6 (P2)**: Can start after Phase 3 T014 — independent
- **US7 (P3)**: Can start after T006 (UploadApiService registered) — independent of all vendor stories
- **Polish**: Requires all stories complete

### Within Each User Story

- Models and state files can be created in parallel (all marked [P])
- API service depends on models (models must compile before service references them)
- Repo depends on API service
- Cubit depends on state and repo
- DI registration depends on Cubit
- Screen wiring depends on DI registration and Cubit
- build_runner must run after all files in a phase are created

---

## Parallel Execution Examples

### Phase 3 (US1 Dashboard) — Parallel Model + State Creation

```
Parallel group (different files, no cross-dependencies):
  T007: Create vendor_stats_model.dart
  T008: Create sales_chart_model.dart
  T009: Create vendor_dashboard_state.dart

Then sequential:
  T010 → T011 → T011b (BrandService) → T012 → T013 → T014 → T015 → T016
```

### Phase 5 (US3 Products) — Parallel Model + State Creation

```
Parallel group:
  T027: product_list_item_model.dart
  T028: product_variant_model.dart
  T029: product_detail_model.dart
  T030: product_stats_model.dart
  T031: create_product_request_model.dart
  T032: product_variant_request_model.dart
  T033: products_state.dart

Then sequential:
  T034 → T035 → T036 → T037 → T038 → T039 → T040 → T041
```

### Phase 10 (Polish) — Parallel Replace After Audit

```
Sequential:
  T083: Audit all AppDialogs occurrences

Then parallel:
  T084: Replace showDialogError → showError (all screens)
  T085: Replace showDialogSuccess → showSuccess (all screens)

Then sequential:
  T086: Clean imports + flutter analyze + flutter test
```

---

## Implementation Strategy

### MVP First (US1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational DI
3. Complete Phase 3: US1 (Vendor Dashboard)
4. **STOP and VALIDATE**: Log in as brand owner → confirm live stats and chart → test period switching → test error/retry flow
5. Branch delivers immediate business value — real KPI dashboard

### Incremental Delivery

1. Phases 1–2 → Foundation ready
2. Phase 3 (US1) → Live dashboard → validate → demo
3. Phases 4–5 (US2+US3) → Orders + Products → validate end-to-end order fulfillment + product lifecycle
4. Phases 6–8 (US4–US6) → Store profile + Reviews + Returns → validate store management
5. Phase 9 (US7) → Profile + Addresses → validate personal profile
6. Phase 10 → Migration cleanup → PR ready

### Parallel Team Strategy (3 developers after Phase 2)

- Developer A: US1 (Dashboard) → then US4 (Store Profile)
- Developer B: US2 (Orders) → then US5 (Reviews)
- Developer C: US3 (Products) → then US6 (Returns) → then US7 (Profile)
- All three converge on Phase 10 (Migration)

---

## Notes

- Run `build_runner` after every story phase (T016, T026, T041, T053, T065, T073, T082) — never edit `*.g.dart` or `*.freezed.dart` manually
- Run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization` after any changes to `en.json` or `ar.json`
- `BrandService.init()` is called ONLY from `VendorDashboardCubit.initVendorDashboard()` — all other vendor Cubits read `brandService.brandId` synchronously
- `BrandService.dispose()` must be called on logout to clear the session cache
- `UserRole.brandOwner` is the sole vendor identity — `UserRole.vendor` is forbidden
- Phase 10 audit (T083) targets ONLY item-level `AppDialogs` calls — `ErrorRetryWidget` usages in 003 are correct and must not be changed

---

## Phase 11: User Story 8 — Admin Creates Vendor Account and Brand (Priority: P1) 🎯

**Goal**: Wire the currently no-op vendor form submit to a two-step sequential flow: `POST /admin/brand-owners` then `POST /brands`. Add "Basic Vendor Information" section to the top of the vendor form. Handle partial failure with a "Retry Brand Creation" action button.

**Independent Test**: Fill all vendor + brand fields on AddNewUserScreen (Vendor type) → tap "Create Vendor User" → verify AppNotifications.showSuccess() → vendor appears in Users list. Repeat with simulated `POST /brands` failure → verify "Retry Brand Creation" button appears → tapping it retries brand creation only, not vendor creation.

### Implementation for User Story 8

- [x] T087 [P] [US8] Add `createVendorWithBrandLoading`, `createVendorWithBrandSuccess`, `createVendorError({required String message})`, and `createBrandError({required String message})` factory constructors to the `UsersState` `@freezed` sealed union in `lib/features/users/presentation/cubits/users_state.dart`
- [x] T088 [P] [US8] Create `VendorCreateRequestModel` (fields: `fullName: String`, `email: String`, `password: String`, `confirmPassword: String`, `phoneNumber: String`, `gender: UserGender`, `dob: String` — ISO date string e.g. `"1990-01-15"`) and `CreateBrandOwnerResponseModel` (fields: `id: String`, `fullName: String`, `email: String`) and `CreateBrandOwnerApiResponse` (fields: `success: bool`, `data: CreateBrandOwnerResponseModel`) in `lib/features/users/data/models/vendor_create_request_model.dart`; annotate all three with `@JsonSerializable()`
- [x] T089 [P] [US8] Create `BrandCreateRequestModel` (fields: `name: BrandName`, `description: BrandName?`, `logoUrl: String?`, `categoryIds: List<String>`) annotated `@JsonSerializable()` in `lib/features/users/data/models/brand_create_request_model.dart`; import `BrandName` and `BrandNameLocale` from `lib/core/network/models/brand_name_model.dart`; the `name` field is populated with English-only locale at build time: `BrandName(en: BrandNameLocale(name: storeName), ar: BrandNameLocale(name: ''))` — Arabic is intentionally omitted at creation per spec
- [x] T090 [US8] Add `@POST('/admin/brand-owners') Future<CreateBrandOwnerApiResponse> createBrandOwner(@Body() VendorCreateRequestModel body)` and `@POST('/brands') Future<dynamic> createBrand(@Body() BrandCreateRequestModel body)` to `AdminApiService` in `lib/features/admin/data/apis/admin_api_service.dart` — build_runner is run at T095 (phase-end checkpoint), not inline here
- [x] T091 [US8] Inject `UploadApiService` as a constructor parameter into `UsersRepoImpl` (`UsersRepoImpl(this._adminApiService, this._uploadService, ...existing deps)`); add three methods: `Future<Either<ApiErrorHandler, CreateBrandOwnerResponseModel>> createBrandOwner(VendorCreateRequestModel body)`, `Future<Either<ApiErrorHandler, void>> createBrand(BrandCreateRequestModel body)`, and `Future<Either<ApiErrorHandler, String>> uploadLogoImage(File image)` (calls `_uploadService.uploadImage(image)` and returns `data.url` on success); update the `UsersRepoImpl` registration in `lib/core/di/dependency_injection.dart` to pass `getIt<UploadApiService>()` as the upload argument; each method catches with `ApiErrorHandler.handle(e)` and returns `Left(result)` — no Failure wrapper
- [x] T092 [US8] Create `AddNewUserVendorInfoSection` StatelessWidget (fields: `fullNameController`, `emailController`, `phoneController`, `selectedGender`, `onGenderChanged`, `dobController` — date picker field, same pattern as customer form's DOB field) in `lib/features/users/presentation/widgets/add_new_user_vendor_info_section.dart`; field layout MUST mirror the customer "Basic Information" section: `AddNewUserFormField` for fullName and phone, email+phone on the same row, gender dropdown matching the customer form's gender field component, DOB date-picker field — copy the exact row/column arrangement from `_buildCustomerForm`'s Basic Information section; update the cosmetic `AddNewUserStepperRow` in `add_new_user_screen.dart` to include `'VENDOR INFO'` as step index 0, shifting the **five** existing vendor step labels to indices 1–5 (the current steps are: `['visual identity', 'Basic Store Information', 'Contact & Location', 'Store sections', 'SECURITY']`; the updated array becomes `['VENDOR INFO', 'visual identity', 'Basic Store Information', 'Contact & Location', 'Store sections', 'SECURITY']`)
- [x] T093 [US8] Extend `UsersCubit` with: private fields `String? _createdVendorId` and `BrandCreateRequestModel? _pendingBrandRequest`; method `createVendorWithBrand({required VendorCreateRequestModel vendorRequest, required BrandCreateRequestModel brandRequest, File? logoFile})` — sequential flow: (1) emit `createVendorWithBrandLoading`; (2) call `_repo.createBrandOwner(vendorRequest)` via `result.fold`: on Left emit `createVendorError(message)` and return; on Right store `_createdVendorId = data.id`; (3) **if `logoFile != null`**, call `_repo.uploadLogoImage(logoFile)` via fold: on Right update `_pendingBrandRequest = BrandCreateRequestModel(name: brandRequest.name, description: brandRequest.description, logoUrl: uploadedUrl, categoryIds: brandRequest.categoryIds)`, on Left silently proceed without logo (logo upload failure does NOT abort brand creation — admin can add logo later via store profile edit); (4) call `_repo.createBrand(_pendingBrandRequest ?? brandRequest)` via fold: on Left emit `createBrandError(message)`, on Right emit `createVendorWithBrandSuccess`; method `retryBrandCreation()` — emits `createVendorWithBrandLoading` then calls `_repo.createBrand(_pendingBrandRequest!)` via fold: on Left emits `createBrandError(message)`, on Right emits `createVendorWithBrandSuccess`; use `result.fold(...)` throughout — bare `try/catch` is forbidden in `lib/features/users/presentation/cubits/users_cubit.dart`
- [x] T094 [US8] **First**, update the `app_router.dart` entry for `AddNewUserScreen.routePath` to `builder: (context, state) => BlocProvider.value(value: getIt<UsersCubit>(), child: const AddNewUserScreen())` — without this `context.read<UsersCubit>()` and `BlocListener` throw at runtime since `AddNewUserScreen` is currently provided with no BlocProvider in `lib/core/routing/app_router.dart`; **then** wire `AddNewUserScreen._buildVendorForm()` — insert `AddNewUserVendorInfoSection` as the first section before the existing Visual Identity section; declare `TextEditingController`s for vendor personal fields (`_vendorFullNameController`, `_vendorEmailController`, `_vendorPhoneController`, `_vendorDobController`) and `UserGender? _vendorGender` and `File? _selectedLogoFile` as StatefulWidget state; wire the existing logo picker in the Visual Identity section to set `_selectedLogoFile` (an `onLogoSelected(File)` callback or equivalent); update `_onVendorSubmit()` to validate all sections then build `VendorCreateRequestModel` and `BrandCreateRequestModel` from controllers (pass `logoFile: _selectedLogoFile` to `createVendorWithBrand`) and call `context.read<UsersCubit>().createVendorWithBrand(vendorRequest: ..., brandRequest: ..., logoFile: _selectedLogoFile)`; add `BlocListener` with `listenWhen: (prev, curr) => curr.maybeWhen(createVendorWithBrandSuccess: () => true, createVendorError: (_) => true, createBrandError: (_) => true, orElse: () => false)`: on `createVendorWithBrandSuccess` call `AppNotifications.showSuccess(context, LocaleKeys.add_user_create_success.tr())` then `context.go(UsersManagementScreen.routePath)`; on `createVendorError` call `AppNotifications.showError(context, message)`; on `createBrandError` call `AppNotifications.showError(context, message)` and show a persistent "Retry Brand Creation" `AppTextButton` (set `_showBrandRetry = true` in `setState`) whose `onPressed` calls `context.read<UsersCubit>().retryBrandCreation()`; wrap the submit button with `BlocBuilder` showing `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` on `createVendorWithBrandLoading`; add locale keys `add_user_vendor_info_title`, `add_user_create_success`, `add_user_vendor_error`, `add_user_brand_error`, `add_user_brand_retry` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/users/presentation/screens/add_new_user_screen.dart`
- [ ] T095 [US8] Run `flutter pub run build_runner build --delete-conflicting-outputs`; run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization`; run `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`; then `flutter analyze`; fix all warnings before proceeding to Phase 12

**Checkpoint**: Admin can fill in vendor personal info + brand info and submit in one form → vendor account and brand are created sequentially → partial failure shows retry button → success navigates to users list.

---

## Phase 12: User Story 9 — Product Action Wiring in VendorProductsTable (Priority: P1)

**Goal**: Fix the three broken product actions in `VendorProductsTable`: View/Edit navigate to `/admin/edit-product` with no product ID (blank screen); Delete has `onTap: null` (no-op).

**Independent Test**: Open VendorDetailsScreen for a vendor with at least two products → tap "Edit" on product row → verify AddEditProductScreen opens with all form fields pre-filled with that product's data → navigate back → tap "Delete" on a different product row → confirm dialog → verify product row disappears from table and AppNotifications.showSuccess() appears → tap "View" on another row → verify pre-filled read-only view.

### Implementation for User Story 9

- [x] T096 [US9] ~~Pre-implemented~~: `app_router.dart` already reads `state.extra as String?` and passes `productId: state.extra as String?` to `AddEditProductScreen` — verified at `lib/core/routing/app_router.dart:185-188`. No code change required. Verify visually before proceeding to T099.
- [x] T097 [P] [US9] Add `vendorProductDeleteLoading`, `vendorProductDeleteSuccess`, and `vendorProductDeleteError({required String message})` factory constructors to the `UsersState` `@freezed` sealed union in `lib/features/users/presentation/cubits/users_state.dart`
- [x] T098 [US9] Add `@DELETE('/products/{productId}') Future<void> deleteProduct(@Path() String productId)` to `AdminApiService` in `lib/features/admin/data/apis/admin_api_service.dart`; run `flutter pub run build_runner build --delete-conflicting-outputs` to regenerate the `.g.dart` file; add `Future<Either<ApiErrorHandler, void>> deleteVendorProduct(String productId)` to `UsersRepoImpl` in `lib/features/users/data/repos/users_repo_impl.dart` calling `_adminApiService.deleteProduct(productId)` with `ApiErrorHandler.handle(e)` in catch; add a private `List<VendorProductModel> _vendorProducts = []` field to `UsersCubit`; update `loadVendorProducts()` (or wherever `vendorProductsSuccess` is emitted) to also set `_vendorProducts = products`; add `deleteVendorProduct(String productId)` to `UsersCubit` in `lib/features/users/presentation/cubits/users_cubit.dart` using `result.fold()`: on Left emit `vendorProductDeleteError(message)`; on Right remove the deleted id from `_vendorProducts` and emit `vendorProductDeleteSuccess` followed immediately by `vendorProductsSuccess(_vendorProducts)` — using a maintained list avoids reading from the last emitted state (which may not be `vendorProductsSuccess` in a multi-concern Cubit)
- [x] T099 [US9] Update `VendorProductsTable` in `lib/features/users/presentation/widgets/vendor_products_table.dart` — replace both `context.go('/admin/edit-product')` calls (View and Edit actions) with `context.go(adminEditProductPath, extra: product.id)`; replace `onTap: null` (Delete action) with a tap handler that shows a confirmation dialog (reuse the existing project dialog/confirmation pattern — check how delete confirmation is done in other admin screens e.g. `ManageProductsScreen` and use the same pattern); on confirmation call `context.read<UsersCubit>().deleteVendorProduct(product.id)`; add `BlocListener` with `listenWhen` for `vendorProductDelete` states — on `vendorProductDeleteSuccess` call `AppNotifications.showSuccess(context, LocaleKeys.vendor_product_delete_success.tr())`; on `vendorProductDeleteError` call `AppNotifications.showError(context, message)`; add locale keys `vendor_product_delete_confirm`, `vendor_product_delete_success`, `vendor_product_delete_error` to `assets/langs/en.json` and `assets/langs/ar.json`
- [ ] T100 [US9] Run `flutter pub run build_runner build --delete-conflicting-outputs`; run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization`; run `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`; then `flutter analyze`; fix all warnings before proceeding to Phase 13

**Checkpoint**: Every View/Edit tap on a product row in VendorProductsTable opens AddEditProductScreen with that product's data pre-filled. Delete shows a confirmation dialog and removes the row on success.

---

## Phase 13: User Story 10 — Admin Categories Management (Priority: P2)

**Goal**: New "Categories" screen in the admin sidebar. Lists all categories (main + sub) from `GET /api/v1/categories` using infinite-scroll pagination. Partitions the flat list into main categories (level == 0) and sub-categories (level > 0, grouped by parentId) client-side. CRUD operations stubbed pending backend confirmation.

**Independent Test**: Open /admin/categories → verify main categories list loads with names in active locale and slugs → click to expand a main category → verify sub-categories appear in accordion → tap "Add Main Category" → verify form panel appears → fill in English name → submit → verify stub response is shown (no crash, TODO message).

### Implementation for User Story 10

- [x] T101 [P] [US10] **Before promoting**, add `description: String?` to `CategoryLocaleContent` in `lib/features/store/data/models/brand_category_model.dart` — the confirmed `GET /categories` response returns `{ "name": "...", "description": "..." }` per the API contract, but the existing model only has `name: String?`; this field is also required by `CreateCategoryRequestModel` (T103) for bilingual description per FR-044; then promote the updated `CategoryLocaleContent` and `CategoryContent` to a new file `lib/core/network/models/category_content_model.dart`; update `lib/features/store/data/models/brand_category_model.dart` to import both types from `lib/core/network/models/category_content_model.dart` and remove the local definitions; run `flutter pub run build_runner build --delete-conflicting-outputs` to verify no regressions in generated files
- [x] T102 [P] [US10] Create `CategoryModel` (fields: `id: String`, `slug: String`, `content: CategoryContent`, `level: int`, `parentId: String?`) and `CategoriesListData` (fields: `categories: List<CategoryModel>`, `pagination: PaginationModel`) and `CategoriesListApiResponse` (fields: `success: bool`, `data: CategoriesListData`) in `lib/features/categories/data/models/category_model.dart`; annotate all with `@JsonSerializable()`; import `CategoryContent` from `lib/core/network/models/category_content_model.dart` and `PaginationModel` from `lib/core/network/models/pagination_model.dart`
- [x] T103 [P] [US10] Create `CreateCategoryRequestModel` (fields: `content: CategoryContent`, `slug: String`, `parentId: String?`) and `UpdateCategoryRequestModel` (fields: `content: CategoryContent?`, `slug: String?`) in `lib/features/categories/data/models/category_request_model.dart`; annotate both with `@JsonSerializable()`; import `CategoryContent` from core
- [x] T104 [P] [US10] Create `CategoriesState` as `@freezed` sealed union with: `initial`; create triad `createLoading / createSuccess / createError({required String message})`; update triad `updateLoading / updateSuccess / updateError({required String message})`; delete triad `deleteLoading / deleteSuccess / deleteError({required String message})` in `lib/features/categories/presentation/cubits/categories_state.dart` — fetch states are intentionally omitted: `CategoriesCubit.categoriesPagingController` routes list loading/error/success directly to `PagedSliverList` builder callbacks (`newPageProgressIndicatorBuilder`, `firstPageErrorIndicatorBuilder`, etc.) without emitting Bloc states; only CRUD operations require `BlocListener` handling
- [x] T105 [US10] Create endpoint constants `const String categoriesListPath = '/categories'` and `const String adminCategoriesPath = '/admin/categories'` in `lib/features/categories/data/apis/categories_api.dart`; create `CategoriesApiService` annotated `@RestApi(baseUrl: ApiConstants.baseUrl)` with: `@GET('/categories') Future<CategoriesListApiResponse> getCategories({@Query('page') int? page, @Query('limit') int? limit})`; stub CRUD methods with declared signatures but `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints` comment in their body: `@POST('/admin/categories') Future<void> createCategory(@Body() CreateCategoryRequestModel body)`, `@PUT('/admin/categories/{categoryId}') Future<void> updateCategory(@Path() String categoryId, @Body() UpdateCategoryRequestModel body)`, `@DELETE('/admin/categories/{categoryId}') Future<void> deleteCategory(@Path() String categoryId)` in `lib/features/categories/data/apis/categories_api_service.dart`
- [x] T106 [US10] Create `CategoriesRepoImpl` injecting `CategoriesApiService`; implement `Future<Either<ApiErrorHandler, CategoriesListData>> fetchCategories({int? page, int? limit})` calling `_service.getCategories(page: page, limit: limit)` with `ApiErrorHandler.handle(e)` in catch block; stub `createCategory`, `updateCategory`, `deleteCategory` methods with `// TODO(#categories-crud): awaiting backend confirmation` in their body — each returns `Left(ApiErrorHandler.handle(UnimplementedError()))` for now in `lib/features/categories/data/repos/categories_repo_impl.dart`
- [x] T107 [US10] Create `CategoriesCubit` with comment `// Domain layer omitted: pure pass-through — no business logic required.`; inject `CategoriesRepoImpl`; own `PagingController<int, CategoryModel> categoriesPagingController` with `firstPageKey: 1`; in constructor add page request listener `_fetchPage`; implement `_fetchPage(int pageKey)` calling `_repo.fetchCategories(page: pageKey, limit: 20)` via `result.fold`: on Left call `categoriesPagingController.error(error)`, on Right call `categoriesPagingController.appendPage(data.categories, nextPageKey)` / `appendLastPage` when `data.pagination.page >= data.pagination.totalPages`; expose `Map<String, List<CategoryModel>> get subCategoriesByParentId` computed getter that groups the paging items by `parentId` (for accordion UI); CRUD methods `createCategory(CreateCategoryRequestModel body)`, `updateCategory(String id, UpdateCategoryRequestModel body)`, `deleteCategory(String id)` each use `result.fold()` wrapping the stub repo call: on Left emit error state, on Right emit success state; dispose `categoriesPagingController` in `close()` in `lib/features/categories/presentation/cubits/categories_cubit.dart`
- [x] T108 [US10] Register in `lib/core/di/dependency_injection.dart`: `getIt.registerLazySingleton<CategoriesApiService>(() => CategoriesApiService(dio))`; `getIt.registerLazySingleton<CategoriesRepoImpl>(() => CategoriesRepoImpl(getIt<CategoriesApiService>()))`; `getIt.registerLazySingleton<CategoriesCubit>(() => CategoriesCubit(getIt<CategoriesRepoImpl>()))` — lazySingleton matches `ReviewsCubit` precedent; paired with `BlocProvider.value` in T109 so `close()` is NOT called on route pop (correct for a session-scoped singleton whose `PagingController` must not be disposed mid-session)
- [x] T109 [US10] Create `CategoriesManagementScreen` with `static const String routePath = '/admin/categories'`; provide `CategoriesCubit` via `BlocProvider.value(value: getIt<CategoriesCubit>(), child: ...)`; call `categoriesPagingController.refresh()` in `initState`; render a `CustomScrollView` with: (a) a `SliverToBoxAdapter` header row containing the screen title (`TextStyles` heading style, locale key: `admin_categories_title`) and an "Add Main Category" `AppTextButton` whose `onPressed` calls `context.read<CategoriesCubit>().createCategory(...)` after showing an inline bilingual form panel; (b) a `PagedSliverList` connected to `CategoriesCubit.categoriesPagingController` — each item is an `ExpansionTile` for a main category (`level == 0`) showing the name in active locale (`Localizations.localeOf(context).languageCode == 'ar' ? item.content.ar.name ?? item.content.en.name : item.content.en.name`), the `slug`, Edit `AppTextButton`, and Delete `AppTextButton`; sub-categories (from `CategoriesCubit.subCategoriesByParentId[item.id] ?? []`) are rendered as `ListTile`s inside the `ExpansionTile.children` with their own Edit/Delete actions and an "Add Sub-Category" `AppTextButton`; all CRUD buttons call the corresponding Cubit method after showing an inline `AppTextFormField`-based form (bilingual name + slug fields, parentId set automatically for sub-categories); `newPageProgressIndicatorBuilder`: `Center(child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor))`; `noItemsFoundIndicatorBuilder`: centered text using `TextStyles.cairo16BlackMedium`, locale key `admin_categories_empty`; `firstPageErrorIndicatorBuilder`: `ErrorRetryWidget` calling `categoriesPagingController.refresh()`; add `BlocListener` with `listenWhen` for all CRUD states — on success call `AppNotifications.showSuccess()` and `categoriesPagingController.refresh()`; on error call `AppNotifications.showError()`; add locale keys `admin_categories_title`, `admin_categories_empty`, `admin_categories_add_main`, `admin_categories_add_sub`, `admin_categories_create_success`, `admin_categories_create_error`, `admin_categories_update_success`, `admin_categories_update_error`, `admin_categories_delete_confirm`, `admin_categories_delete_success`, `admin_categories_delete_error` to `assets/langs/en.json` and `assets/langs/ar.json` in `lib/features/categories/presentation/screens/categories_management_screen.dart`
- [x] T110 [US10] Add `GoRoute(path: CategoriesManagementScreen.routePath, builder: (_, __) => const CategoriesManagementScreen())` inside the admin `ShellRoute` children list in `lib/core/routing/app_router.dart`; add `SidebarItem(icon: FontAwesomeIcons.layerGroup, label: 'Categories', routePath: CategoriesManagementScreen.routePath)` to `AdminSidebar.items` list between the "Process Returns" and "System Settings" items in `lib/features/admin/presentation/widgets/admin_sidebar.dart`; verify the `isActive` check in the `items.map()` builder (e.g., `activeRoute == item.routePath`) correctly highlights the new item
- [ ] T111 [US10] Run `flutter pub run build_runner build --delete-conflicting-outputs`; run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization`; run `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization`; then `flutter analyze`; fix all warnings — branch is now ready for final PR review

**Checkpoint**: Admin can navigate to /admin/categories from the sidebar, view the full category hierarchy (main + sub-categories), and use stubbed CRUD forms — screen is complete and reviewable without broken navigation or blank screens.

---

## Updated Dependencies & Execution Order (Phases 11–13)

- **Phase 11 (US8)**: Start immediately — T087, T088, T089 are parallel; T090 depends on T088; T091 depends on T090; T092 is parallel with T091; T093 depends on T091; T094 depends on T092 and T093; T095 is final
- **Phase 12 (US9)**: Start in parallel with Phase 11 — T096 (pre-done, verify only) and T097 are parallel; T098 depends on T097; T099 depends on T096 and T098; T100 is final — ⚠️ **`users_state.dart` merge conflict risk**: T087 (Phase 11) and T097 (Phase 12) both modify the same file; complete and commit T087 before starting T097 to avoid conflicts
- **Phase 13 (US10)**: Start in parallel with Phases 11 and 12 — T101, T102, T103, T104 are parallel; T105 depends on T101 and T102 and T103; T106 depends on T105; T107 depends on T104 and T106; T108 depends on T107; T109 depends on T108; T110 depends on T109; T111 is final

## Updated Notes

- Run `build_runner` after T090 (AdminApiService changes), T098 (AdminApiService delete method), T101 (brand_category_model import changes), T105 (CategoriesApiService), and at checkpoints T095, T100, T111
- Run localization generation after T094, T099, T109 (when locale keys are added to en.json/ar.json)
- `UserRole.brandOwner` is the sole vendor identity — `UserRole.vendor` is forbidden in all new code
- Category CRUD stubs MUST include `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints` — not silent no-ops; the comment text must be exact so it can be grepped when backend confirms
- T096 is pre-implemented: `AddEditProductScreen` uses `productId: String?` and `app_router.dart:185-188` already passes `state.extra as String?` — no change needed; verified during `/speckit.analyze` pre-flight
- `AdminApiService.deleteProduct` (T098) uses the same `DELETE /products/:productId` endpoint as `ProductsApiService.deleteProduct` — both are valid since admin has `brand_owner | admin` permission per spec assumptions; no deduplication needed as the two services serve different callers
