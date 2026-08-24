# Tasks: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Input**: Design documents from `specs/001-integrate-apis/`  
**Prerequisites**: plan.md ✅ spec.md ✅ research.md ✅ data-model.md ✅ contracts/ ✅ quickstart.md ✅

**Tests**: Unit, Widget, and Integration tests MUST be authored in compliance with Principle IV. Added in Phase 11.

**Organization**: Grouped by user story to enable independent implementation and testing. Stories ordered by priority (P1 → P2 → P3).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (separate files, no in-flight dependency)
- **[Story]**: Which user story this task belongs to
- All paths are relative to `lib/` unless otherwise noted

---

## Phase 1: Setup

**Purpose**: Prepare locale files for all new user-facing strings across all 5 features.

- [x] T001 Add all new locale keys (notifications, favorites, reviews, order_issues, help_center, common) to `assets/langs/en.json` and `assets/langs/ar.json` per `specs/001-integrate-apis/quickstart.md` strings table

---

## Phase 3: User Story 1 — View Notifications (Priority: P1) 🎯 MVP

**Goal**: Replace hardcoded notification cards with live server data. Automatically mark all as read on screen open.

**Independent Test**: Launch app → open Notifications screen → real notifications appear in "Followed Brands" and "System Updates" sections; opening the screen a second time shows all cards with "Read" badge.

### Implementation

- [x] T002 [P] [US1] Create `features/notifications/data/apis/notifications_api_constants.dart` with endpoint constants for all 5 notification endpoints
- [x] T003 [P] [US1] Create `features/notifications/data/apis/notifications_api_service.dart` — `@RestApi` abstract class with `getNotifications()`, `markNotificationRead()`, `markAllNotificationsRead()`, `getNotificationSettings()`, `updateNotificationSettings()` methods
- [x] T004 [P] [US1] Create `features/notifications/data/models/notification_cta_model.dart` — `@JsonSerializable` with `label`, `targetType`, `targetId?` fields
- [x] T005 [P] [US1] Create `features/notifications/data/models/notification_model.dart` — `@JsonSerializable` with `id`, `badge`, `title`, `body`, `cta?`, `imageUrl?`, `isRead`, `createdAt` fields
- [x] T006 [P] [US1] Create `features/notifications/data/models/notification_section_model.dart` — `@JsonSerializable` with `type`, `label`, `unreadCount`, `notifications` fields
- [x] T007 [P] [US1] Create `features/notifications/data/models/notifications_response_model.dart` — wraps `NotificationsDataModel` (with `totalUnreadCount` + `sections` list) inside `success` envelope
- [x] T008 [US1] Create `features/notifications/domain/repos/notifications_repo.dart` — abstract class with `getNotifications()` and `markAllNotificationsRead()` signatures returning `Either<ApiErrorModel, T>`
- [x] T009 [US1] Create `features/notifications/data/repos/notifications_repo_impl.dart` — implements `NotificationsRepo`; wraps `NotificationsApiService` calls in try/catch → `Right`/`Left(ApiErrorHandler.handle(e))`
- [x] T010 [P] [US1] Create `features/notifications/domain/usecases/get_notifications_usecase.dart` — calls `repo.getNotifications()`; returns `Either<ApiErrorModel, NotificationsResponseModel>`
- [x] T011 [P] [US1] Create `features/notifications/domain/usecases/mark_all_as_read_usecase.dart` — calls `repo.markAllNotificationsRead()`; fire-and-forget (returns `Either<ApiErrorModel, void>`)
- [x] T012 [US1] Create `features/notifications/presentation/cubits/notifications_state.dart` — `@freezed` sealed union with `initial`, `notificationsLoading`, `notificationsSuccess(NotificationsResponseModel data)`, `notificationsError(String message)`, `markAllReadLoading`, `markAllReadSuccess`, `markAllReadError(String message)` variants (add settings variants in US2)
- [x] T013 [US1] Create `features/notifications/presentation/cubits/notifications_cubit.dart` — `NotificationsCubit extends Cubit<NotificationsState>`; `loadNotifications()` emits loading → calls `GetNotificationsUsecase` → success/error, then fires `MarkAllAsReadUsecase` as fire-and-forget; override `close()`
- [x] T014 [US1] Modify `features/notifications/presentation/screens/notifications_screen.dart` — implement `AutoRouteWrapper` with `BlocProvider<NotificationsCubit>`; replace hardcoded `NotificationCard` list with `BlocBuilder` that renders loading (`CircularProgressIndicator`), error (reuse `ErrorRetryWidget` from `core/widgets/`), and success states (two `Column` sections from `NotificationsResponseModel.data.sections`); call `loadNotifications()` in `initState` or `wrappedRoute`. Ensure CTA taps navigate to the correct `targetType` explicitly.
- [x] T015 [US1] Register notifications DI in `core/di/dependency_injection.dart` — `NotificationsApiService` (lazySingleton), `NotificationsRepo` as `NotificationsRepoImpl` (lazySingleton), `GetNotificationsUsecase` (lazySingleton), `MarkAllAsReadUsecase` (lazySingleton), `NotificationsCubit` (factory)

**Checkpoint**: Notifications screen shows live data; all cards marked as read on reopen.

---

## Phase 4: User Story 7 — Report Order Issues (Priority: P1)

**Goal**: Wire all 5 order issue screens to submit real issue reports; add order validation for wrong-item and damaged-item screens.

**Independent Test**: Help Center → Missing Item → fill form → submit → success message shown. Help Center → Wrong Item → enter valid order number → brand name auto-fills → fill form → submit → confirmed. Enter invalid order number → error shown.

### Implementation

- [x] T016 [P] [US7] Create `features/help_center/data/apis/order_issues_api_constants.dart` — constants for `getOrderDetails`, `uploadImage`, `getOrderIssues`, `reportMissingItem`, `reportWrongItem`, `cancelOrder`, `reportLateOrder`, `reportDamagedItem`
- [x] T017 [P] [US7] Create `features/help_center/data/apis/order_issues_api_service.dart` — `@RestApi` abstract class with `validateOrder()`, `@Multipart @POST uploadImage(@Part File)`, `reportMissingItem()`, `reportWrongItem()`, `cancelOrder()`, `reportLateOrder()`, `reportDamagedItem()` methods
- [x] T018 [P] [US7] Create `features/help_center/data/models/order_validation_response_model.dart` — `@JsonSerializable` response with `success`, `data.order` containing `id`, `brand.id`, `brand.name`, and `items: List<OrderValidationItemModel>`; also create `OrderValidationItemModel` with `productId` and `productName` fields in the same file — items are needed to resolve productId for the damaged item report
- [x] T019 [P] [US7] Create `features/help_center/data/models/image_upload_response_model.dart` — `@JsonSerializable` with `success`, `data.imageUrl`
- [x] T020 [P] [US7] Create `features/help_center/data/models/order_issue_model.dart` — `@JsonSerializable` with `id`, `type`, `status`, `createdAt`
- [x] T021 [P] [US7] Create `features/help_center/data/models/order_issue_response_model.dart` — `@JsonSerializable` with `success`, `data.issue`
- [x] T022 [P] [US7] Create `features/help_center/data/models/missing_item_request_model.dart` — `@JsonSerializable` (toJson) with `missingItemName`, `brandName`, `imageUrl?`, `notes?`
- [x] T023 [P] [US7] Create `features/help_center/data/models/wrong_item_request_model.dart` — `@JsonSerializable` (toJson) with `brandId`, `photoUrls`, `resolution`
- [x] T024 [P] [US7] Create `features/help_center/data/models/damaged_item_request_model.dart` — `@JsonSerializable` (toJson) with `brandId` (from order validation), `productId` (resolved from matched order item — see T042), `photoUrls`, `notes?`
- [x] T025 [P] [US7] Create `features/help_center/data/models/late_order_request_model.dart` — `@JsonSerializable` (toJson) with `notes?`
- [x] T026 [P] [US7] Create `features/help_center/data/models/cancel_order_request_model.dart` — `@JsonSerializable` (toJson) with `reason`, `comments?`; add `CancelOrderReasons` constants explicitly to `lib/core/helpers/constants.dart`
- [x] T027 [P] [US7] Create `features/help_center/data/models/cancel_order_response_model.dart` — `@JsonSerializable` with `success`, `data.order` containing `id`, `status`, `message`
- [x] T028 [US7] Create `features/help_center/domain/repos/order_issues_repo.dart` — abstract class with signatures for `validateOrder`, `uploadImage`, `reportMissingItem`, `reportWrongItem`, `cancelOrder`, `reportLateOrder`, `reportDamagedItem`
- [x] T029 [US7] Create `features/help_center/data/repos/order_issues_repo_impl.dart` — implements `OrderIssuesRepo`; wraps all API service calls in try/catch → Either
- [x] T030 [P] [US7] Create `features/help_center/domain/usecases/validate_order_usecase.dart`
- [x] T031 [P] [US7] Create `features/help_center/domain/usecases/upload_image_usecase.dart`
- [x] T032 [P] [US7] Create `features/help_center/domain/usecases/report_missing_item_usecase.dart`
- [x] T033 [P] [US7] Create `features/help_center/domain/usecases/report_wrong_item_usecase.dart`
- [x] T034 [P] [US7] Create `features/help_center/domain/usecases/report_damaged_item_usecase.dart`
- [x] T035 [P] [US7] Create `features/help_center/domain/usecases/report_late_order_usecase.dart`
- [x] T036 [P] [US7] Create `features/help_center/domain/usecases/cancel_order_usecase.dart`
- [x] T037 [US7] Extend `features/help_center/presentation/cubits/help_center_state.dart` — `@freezed` with `initial` (if new), `orderValidationLoading`, `orderValidationSuccess(OrderValidationModel order)`, `orderValidationError(String message)`, `imageUploadLoading`, `imageUploadSuccess(String imageUrl)`, `imageUploadError(String message)`, `issueSubmitting`, `issueSubmitSuccess(OrderIssueModel issue)`, `issueSubmitError(String message)`, `cancelSubmitting`, `cancelSubmitSuccess(CancelledOrderModel order)`, `cancelSubmitError(String message)` concern variants
- [x] T038 [US7] Extend `features/help_center/presentation/cubits/help_center_cubit.dart` — manages internal `List<String> _uploadedImageUrls`; methods: `validateOrder(orderId)`, `uploadImage(File file)`, `reportMissingItem(orderId, body)`, `reportWrongItem(orderId, body)`, `reportDamagedItem(orderId, body)`, `reportLateOrder(orderId, body)`, `cancelOrder(orderId, body)`; override `close()`
- [x] T039 [US7] Modify `features/help_center/presentation/widgets/photo_upload_box.dart` — add `onImagePicked(File file)` callback parameter so screens can trigger `HelpCenterCubit.uploadImage()` from the widget; show upload-in-progress indicator when `state is HelpCenterImageUploadLoading`
- [x] T040 [US7] Modify `features/help_center/presentation/screens/item_missing_screen.dart` — implement `AutoRouteWrapper` + `BlocProvider<HelpCenterCubit>`; add `TextEditingController`s for order number, item name, notes; auto-validate order via `cubit.validateOrder()` on `onEditingComplete`; `BlocBuilder` on `orderValidationSuccess` to populate brand name (read-only); connect `PhotoUploadBox` to `cubit.uploadImage`; submit calls `cubit.reportMissingItem`; `BlocListener` for success/error
- [x] T041 [US7] Modify `features/help_center/presentation/screens/wrong_item_received_screen.dart` — add `TextEditingController` for order number; auto-validate order via `cubit.validateOrder()` on `onEditingComplete`; `BlocBuilder` on `orderValidationSuccess` to populate brand name (read-only); connect photos and resolution toggle; submit calls `cubit.reportWrongItem`; `BlocListener` for success/error
- [x] T042 [US7] Modify `features/help_center/presentation/screens/damaged_item_screen.dart` — same order validation pattern (order number field → `cubit.validateOrder()`); on `orderValidationSuccess`: brand name auto-fills read-only AND the product name field becomes an editable `TextFormField` pre-populated with the matched item names from `order.items` (user types/confirms the product name; cubit matches to resolve `productId` before submission); connect photos; submit calls `cubit.reportDamagedItem`; `BlocListener` for success/error
- [x] T043 [US7] Modify `features/help_center/presentation/screens/cancel_order_screen.dart` — implement `AutoRouteWrapper` + `BlocProvider<HelpCenterCubit>`; add `TextEditingController` for order number and comments; auto-validate order via `cubit.validateOrder()` on `onEditingComplete` (verifies cancellation status directly through retrieved details); reason dropdown with `CancelOrderReasons`; submit calls `cubit.cancelOrder`; `BlocListener` for success/error
- [x] T044 [US7] Modify `features/help_center/presentation/screens/order_late_screen.dart` — implement `AutoRouteWrapper` + `BlocProvider<HelpCenterCubit>`; remove "Brand" field; add `TextEditingController` for order number and notes; auto-validate order via `cubit.validateOrder()` on `onEditingComplete` and ensure order delivery date is past; submit calls `cubit.reportLateOrder`; `BlocListener` for success/error
- [x] T045 [US7] Register all order issues DI in `core/di/dependency_injection.dart` — `OrderIssuesApiService` (lazySingleton), `OrderIssuesRepo` (lazySingleton), all 7 use cases (lazySingleton each), and update `HelpCenterCubit` factory to include the new usecases.

**Checkpoint**: ✅ All 5 order issue screens submit correctly; wrong/damaged item screens validate order and auto-fill brand name.

---

## Phase 5: User Story 2 — Manage Notification Settings (Priority: P2)

**Goal**: Settings screen loads server-stored preferences; each toggle saves immediately to the server.

**Independent Test**: Open Notification Settings → 4 toggles reflect server values; toggle one off → reload settings screen → toggle remains off.

### Implementation

- [ ] T046 [P] [US2] Create `features/notifications/data/models/notification_settings_model.dart` — `@JsonSerializable` (fromJson + toJson) with `general`, `orderUpdates`, `newProductAlerts`, `deliveryUpdates` booleans
- [ ] T047 [P] [US2] Create `features/notifications/data/models/notification_settings_response_model.dart` — wraps `NotificationSettingsDataModel` (with `settings` field) inside `success` envelope
- [ ] T048 [US2] Extend `features/notifications/domain/repos/notifications_repo.dart` — add `getNotificationSettings()` and `updateNotificationSettings(NotificationSettingsModel)` abstract methods
- [ ] T049 [US2] Extend `features/notifications/data/repos/notifications_repo_impl.dart` — implement the two new settings methods
- [ ] T050 [P] [US2] Create `features/notifications/domain/usecases/get_notification_settings_usecase.dart`
- [ ] T051 [P] [US2] Create `features/notifications/domain/usecases/update_notification_settings_usecase.dart`
- [ ] T052 [US2] Extend `features/notifications/presentation/cubits/notifications_state.dart` — add `settingsLoading`, `settingsSuccess(NotificationSettingsModel settings)`, `settingsError(String message)`, `settingsUpdateLoading`, `settingsUpdateSuccess(NotificationSettingsModel settings)`, `settingsUpdateError(String message)` variants
- [ ] T053 [US2] Extend `features/notifications/presentation/cubits/notifications_cubit.dart` — add `loadSettings()` and `updateSettings(NotificationSettingsModel)` methods; inject `GetNotificationSettingsUsecase` and `UpdateNotificationSettingsUsecase` via constructor
- [ ] T054 [US2] Modify `features/notifications/presentation/screens/notifications_settings_screen.dart` — convert `StatefulWidget` to stateless + `BlocConsumer`; implement `AutoRouteWrapper` with `BlocProvider<NotificationsCubit>`; call `cubit.loadSettings()` on init; show `CircularProgressIndicator` on `settingsLoading`; show `ErrorRetryWidget` from `core/widgets/` on `settingsError`; show 4 toggles (General, Order Updates, New Product Alerts, Delivery Updates) bound to `NotificationSettingsModel` from `settingsSuccess`; each toggle tap calls `cubit.updateSettings(updated)`; remove "Promotions & Offers" and "Feedback Requests" toggles
- [ ] T055 [US2] Update `core/di/dependency_injection.dart` — add `GetNotificationSettingsUsecase` and `UpdateNotificationSettingsUsecase` (lazySingleton); update `NotificationsCubit` factory to inject 4 usecases

**Checkpoint**: Settings screen shows 4 server-backed toggles; changes persist across app restarts.

---

## Phase 6: User Story 3 — View & Manage Favorite Products (Priority: P2) ✅ COMPLETE

**Goal**: Favorites screen loads real product list from server with pagination; product detail screen shows loading on favorite toggle.

**Independent Test**: Open Favorites → products load from server; scroll to bottom → next page loads. Open product detail → tap favorite icon → spinner appears → icon updates.

### Implementation

- [x] T056 [P] [US3] Create `features/favorite/data/apis/favorites_api_constants.dart` — constants for all 6 favorites/follows endpoints
- [x] T057 [P] [US3] Create `features/favorite/data/apis/favorites_api_service.dart` — `@RestApi` with `getFavoriteProducts(page, limit)`, `addProductToFavorites(productId)`, `removeProductFromFavorites(productId)`, `getFollowedBrands(page, limit)`, `followBrand(brandId)`, `unfollowBrand(brandId)`
- [x] T058 [P] [US3] Create `features/favorite/data/models/favorite_product_model.dart` — `@JsonSerializable` with `id`, `name`, `originalPrice`, `discount?`, `discountType?`, `imagePaths`, `brand` (nested `FavoriteProductBrandModel`)
- [x] T059 [P] [US3] Create `features/favorite/data/models/favorite_products_response_model.dart` — wraps `products` list + `PaginationModel` inside `success`/`data` envelope; include `PaginationModel` in same file
- [x] T060 [US3] Create `features/favorite/domain/repos/favorites_repo.dart` — abstract class with `getFavoriteProducts({page, limit})`, `addProductToFavorites(productId)`, `removeProductFromFavorites(productId)` signatures; also declare `getFollowedBrands`, `followBrand`, `unfollowBrand` (used in US4)
- [x] T061 [US3] Create `features/favorite/data/repos/favorites_repo_impl.dart` — implements full `FavoritesRepo`
- [x] T062 [P] [US3] Create `features/favorite/domain/usecases/get_favorite_products_usecase.dart` — calls `repo.getFavoriteProducts({page, limit})`
- [x] T080 [P] [US3] Create `features/favorite/domain/usecases/get_followed_brands_usecase.dart` — calls `repo.getFollowedBrands({page, limit})`; created here (US3) so FavoritesCubit DI in T077 can inject it; brands list is not wired to the UI until US4
- [x] T063 [US3] Create `features/favorite/presentation/cubits/favorites_state.dart` — `@freezed` with `initial`, `productsError(String message)` (products paging handled via PagingController), `brandsError(String message)` (add in US4); more states added in US4
- [x] T064 [US3] Create `features/favorite/presentation/cubits/favorites_cubit.dart` — holds `PagingController<int, FavoriteProductModel> productsPagingController`; method `fetchFavoriteProductsPage(int pageKey)` calls usecase, appends to controller; override `close()` to dispose controller; `GetFollowedBrandsUsecase` and `brandsPagingController` injected but initialized as null until US4
- [x] T065 [US3] Modify `features/favorite/presentation/widgets/favorite_products_list_view.dart` — replace `ListView.builder` with `PagedListView<int, FavoriteProductModel>` using `favorites_cubit.productsPagingController`; horizontal scroll direction preserved; configure `noItemsFoundIndicatorBuilder` for empty state
- [x] T066 [US3] Modify `features/favorite/presentation/screens/favorite_screen.dart` — wrap with `BlocProvider<FavoritesCubit>` via `AutoRouteWrapper`; pass `context.read<FavoritesCubit>().productsPagingController` to `FavoriteProductsListView`
- [x] T067 [P] [US3] Create `features/product/data/apis/product_favorite_api_constants.dart` — POST/DELETE `/users/favorites/products/{productId}`
- [x] T068 [P] [US3] Create `features/product/data/apis/product_favorite_api_service.dart` — `@RestApi` with `addToFavorites(productId)`, `removeFromFavorites(productId)`; each returns `ToggleFavoriteResponseModel`
- [x] T069 [P] [US3] Create `features/product/data/models/toggle_favorite_response_model.dart` — `@JsonSerializable` with `success`, `message`
- [x] T070 [US3] Create `features/product/domain/repos/product_favorite_repo.dart` — abstract with `addToFavorites(productId)` and `removeFromFavorites(productId)`
- [x] T071 [US3] Create `features/product/data/repos/product_favorite_repo_impl.dart` — implements `ProductFavoriteRepo`
- [x] T072 [P] [US3] Create `features/product/domain/usecases/add_to_favorites_usecase.dart`
- [x] T073 [P] [US3] Create `features/product/domain/usecases/remove_from_favorites_usecase.dart`
- [x] T074 [US3] Extend `features/product/presentation/cubits/product_state.dart` — add `favoriteLoading`, `favoriteSuccess(bool isFavorite)`, `favoriteError(String message)` variants to existing `@freezed` class
- [x] T075 [US3] Extend `features/product/presentation/cubits/product_cubit.dart` — inject `AddToFavoritesUsecase` + `RemoveFromFavoritesUsecase` via constructor; add `toggleFavorite(String productId, bool currentlyFavorite)` method; emits `favoriteLoading` → calls appropriate usecase → `favoriteSuccess(!currentlyFavorite)` or `favoriteError`
- [x] T076 [US3] Modify favorite icon widget in `features/product/presentation/` — add `BlocBuilder<ProductCubit, ProductState>` with `buildWhen: (_, s) => s is ProductFavoriteLoading || s is ProductFavoriteSuccess || s is ProductFavoriteError`; show `SizedBox(20×20, CircularProgressIndicator(strokeWidth:2))` when `favoriteLoading`; show icon state from `favoriteSuccess`; show error snackbar on `favoriteError`
- [x] T077 [US3] Update `core/di/dependency_injection.dart` — register `FavoritesApiService` (lazySingleton), `FavoritesRepo` (lazySingleton), `GetFavoriteProductsUsecase` (lazySingleton), `FavoritesCubit` (factory); register `ProductFavoriteApiService` (lazySingleton), `ProductFavoriteRepo` (lazySingleton), `AddToFavoritesUsecase` + `RemoveFromFavoritesUsecase` (lazySingleton each); update `ProductCubit` factory to inject 4 usecases total

**Checkpoint**: ✅ Favorites products list loads from server with pagination; favorite icon in product detail shows spinner then updates.

---

## Phase 7: User Story 4 — View & Manage Followed Brands (Priority: P2)

**Goal**: Followed brands tab loads real list with pagination; brand detail Follow/Unfollow button shows loading and updates.

**Independent Test**: Open Favorites → Brands tab → followed brands load. Open brand detail → tap Follow → spinner → button updates to Unfollow.

### Implementation

- [x] T078 [P] [US4] Create `features/favorite/data/models/followed_brand_model.dart` — `@JsonSerializable` with `id`, `name`, `logoUrl?`, `coverImageUrl?`, `isFollowing`
- [x] T079 [P] [US4] Create `features/favorite/data/models/followed_brands_response_model.dart` — wraps `brands` list + `PaginationModel` inside envelope
- [x] T080 ~~Moved to US3 phase~~ (created alongside `get_favorite_products_usecase.dart` so FavoritesCubit DI compiles in T077)
- [x] T081 [US4] Extend `features/favorite/presentation/cubits/favorites_state.dart` — add `brandsError(String message)` if not already added in US3
- [x] T082 [US4] Extend `features/favorite/presentation/cubits/favorites_cubit.dart` — add `PagingController<int, FollowedBrandModel> brandsPagingController`; method `fetchFollowedBrandsPage(int pageKey)`; update `close()` to dispose brands controller; inject `GetFollowedBrandsUsecase` via constructor
- [x] T083 [US4] Modify `features/favorite/presentation/widgets/followed_brands_list_view.dart` — replace `ListView.builder` (hardcoded) with `PagedListView<int, FollowedBrandModel>` using `favorites_cubit.brandsPagingController`; horizontal scroll preserved; configure `noItemsFoundIndicatorBuilder` for empty state
- [x] T084 [US4] Update `features/favorite/presentation/screens/favorite_screen.dart` — pass `context.read<FavoritesCubit>().brandsPagingController` to `FollowedBrandsListView`; ensure `FavoritesCubit` is also injected with `GetFollowedBrandsUsecase` (update DI in T094)
- [x] T085 [P] [US4] Create `features/brands/data/apis/brands_follow_api_constants.dart` — POST/DELETE `/users/follows/brands/{brandId}`
- [x] T086 [P] [US4] Create `features/brands/data/apis/brands_follow_api_service.dart` — `@RestApi` with `followBrand(brandId)`, `unfollowBrand(brandId)`
- [x] T087 [P] [US4] Create `features/brands/data/models/follow_brand_response_model.dart` — `@JsonSerializable` with `success`, `message`
- [x] T088 [US4] Create `features/brands/domain/repos/brands_follow_repo.dart` — abstract with `followBrand(brandId)` and `unfollowBrand(brandId)`
- [x] T089 [US4] Create `features/brands/data/repos/brands_follow_repo_impl.dart` — implements `BrandsFollowRepo`
- [x] T090 [P] [US4] Create `features/brands/domain/usecases/follow_brand_usecase.dart`
- [x] T091 [P] [US4] Create `features/brands/domain/usecases/unfollow_brand_usecase.dart`
- [x] T092 [US4] Extend `features/brands/presentation/cubits/brands_state.dart` — add `followLoading(String brandId)`, `followSuccess(String brandId, bool isFollowing)`, `followError(String brandId, String message)` variants to existing `@freezed` class
- [x] T093 [US4] Extend `features/brands/presentation/cubits/brands_cubit.dart` — inject `FollowBrandUsecase` + `UnfollowBrandUsecase` via constructor; add `followBrand(String brandId)` and `unfollowBrand(String brandId)` methods emitting `followLoading(brandId)` → `followSuccess(brandId, isFollowing)` or `followError(brandId, message)`
- [x] T094 [US4] Modify brand detail screen in `features/brands/presentation/screens/` — locate the Follow/Unfollow button; add `BlocBuilder<BrandsCubit, BrandsState>` with `buildWhen: (_, s) => s is BrandsFollowLoading || s is BrandsFollowSuccess || s is BrandsFollowError` for this brand's id; show `CircularProgressIndicator` while `followLoading`; call `cubit.followBrand()` or `cubit.unfollowBrand()` on tap; show error via `BlocListener` snackbar
- [x] T095 [US4] Update `core/di/dependency_injection.dart` — register `BrandsFollowApiService` (lazySingleton), `BrandsFollowRepo` (lazySingleton), `FollowBrandUsecase` + `UnfollowBrandUsecase` (lazySingleton each); update `BrandsCubit` factory to inject 2 new usecases; update `FavoritesCubit` factory to inject `GetFollowedBrandsUsecase`

**Checkpoint**: Followed brands list loads with pagination; Follow/Unfollow button in brand detail shows loading spinner and updates.

---

## Phase 8: User Story 5 — View & Submit Product Reviews (Priority: P3)

**Goal**: Product detail reviews section shows live data with pagination and sorting; users can submit and edit reviews.

**Independent Test**: Open product detail → review summary (average, breakdown) and reviews list appear; change sort → list reloads; tap "Write a Review" → fill form → submit → new review appears.

### Implementation

- [x] T096 [P] [US5] Create `features/product/data/apis/reviews_api_constants.dart` — `getProductReviews`, `submitReview`, `updateReview` endpoint constants; add `ReviewSortValues` explicitly to `lib/core/helpers/constants.dart`
- [x] T097 [P] [US5] Create `features/product/data/apis/reviews_api_service.dart` — `@RestApi` with `getProductReviews(productId, page, limit, sort)`, `submitReview(productId, @Body SubmitReviewRequestModel)`, `updateReview(productId, reviewId, @Body UpdateReviewRequestModel)`
- [x] T098 [P] [US5] Create `features/product/data/models/review_user_model.dart` — `@JsonSerializable` with `id`, `name`, `avatarUrl?`
- [x] T099 [P] [US5] Create `features/product/data/models/review_model.dart` — `@JsonSerializable` with `id`, `rating`, `title`, `comment`, `user`, `isOwnReview`, `createdAt`
- [x] T100 [P] [US5] Create `features/product/data/models/review_summary_model.dart` — `@JsonSerializable` with `averageRating`, `totalReviews`, `ratingBreakdown` (Map<String, int>)
- [x] T101 [P] [US5] Create `features/product/data/models/reviews_response_model.dart` — wraps `summary`, `reviews` list, and `pagination` inside envelope; include `ReviewPaginationModel` in same file
- [x] T102 [P] [US5] Create `features/product/data/models/submit_review_request_model.dart` — `@JsonSerializable` (toJson) with required `rating`, `title`, `comment`
- [x] T103 [P] [US5] Create `features/product/data/models/update_review_request_model.dart` — `@JsonSerializable` (toJson) with optional `rating?`, `title?`, `comment?`
- [x] T104 [P] [US5] Create `features/product/data/models/review_created_response_model.dart` — wraps `CreatedReviewModel` (id, rating, title, comment, createdAt) inside envelope
- [x] T105 [US5] Create `features/product/domain/repos/reviews_repo.dart` — abstract with `getProductReviews({productId, page, limit, sort})`, `submitReview({productId, body})`, `updateReview({productId, reviewId, body})`
- [x] T106 [US5] Create `features/product/data/repos/reviews_repo_impl.dart` — implements `ReviewsRepo`
- [x] T107 [P] [US5] Create `features/product/domain/usecases/get_product_reviews_usecase.dart`
- [x] T108 [P] [US5] Create `features/product/domain/usecases/submit_review_usecase.dart`
- [x] T109 [P] [US5] Create `features/product/domain/usecases/update_review_usecase.dart`
- [x] T110 [US5] Extend `features/product/presentation/cubits/product_state.dart` — add `reviewsError(String message)`, `submitLoading`, `submitSuccess(CreatedReviewModel review)`, `submitError(String message)`, `updateLoading`, `updateSuccess`, `updateError(String message)` variants
- [x] T111 [US5] Extend `features/product/presentation/cubits/product_cubit.dart` — add `PagingController<int, ReviewModel>`; holds `String _currentSort = ReviewSortValues.newest`; method `loadReviews(String productId, {String? sort})`; method `submitReview(productId, body)` and `updateReview(productId, reviewId, body)`; override `close()` to dispose controller
- [x] T112 [US5] Modify `features/product/presentation/screens/product_screen.dart` — trigger `context.read<ProductCubit>().loadReviews(productId)` on screen load
- [x] T113 [US5] Modify `features/product/presentation/widgets/product_reviews.dart` — replace hardcoded review cards with `PagedSliverList<int, ReviewModel>` using `ProductCubit.pagingController`; display `ReviewSummaryModel`; configure `noItemsFoundIndicatorBuilder` for empty states; add sort dropdown that calls `cubit.loadReviews(productId, sort: selected)`; show "Write a Review" button; show edit icon on reviews where `isOwnReview == true`
- [x] T114 [US5] Modify `features/product/presentation/widgets/add_review_bottom_sheet.dart` — connect submit button to `ProductCubit.submitReview`; add edit mode constructor param `ReviewModel? existingReview`; when editing pre-fill and call `cubit.updateReview`; `BlocListener` for success/error
- [x] T115 [US5] Update `core/di/dependency_injection.dart` — register `ReviewsApiService`, `ReviewsRepo`, and 3 review usecases; update `ProductCubit` factory to inject these usecases.

**Checkpoint**: Review summary and paginated review list appear; submitting a review adds it to the list; edit icon appears on own review.

---

## Phase 9: User Story 6 — View Contact Support Info (Priority: P3)

**Goal**: Contact Support screen fetches live phone, email, WhatsApp and working hours from server.

**Independent Test**: Open Help Center → Contact Support → phone number, email, WhatsApp, and hours match server values (verify by checking network tab or changing server value).

### Implementation

- [x] T116 [P] [US6] Create `features/help_center/data/apis/help_center_api_constants.dart` — `getContactInfo = '/help/contact-info'`
- [x] T117 [P] [US6] Create `features/help_center/data/apis/help_center_api_service.dart` — `@RestApi` with `getContactInfo()` (no auth required — note in comment)
- [x] T118 [P] [US6] Create `features/help_center/data/models/contact_info_model.dart` — `@JsonSerializable` with `phone`, `phoneWorkingHours`, `email`, `emailResponseTime`, `whatsapp`, `whatsappAvailability`
- [x] T119 [P] [US6] Create `features/help_center/data/models/contact_info_response_model.dart` — wraps `ContactInfoModel` inside `success`/`data` envelope
- [x] T120 [US6] Create `features/help_center/domain/repos/help_center_repo.dart` — abstract with `getContactInfo()` returning `Either<ApiErrorModel, ContactInfoResponseModel>`
- [x] T121 [US6] Create `features/help_center/data/repos/help_center_repo_impl.dart` — implements `HelpCenterRepo`
- [x] T122 [US6] Create `features/help_center/domain/usecases/get_contact_info_usecase.dart`
- [x] T123 [US6] Create `features/help_center/presentation/cubits/help_center_state.dart` — `@freezed` with `initial`, `contactInfoLoading`, `contactInfoSuccess(ContactInfoModel contactInfo)`, `contactInfoError(String message)`
- [x] T124 [US6] Create `features/help_center/presentation/cubits/help_center_cubit.dart` — `loadContactInfo()` emits loading → calls usecase → success/error; override `close()`
- [x] T125 [US6] Modify `features/help_center/presentation/screens/contact_support_screen.dart` — implement `AutoRouteWrapper` + `BlocProvider<HelpCenterCubit>`; call `cubit.loadContactInfo()` on init; replace hardcoded phone/email/WhatsApp tile values with `BlocBuilder` results from `contactInfoSuccess`; show `CircularProgressIndicator` on loading; show `ErrorRetryWidget` from `core/widgets/` on error
- [x] T126 [US6] Register help center DI in `core/di/dependency_injection.dart` — `HelpCenterApiService` (lazySingleton), `HelpCenterRepo` (lazySingleton), `GetContactInfoUsecase` (lazySingleton), `HelpCenterCubit` (factory)

**Checkpoint**: Contact Support screen shows live data from server; retry button works on network error.

---

## Phase 10: Polish & Code Generation

**Purpose**: Run code generators, validate build, verify all features compile cleanly.

- [ ] T127 Run `dart run build_runner build -d` from repo root — generates all `*.g.dart`, `*.freezed.dart`, and `*.gr.dart` files; fix any generation errors before proceeding
- [ ] T128 Run `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization` then `dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization` — regenerate locale key constants after T001 string additions
- [ ] T129 Run `flutter analyze` and resolve all warnings/errors — zero warnings required per constitution Principle V
- [ ] T130 Manual smoke-test all features per checklist in `specs/001-integrate-apis/quickstart.md` — verify all 15 checklist items pass on a physical device or simulator

---

## Phase 11: Testing

**Purpose**: Provide comprehensive test coverage compliant with Constitution Principle IV.

- [ ] T131 Create all necessary mocked services/repos using `mockito`.
- [ ] T132 Write Unit Tests for `NotificationsCubit` and Notification usecases.
- [ ] T133 Write Unit Tests for `FavoritesCubit`, `ProductCubit`, `BrandsCubit` usecases.
- [ ] T134 Write Unit Tests for `HelpCenterCubit` validation, image upload, and issue submissions.
- [ ] T135 Write Widget Tests for core screens: `notifications_screen`, `favorite_screen`, `product_screen`, and issue forms.
- [ ] T136 Write Integration Tests for P1 User Stories (View Notifications, Report Order Issues).

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Phase 3 (US1)**: Depends on Phase 1 only — can start immediately after locale keys added
- **Phase 4 (US7)**: **MUST run after Phase 9 (US6)** — T037 and T038 extend `help_center_state.dart` and `help_center_cubit.dart` which are first created by T123/T124 in Phase 9; otherwise independent of US1 and can run in parallel with Phase 3 once Phase 9 is complete
- **Phase 5 (US2)**: Depends on Phase 3 (US1) — extends the notifications cubit/repo
- **Phase 6 (US3)**: Independent of US1/US7 — can start after Phase 1
- **Phase 7 (US4)**: Depends on Phase 6 (US3) — extends FavoritesCubit and FavoritesRepo
- **Phase 8 (US5)**: Depends on Phase 3 (US1) only for ProductScreen `MultiBlocProvider` pattern reference; functionally independent
- **Phase 9 (US6)**: Independent of all above — can start after Phase 1
- **Phase 10**: Depends on all implementation phases complete

### Cross-Story File Conflicts (do not parallelize)

| File | Touched by stories |
|------|--------------------|
| `core/di/dependency_injection.dart` | US1, US7, US2, US3, US4, US5, US6 — each phase appends; do NOT edit simultaneously |
| `features/product/presentation/cubits/product_state.dart` | US3 (favorite states), US5 (reviews logic) |
| `features/product/presentation/cubits/product_cubit.dart` | US3 (favorite methods), US5 (reviews methods) |
| `features/favorite/presentation/cubits/favorites_cubit.dart` | US3 (products), US4 (brands extended) |
| `features/notifications/domain/repos/notifications_repo.dart` | US1 (created), US2 (extended) |
| `features/help_center/presentation/cubits/help_center_state.dart` | US6 (contact info states), US7 (order issues states) |
| `features/help_center/presentation/cubits/help_center_cubit.dart` | US6 (contact info method), US7 (order issues methods) |

### Within Each User Story

- [P]-marked tasks (separate files) can start simultaneously
- Repo interface (abstract) MUST exist before repo impl
- Repo impl MUST exist before use cases that call it
- Use cases MUST exist before cubit that calls them
- Data models MUST exist before repo impl that returns them
- State MUST exist before cubit that emits it
- Cubit MUST be registered in DI before wrappedRoute `BlocProvider` is compiled

---

## Parallel Examples

### Phase 3 (US1) — All models and API constants in parallel:
```
T002 notifications_api_constants.dart
T003 notifications_api_service.dart
T004 notification_cta_model.dart
T005 notification_model.dart
T006 notification_section_model.dart
T007 notifications_response_model.dart
```

### Phase 4 (US7) — All request/response models in parallel:
```
T018  order_validation_response_model.dart
T019  image_upload_response_model.dart
T020  order_issue_model.dart
T021  order_issue_response_model.dart
T022–T027  all request/response models
```

### Phase 8 (US5) — All review models in parallel:
```
T098  review_user_model.dart
T099  review_model.dart
T100  review_summary_model.dart
T101  reviews_response_model.dart
T102  submit_review_request_model.dart
T103  update_review_request_model.dart
T104  review_created_response_model.dart
```

---

## Implementation Strategy

### MVP First (US1 Only — Notifications List)

1. Complete Phase 1 (T001)
2. Complete Phase 3 — US1 (T002–T015)
3. **STOP and VALIDATE**: Open Notifications screen — live data loads and auto-marks as read
4. Proceed to next priority

### Incremental Delivery

1. T001 (Setup) → US1 (T002–T015) → US7 (T016–T045) → **P1 complete**
2. → US2 (T046–T055) → US3 (T056–T077) → US4 (T078–T095) → **P2 complete**
3. → US5 (T096–T115) → US6 (T116–T126) → **P3 complete**
4. → Phase 10 (T127–T130) → **feature ready for review**

---

## Notes

- [P] tasks target different files — safe to work simultaneously
- No test tasks included (not requested in spec)
- `build_runner` must be re-run after every new `@freezed`, `@JsonSerializable`, or `@RestApi` file is created
- DI registration in `dependency_injection.dart` is the single most error-prone step — add and verify incrementally
- `notifications_settings_screen.dart` is the only screen requiring a StatefulWidget → BlocConsumer conversion; all others are additive changes
- `order_late_screen.dart` requires removing the "Brand" field (not present in API); this is a necessary UI correction
- `item_missing_screen.dart` requires making the `brandName` field **editable** (not read-only); this is a necessary correction per FR-017
