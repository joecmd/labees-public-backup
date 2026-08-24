# Implementation Plan: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Branch**: `001-integrate-apis` | **Date**: 2026-04-09 | **Spec**: [spec.md](spec.md)  
**Input**: Feature specification from `specs/001-integrate-apis/spec.md`

---

## Summary

Wire 5 existing UI-only feature areas to 23 backend API endpoints. All five features (Notifications, Favorites, Reviews, Help Center, Order Issues) have their Presentation layers complete — screens and widgets already exist with hardcoded or empty data. This plan adds the **Data** and **Domain** layers to each feature and connects them to the existing UI with minimal screen-level changes. The reference implementation is the Orders feature (`lib/features/orders/`).

User instruction: reuse existing loading/error patterns (CircularProgressIndicator + retry button), and keep UI changes minimal — only what is necessary to wire up the data layer.

---

## Technical Context

**Language/Version**: Dart 3 (sdk: ^3.8.1)  
**Primary Dependencies**: flutter_bloc, freezed, retrofit 4.7.1, dio 5.9.0, dartz, get_it 9.2.0, json_serializable, infinite_scroll_pagination, image_picker  
**Storage**: SharedPreferences (auth token — already wired via DioClient interceptor)  
**Testing**: flutter_test, bloc_test, mockito  
**Target Platform**: iOS + Android (Flutter mobile)  
**Project Type**: Mobile app  
**Performance Goals**: 60 fps; Dio timeouts already enforced (connect ≤ 10 s, receive ≤ 15 s in `DioClient`)  
**Constraints**: Zero cross-feature imports (constitution Principle I); UI changes must be minimal; reuse CircularProgressIndicator + error/retry pattern from Orders screen  
**Scale/Scope**: 23 endpoints, ~65 new Dart files, 6 existing screens modified

---

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-checked after Phase 1 design.*

### Principle I — Clean Architecture ✅ PASS

Each feature receives a full `data/`, `domain/`, `presentation/` layer split.

| Constraint | Status |
|---|---|
| No cross-feature imports | ✅ Product feature defines its own `ProductFavoriteApiService`; Brands feature defines its own `BrandsFollowApiService`; HelpCenter feature defines its own `OrderValidationApiService` duplicating `GET /orders/{orderId}` — cross-feature import avoided at cost of endpoint duplication |
| Shared code in `lib/core/` | N/A — no shared code added; `PaginationModel` scoped to each feature |
| Reviews placement | ✅ Added to `product` feature (reviews accessed only within product context) |
| Order issues placement | ✅ Added to `help_center` feature (screens already there) |

### Principle II — SOLID ✅ PASS

One use case per operation. All DI wiring goes through `get_it`. No `new ConcreteClass()` outside DI registration.

### Principle III — UX Consistency ✅ PASS

| Requirement | Implementation |
|---|---|
| Loading state | `CircularProgressIndicator` (same as `my_orders_screen.dart`) |
| Error state | Error text + retry button (same pattern as Orders) |
| Favourite/follow button loading | 12dp `CircularProgressIndicator` inline, replacing the icon — pattern mirrors `CartItemUpdating` |
| RTL support | All new user-facing strings added to both `ar.json` + `en.json` via `easy_localization` |
| Navigation | All screens already declared in AutoRoute; no new routes needed |
| Feedback | Success: `SnackBar` or `material_dialogs` success animation; errors: inline `Text` or `SnackBar` |

### Principle IV — Testing Standards ✅ PLANNED

Unit tests required for all new use cases, cubits, and repository implementations. Widget tests required for happy-path flows in all modified screens. Integration tests required for P1 user stories (FR-001 notifications, FR-016–021 order issues).

### Principle V — Code Quality ✅ PASS

`@freezed` for all Cubit state classes. `@JsonSerializable` for all data models. `build_runner` generates `.g.dart` and `.freezed.dart` files — never edited manually.

### Principle VI — Performance ✅ PASS

`PagingController` from `infinite_scroll_pagination` for favorites products, followed brands, and product reviews. All paginated lists use `PagedListView` or `PagedSliverList`.

### Principle VII — Cubit & State Conventions ✅ PASS

Every async operation has Loading/Success/Error triad. Multi-concern cubits (`NotificationsCubit`, `OrderIssuesCubit`) use concern-grouped state variants with `buildWhen`/`listenWhen` guards. All cubits override `close()` to dispose owned controllers.

---

## Project Structure

### Documentation (this feature)

```
specs/001-integrate-apis/
├── plan.md              ← this file
├── research.md          ← Phase 0 output
├── data-model.md        ← Phase 1 output
├── quickstart.md        ← Phase 1 output
├── contracts/
│   ├── notifications-api.md
│   ├── favorites-api.md
│   ├── reviews-api.md
│   └── help-center-api.md  (includes order issues)
└── tasks.md             ← Phase 2 output (/speckit.tasks command)
```

### Source Code (modified and new files)

```
lib/features/notifications/
├── data/                                        [ALL NEW]
│   ├── apis/
│   │   ├── notifications_api_service.dart
│   │   └── notifications_api_constants.dart
│   ├── models/
│   │   ├── notifications_response_model.dart
│   │   ├── notification_section_model.dart
│   │   ├── notification_model.dart
│   │   ├── notification_cta_model.dart
│   │   ├── notification_settings_model.dart
│   │   └── notification_settings_response_model.dart
│   └── repos/
│       └── notifications_repo_impl.dart
├── domain/                                      [ALL NEW]
│   ├── repos/
│   │   └── notifications_repo.dart
│   └── usecases/
│       ├── get_notifications_usecase.dart
│       ├── mark_all_as_read_usecase.dart
│       ├── get_notification_settings_usecase.dart
│       └── update_notification_settings_usecase.dart
└── presentation/
    ├── cubits/                                  [ALL NEW]
    │   ├── notifications_cubit.dart
    │   ├── notifications_state.dart
    │   └── notifications_state.freezed.dart     (generated)
    ├── screens/
    │   ├── notifications_screen.dart            [MODIFY — connect cubit]
    │   └── notifications_settings_screen.dart   [MODIFY — StatefulWidget → BlocConsumer; remove 2 unsupported toggles]
    └── widgets/
        └── notification_card.dart               [unchanged]

lib/features/favorite/
├── data/                                        [ALL NEW]
│   ├── apis/
│   │   ├── favorites_api_service.dart
│   │   └── favorites_api_constants.dart
│   ├── models/
│   │   ├── favorite_product_model.dart
│   │   ├── favorite_products_response_model.dart
│   │   ├── followed_brand_model.dart
│   │   └── followed_brands_response_model.dart
│   └── repos/
│       └── favorites_repo_impl.dart
├── domain/                                      [ALL NEW]
│   ├── repos/
│   │   └── favorites_repo.dart
│   └── usecases/
│       ├── get_favorite_products_usecase.dart
│       ├── get_followed_brands_usecase.dart
│       └── (add/remove/follow/unfollow not exposed from list — no usecases needed here)
└── presentation/
    ├── cubits/                                  [ALL NEW]
    │   ├── favorites_cubit.dart
    │   ├── favorites_state.dart
    │   └── favorites_state.freezed.dart         (generated)
    ├── screens/
    │   └── favorite_screen.dart                 [MODIFY — wrap with BlocProvider; connect PagingControllers]
    └── widgets/
        ├── favorite_products_list_view.dart     [MODIFY — replace hardcoded list with PagedListView]
        ├── followed_brands_list_view.dart       [MODIFY — replace hardcoded list with PagedListView]
        ├── favorite_product.dart                [unchanged]
        └── followed_brand.dart                  [unchanged]

lib/features/product/
├── data/                                        [ADDITIONS to existing data layer]
│   ├── apis/
│   │   ├── reviews_api_service.dart             [NEW]
│   │   ├── reviews_api_constants.dart           [NEW]
│   │   ├── product_favorite_api_service.dart    [NEW]
│   │   └── product_favorite_api_constants.dart  [NEW]
│   ├── models/
│   │   ├── review_model.dart                    [NEW]
│   │   ├── review_user_model.dart               [NEW]
│   │   ├── review_summary_model.dart            [NEW]
│   │   ├── reviews_response_model.dart          [NEW]
│   │   ├── submit_review_request_model.dart     [NEW]
│   │   ├── update_review_request_model.dart     [NEW]
│   │   ├── review_created_response_model.dart   [NEW]
│   │   └── toggle_favorite_response_model.dart  [NEW]
│   └── repos/
│       ├── reviews_repo_impl.dart               [NEW]
│       └── product_favorite_repo_impl.dart      [NEW]
├── domain/                                      [ADDITIONS to existing domain layer]
│   ├── repos/
│   │   ├── reviews_repo.dart                    [NEW]
│   │   └── product_favorite_repo.dart           [NEW]
│   └── usecases/
│       ├── get_product_reviews_usecase.dart     [NEW]
│       ├── submit_review_usecase.dart           [NEW]
│       ├── update_review_usecase.dart           [NEW]
│       ├── add_to_favorites_usecase.dart        [NEW]
│       └── remove_from_favorites_usecase.dart   [NEW]
└── presentation/
    ├── cubits/
    │   ├── product_cubit.dart                   [MODIFY — add toggleFavorite(), loadReviews(), submitReview(), updateReview() methods]
    │   └── product_state.dart                   [MODIFY — add favoriteLoading/Success/Error and reviewLoading/Success/Error variants]
    ├── screens/
    │   └── product_screen.dart                  [MODIFY — connect ProductCubit to reviews, trigger loadReviews]
    └── widgets/
        ├── product_reviews.dart                 [MODIFY — connect ProductCubit; pagination; sort; empty state via noItemsFoundIndicatorBuilder]
        └── add_review_bottom_sheet.dart         [MODIFY — connect ProductCubit.submitReview; edit mode]

lib/features/brands/
├── data/                                        [ADDITIONS to existing data layer]
│   ├── apis/
│   │   ├── brands_follow_api_service.dart       [NEW]
│   │   └── brands_follow_api_constants.dart     [NEW]
│   ├── models/
│   │   └── follow_brand_response_model.dart     [NEW]
│   └── repos/
│       └── brands_follow_repo_impl.dart         [NEW]
├── domain/                                      [ADDITIONS to existing domain layer]
│   ├── repos/
│   │   └── brands_follow_repo.dart              [NEW]
│   └── usecases/
│       ├── follow_brand_usecase.dart            [NEW]
│       └── unfollow_brand_usecase.dart          [NEW]
└── presentation/
    ├── cubits/
    │   ├── brands_cubit.dart                    [MODIFY — add followBrand() / unfollowBrand() methods]
    │   └── brands_state.dart                    [MODIFY — add followLoading/Success/Error variants]
    └── screens/
        └── brand_screen.dart                    [MODIFY — wire follow/unfollow button to BrandsCubit]

lib/features/help_center/
├── data/                                        [ALL NEW]
│   ├── apis/
│   │   ├── help_center_api_service.dart
│   │   ├── help_center_api_constants.dart
│   │   ├── order_issues_api_service.dart
│   │   └── order_issues_api_constants.dart
│   ├── models/
│   │   ├── contact_info_model.dart
│   │   ├── contact_info_response_model.dart
│   │   ├── order_validation_response_model.dart
│   │   ├── order_validation_model.dart
│   │   ├── image_upload_response_model.dart
│   │   ├── order_issue_model.dart
│   │   ├── order_issue_response_model.dart
│   │   ├── missing_item_request_model.dart
│   │   ├── wrong_item_request_model.dart
│   │   ├── damaged_item_request_model.dart
│   │   ├── late_order_request_model.dart
│   │   ├── cancel_order_request_model.dart
│   │   └── cancel_order_response_model.dart
│   └── repos/
│       ├── help_center_repo_impl.dart
│       └── order_issues_repo_impl.dart
├── domain/                                      [ALL NEW]
│   ├── repos/
│   │   ├── help_center_repo.dart
│   │   └── order_issues_repo.dart
│   └── usecases/
│       ├── get_contact_info_usecase.dart
│       ├── validate_order_usecase.dart
│       ├── upload_image_usecase.dart
│       ├── report_missing_item_usecase.dart
│       ├── report_wrong_item_usecase.dart
│       ├── report_damaged_item_usecase.dart
│       ├── report_late_order_usecase.dart
│       └── cancel_order_usecase.dart
└── presentation/
    ├── cubits/                                  [ALL NEW]
    │   ├── help_center_cubit.dart
    │   ├── help_center_state.dart
    │   └── help_center_state.freezed.dart       (generated)
    └── screens/
        ├── contact_support_screen.dart          [MODIFY — connect HelpCenterCubit]
        ├── item_missing_screen.dart             [MODIFY — connect HelpCenterCubit; add order validation flow]
        ├── wrong_item_received_screen.dart      [MODIFY — connect HelpCenterCubit; order validation → brand auto-fill]
        ├── damaged_item_screen.dart             [MODIFY — connect HelpCenterCubit; order validation → brand auto-fill]
        ├── cancel_order_screen.dart             [MODIFY — connect HelpCenterCubit; add order validation flow]
        └── order_late_screen.dart               [MODIFY — connect HelpCenterCubit; add order validation flow]

lib/core/di/dependency_injection.dart           [MODIFY — register all new services, repos, usecases, cubits]
```

---

## Cubit Design Details

### `NotificationsCubit`

**Manages**: Notifications list + mark-all-as-read (called on screen open) + notification settings

**Auto-call on screen init**:
```
loadNotifications() {
  1. emit notificationsLoading
  2. call GetNotificationsUsecase → on success, emit notificationsSuccess
  3. call MarkAllAsReadUsecase (fire-and-forget, no UI feedback needed)
}
```

**State groups**:
- `notificationsLoading / notificationsSuccess / notificationsError` — for the screen data
- `settingsLoading / settingsSuccess / settingsError` — for settings screen initial load
- `settingsUpdateLoading / settingsUpdateSuccess / settingsUpdateError` — for each toggle save

---

### `FavoritesCubit`

**Manages**: Paginated favorite products + paginated followed brands (list-only, no add/remove from this cubit)

**Pagination approach**: Holds `PagingController<int, FavoriteProductModel>` and `PagingController<int, FollowedBrandModel>`. The paging controllers call `fetchFavoriteProductsPage(int pageKey)` and `fetchFollowedBrandsPage(int pageKey)` respectively. Cubit overrides `close()` to dispose both controllers.

**State**: Only emits errors (page loading/success is managed by PagingController internals via `appendPage`/`appendLastPage`/`error`).

---

### `ProductCubit` (additions)

**New methods**: `addToFavorites(String productId)` / `removeFromFavorites(String productId)`  
**New state variants**: `favoriteLoading`, `favoriteSuccess(bool isFavorite)`, `favoriteError(String message)`  
**UI**: Favorite icon widget wraps in `BlocBuilder` with `buildWhen: (_, s) => s is ProductFavoriteLoading || s is ProductFavoriteSuccess || s is ProductFavoriteError`. While `favoriteLoading` is active, show `SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))`.

---

### `ProductCubit` (Reviews Additions)

**Manages**: Paginated reviews + submit new review + update own review inside `ProductCubit`  
**Pagination approach**: Holds `PagingController<int, ReviewModel>`. Supports sort parameter — when sort changes, controller is refreshed. Employs `noItemsFoundIndicatorBuilder` for empty states.
**New Methods**: `loadReviews(String productId, {String sort = 'newest'})`, `submitReview(String productId, SubmitReviewRequestModel body)`, `updateReview(String productId, String reviewId, UpdateReviewRequestModel body)`.

---

### `BrandsCubit` (additions)

**New methods**: `followBrand(String brandId)` / `unfollowBrand(String brandId)`  
**New state variants**: `followLoading(String brandId)`, `followSuccess(String brandId, bool isFollowing)`, `followError(String brandId, String message)`  
**UI**: Follow/Unfollow button shows `CircularProgressIndicator` while `state is BrandsFollowLoading && state.brandId == currentBrandId`.

---

### `HelpCenterCubit`

**Manages**: Contact info load  
**Screen init**: `loadContactInfo()` → loading → success/error  
**State**: `contactInfoLoading`, `contactInfoSuccess(ContactInfoModel)`, `contactInfoError(String)`

---

### `HelpCenterCubit` (Order Issues Additions)

**Manages**: Order validation (for all issue types) + image upload + all 5 issue type submissions + Contact Info

**Holds**: `List<String> uploadedImageUrls` (accumulated as images are uploaded before submission)

**Key flows**:

1. **Order validation (All Issue Types)**:
   - `validateOrder(String orderId)` → `orderValidationLoading` → `orderValidationSuccess(OrderValidationModel)` or `orderValidationError`
   - UI auto-validates when order number field loses focus (`onEditingComplete` or on a "Validate" tap)
   - On success: brand name auto-fills (read-only), form fields become enabled. Used for late, cancel, missing, wrong, and damaged.

2. **Image upload**:
   - `uploadImage(File file)` → `imageUploadLoading` → `imageUploadSuccess(imageUrl)` (url added to internal list) or `imageUploadError`
   - Submit button disabled until any in-progress upload completes

3. **Issue submission** (each issue type calls its specific method):
   - `reportMissingItem(orderId, body)` / `reportWrongItem(...)` / `reportDamagedItem(...)` / `reportLateOrder(...)` / `cancelOrder(...)`
   - Emits `issueSubmitting` → `issueSubmitSuccess(OrderIssueModel)` or `issueSubmitError(String)`
   - Cancel order uses `cancelSubmitting` / `cancelSubmitSuccess` / `cancelSubmitError` (separate because response model differs)

**Screens provide `HelpCenterCubit` via root route `BlocProvider` or individually.**

---

## DI Registration (dependency_injection.dart additions)

```dart
// ── Notifications ──────────────────────────────────────────────────────────
getIt.registerLazySingleton<NotificationsApiService>(() => NotificationsApiService(dio));
getIt.registerLazySingleton<NotificationsRepo>(() => NotificationsRepoImpl(getIt()));
getIt.registerLazySingleton<GetNotificationsUsecase>(() => GetNotificationsUsecase(getIt()));
getIt.registerLazySingleton<MarkAllAsReadUsecase>(() => MarkAllAsReadUsecase(getIt()));
getIt.registerLazySingleton<GetNotificationSettingsUsecase>(() => GetNotificationSettingsUsecase(getIt()));
getIt.registerLazySingleton<UpdateNotificationSettingsUsecase>(() => UpdateNotificationSettingsUsecase(getIt()));
getIt.registerFactory<NotificationsCubit>(() => NotificationsCubit(getIt(), getIt(), getIt(), getIt()));

// ── Favorites ──────────────────────────────────────────────────────────────
getIt.registerLazySingleton<FavoritesApiService>(() => FavoritesApiService(dio));
getIt.registerLazySingleton<FavoritesRepo>(() => FavoritesRepoImpl(getIt()));
getIt.registerLazySingleton<GetFavoriteProductsUsecase>(() => GetFavoriteProductsUsecase(getIt()));
getIt.registerLazySingleton<GetFollowedBrandsUsecase>(() => GetFollowedBrandsUsecase(getIt()));
getIt.registerFactory<FavoritesCubit>(() => FavoritesCubit(getIt(), getIt()));

// ── Product — Reviews & Favorites ─────────────────────────────────────────
// ── Product — Reviews & Favorites ─────────────────────────────────────────
getIt.registerLazySingleton<ReviewsApiService>(() => ReviewsApiService(dio));
getIt.registerLazySingleton<ReviewsRepo>(() => ReviewsRepoImpl(getIt()));
getIt.registerLazySingleton<GetProductReviewsUsecase>(() => GetProductReviewsUsecase(getIt()));
getIt.registerLazySingleton<SubmitReviewUsecase>(() => SubmitReviewUsecase(getIt()));
getIt.registerLazySingleton<UpdateReviewUsecase>(() => UpdateReviewUsecase(getIt()));

getIt.registerLazySingleton<ProductFavoriteApiService>(() => ProductFavoriteApiService(dio));
getIt.registerLazySingleton<ProductFavoriteRepo>(() => ProductFavoriteRepoImpl(getIt()));
getIt.registerLazySingleton<AddToFavoritesUsecase>(() => AddToFavoritesUsecase(getIt()));
getIt.registerLazySingleton<RemoveFromFavoritesUsecase>(() => RemoveFromFavoritesUsecase(getIt()));
// ProductCubit re-registration: inject all 5 usecases above into ProductCubit directly
getIt.registerFactory<ProductCubit>(() => ProductCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt()));

// ── Brands — Follow ────────────────────────────────────────────────────────
getIt.registerLazySingleton<BrandsFollowApiService>(() => BrandsFollowApiService(dio));
getIt.registerLazySingleton<BrandsFollowRepo>(() => BrandsFollowRepoImpl(getIt()));
getIt.registerLazySingleton<FollowBrandUsecase>(() => FollowBrandUsecase(getIt()));
getIt.registerLazySingleton<UnfollowBrandUsecase>(() => UnfollowBrandUsecase(getIt()));
// BrandsCubit re-registration: add FollowBrandUsecase + UnfollowBrandUsecase
getIt.registerFactory<BrandsCubit>(() => BrandsCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()));

// ── Help Center & Order Issues ─────────────────────────────────────────────
getIt.registerLazySingleton<HelpCenterApiService>(() => HelpCenterApiService(dio));
getIt.registerLazySingleton<HelpCenterRepo>(() => HelpCenterRepoImpl(getIt()));
getIt.registerLazySingleton<GetContactInfoUsecase>(() => GetContactInfoUsecase(getIt()));

getIt.registerLazySingleton<OrderIssuesApiService>(() => OrderIssuesApiService(dio));
getIt.registerLazySingleton<OrderIssuesRepo>(() => OrderIssuesRepoImpl(getIt()));
getIt.registerLazySingleton<ValidateOrderUsecase>(() => ValidateOrderUsecase(getIt()));
getIt.registerLazySingleton<UploadImageUsecase>(() => UploadImageUsecase(getIt()));
getIt.registerLazySingleton<ReportMissingItemUsecase>(() => ReportMissingItemUsecase(getIt()));
getIt.registerLazySingleton<ReportWrongItemUsecase>(() => ReportWrongItemUsecase(getIt()));
getIt.registerLazySingleton<ReportDamagedItemUsecase>(() => ReportDamagedItemUsecase(getIt()));
getIt.registerLazySingleton<ReportLateOrderUsecase>(() => ReportLateOrderUsecase(getIt()));
getIt.registerLazySingleton<CancelOrderUsecase>(() => CancelOrderUsecase(getIt()));
getIt.registerFactory<HelpCenterCubit>(() => HelpCenterCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt(), getIt()));
```

---

## UI Change Summary (minimal modifications)

| Screen | Change Required | Reason |
|--------|----------------|--------|
| `notifications_screen.dart` | Add `AutoRouteWrapper`+`BlocProvider`; replace hardcoded list with `BlocBuilder` | Connect cubit |
| `notifications_settings_screen.dart` | Convert `StatefulWidget` → use `BlocConsumer`; keep only 4 API-supported toggles | Principle VII; API has only 4 fields |
| `favorite_screen.dart` | Add `BlocProvider<FavoritesCubit>`; pass `PagingController`s to list widgets | Connect cubit |
| `favorite_products_list_view.dart` | Replace `ListView.builder` (hardcoded) with `PagedListView` | Pagination |
| `followed_brands_list_view.dart` | Replace `ListView.builder` (hardcoded) with `PagedListView` | Pagination |
| `product_screen.dart` | Trigger `context.read<ProductCubit>().loadReviews(productId)` on screen load; no new Cubit — reviews are managed by the existing `ProductCubit` | Connect `ProductCubit` to reviews |
| `product_reviews.dart` | Replace hardcoded list with `PagedSliverList`; add sort dropdown; connect submit | Connect cubit |
| `add_review_bottom_sheet.dart` | Connect to `ReviewsCubit.submitReview`; add edit mode for own review | Wire submission |
| `brand_screen.dart` | Connect Follow/Unfollow button to `BrandsCubit.followBrand/unfollowBrand`; show loading | Wire follow state |
| `contact_support_screen.dart` | Add `BlocProvider<HelpCenterCubit>`; replace hardcoded values with `BlocBuilder` | Connect cubit |
| `item_missing_screen.dart` | Implement `AutoRouteWrapper` + `BlocProvider<HelpCenterCubit>`; add form controllers; on `orderValidationSuccess` populate brandName **read-only** | Wire submission |
| `wrong_item_received_screen.dart` | Add order validation flow (onEditingComplete → validateOrder); brand auto-fill | Order lookup |
| `damaged_item_screen.dart` | Add order validation flow (onEditingComplete → validateOrder); brand auto-fill | Order lookup |
| `cancel_order_screen.dart` | Add `BlocProvider<OrderIssuesCubit>`; connect reason dropdown + submit | Wire submission |
| `order_late_screen.dart` | Add `BlocProvider<OrderIssuesCubit>`; remove non-API "Brand" field; connect submit | Wire submission + fix mismatch |

---

## Complexity Tracking

| Item | Why Needed | Simpler Alternative Rejected Because |
|------|------------|--------------------------------------|
| Duplicate `GET /orders/{orderId}` in help_center | Cross-feature import forbidden; order validation needed in issue forms | Importing from `orders` feature violates constitution Principle I |
| Duplicate favorite/follow endpoints in product + brands | Same reason — product and brands features need these endpoints independently | Shared repo would require cross-feature import |
| `PagingController` in cubit (not screen) | Cubit owns the lifecycle; disposing on `close()` ensures no leaks | Widget-owned controllers lose state on rebuild |
