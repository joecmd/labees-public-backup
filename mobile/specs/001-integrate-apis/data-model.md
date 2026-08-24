# Data Model: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Feature**: `001-integrate-apis` | **Date**: 2026-04-09 | **Phase**: 1

All models use `@JsonSerializable` with `fromJson` factory (data layer). No `toJson` unless the model is also sent in a request body. Field names match the JSON keys exactly unless `@JsonKey(name: '...')` is specified.

---

## 1. Notifications

### `NotificationsResponseModel`
```
data layer: lib/features/notifications/data/models/notifications_response_model.dart
```
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | NotificationsDataModel | `data` | |

### `NotificationsDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| totalUnreadCount | int | `totalUnreadCount` | Drives tab badge |
| sections | List\<NotificationSectionModel\> | `sections` | |

### `NotificationSectionModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| type | String | `type` | `followed_brands` or `system_updates` |
| label | String | `label` | Localised display label from server |
| unreadCount | int | `unreadCount` | |
| notifications | List\<NotificationModel\> | `notifications` | |

### `NotificationModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| badge | String | `badge` | `New` or `Read` |
| title | String | `title` | |
| body | String | `body` | |
| cta | NotificationCtaModel? | `cta` | Nullable — not every notification has a CTA |
| imageUrl | String? | `imageUrl` | |
| isRead | bool | `isRead` | |
| createdAt | String | `createdAt` | ISO-8601 string |

### `NotificationCtaModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| label | String | `label` | Button label |
| targetType | String | `targetType` | `brand`, `product`, `order`, `none` |
| targetId | String? | `targetId` | Nullable when `targetType` is `none` |

### `NotificationSettingsResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | NotificationSettingsDataModel | `data` | |

### `NotificationSettingsDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| settings | NotificationSettingsModel | `settings` | |

### `NotificationSettingsModel`
Used for both GET response and PUT request body.
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| general | bool | `general` | |
| orderUpdates | bool | `orderUpdates` | |
| newProductAlerts | bool | `newProductAlerts` | |
| deliveryUpdates | bool | `deliveryUpdates` | |

---

## 2. Favorites

### `FavoriteProductsResponseModel`
```
data layer: lib/features/favorite/data/models/favorite_products_response_model.dart
```
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | FavoriteProductsDataModel | `data` | |

### `FavoriteProductsDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| products | List\<FavoriteProductModel\> | `products` | |
| pagination | PaginationModel | `pagination` | |

### `FavoriteProductModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| name | String | `name` | |
| originalPrice | double | `originalPrice` | |
| discount | double? | `discount` | Nullable |
| discountType | String? | `discountType` | `percentage` or `fixed`; nullable |
| imagePaths | List\<String\> | `imagePaths` | |
| brand | FavoriteProductBrandModel | `brand` | |

### `FavoriteProductBrandModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| name | String | `name` | |
| logoUrl | String? | `logoUrl` | |

### `FollowedBrandsResponseModel`
```
data layer: lib/features/favorite/data/models/followed_brands_response_model.dart
```
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | FollowedBrandsDataModel | `data` | |

### `FollowedBrandsDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| brands | List\<FollowedBrandModel\> | `brands` | |
| pagination | PaginationModel | `pagination` | |

### `FollowedBrandModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| name | String | `name` | |
| logoUrl | String? | `logoUrl` | |
| coverImageUrl | String? | `coverImageUrl` | |
| isFollowing | bool | `isFollowing` | Always `true` for items in this list |

### `PaginationModel` *(shared within favorite data layer)*
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| currentPage | int | `currentPage` | |
| totalPages | int | `totalPages` | |
| totalItems | int | `totalItems` | |
| limit | int | `limit` | |

---

## 3. Product Reviews *(added to product feature)*

```
data layer: lib/features/product/data/models/review_*.dart
```

### `ReviewsResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | ReviewsDataModel | `data` | |

### `ReviewsDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| summary | ReviewSummaryModel | `summary` | |
| reviews | List\<ReviewModel\> | `reviews` | |
| pagination | ReviewPaginationModel | `pagination` | |

### `ReviewSummaryModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| averageRating | double | `averageRating` | |
| totalReviews | int | `totalReviews` | |
| ratingBreakdown | Map\<String, int\> | `ratingBreakdown` | Keys `"1"` to `"5"` |

### `ReviewModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| rating | int | `rating` | 1–5 |
| title | String | `title` | |
| comment | String | `comment` | |
| user | ReviewUserModel | `user` | |
| isOwnReview | bool | `isOwnReview` | Determines edit visibility |
| createdAt | String | `createdAt` | ISO-8601 |

### `ReviewUserModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| name | String | `name` | |
| avatarUrl | String? | `avatarUrl` | |

### `ReviewPaginationModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| currentPage | int | `currentPage` | |
| totalPages | int | `totalPages` | |
| totalItems | int | `totalItems` | |
| limit | int | `limit` | |

### `SubmitReviewRequestModel` *(request body — needs toJson)*
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| rating | int | `rating` | Required |
| title | String | `title` | Required |
| comment | String | `comment` | Required |

### `UpdateReviewRequestModel` *(request body — needs toJson)*
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| rating | int? | `rating` | Optional |
| title | String? | `title` | Optional |
| comment | String? | `comment` | Optional |

### `ReviewCreatedResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | ReviewCreatedDataModel | `data` | |

### `ReviewCreatedDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| review | CreatedReviewModel | `review` | |

### `CreatedReviewModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| rating | int | `rating` | |
| title | String | `title` | |
| comment | String | `comment` | |
| createdAt | String | `createdAt` | |

---

## 4. Help Center — Contact Info

```
data layer: lib/features/help_center/data/models/contact_info_*.dart
```

### `ContactInfoResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | ContactInfoModel | `data` | |

### `ContactInfoModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| phone | String | `phone` | |
| phoneWorkingHours | String | `phoneWorkingHours` | |
| email | String | `email` | |
| emailResponseTime | String | `emailResponseTime` | |
| whatsapp | String | `whatsapp` | |
| whatsappAvailability | String | `whatsappAvailability` | |

---

## 5. Order Issues

```
data layer: lib/features/help_center/data/models/order_issues/
```

### `ImageUploadResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | ImageUploadDataModel | `data` | |

### `ImageUploadDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| imageUrl | String | `imageUrl` | Returned URL for use in issue body |

### `OrderIssueResponseModel` *(shared success response for all issue submissions)*
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | OrderIssueDataModel | `data` | |

### `OrderIssueDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| issue | OrderIssueModel | `issue` | |

### `OrderIssueModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| type | String | `type` | `missing_item`, `wrong_item`, `damaged_item`, `late_order`, `cancellation` |
| status | String | `status` | `submitted`, `under_review`, `resolved`, `rejected` |
| createdAt | String | `createdAt` | |

### `OrderValidationResponseModel` *(for wrong item / damaged item order lookup)*
Reuses the existing `GetOrderDetailsResponseModel` from the `orders` feature. The `help_center` defines its own copy: `OrderValidationResponseModel` with the same structure to avoid cross-feature import.

| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| message | String? | `message` | |
| data | OrderValidationDataModel | `data` | |

### `OrderValidationDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| order | OrderValidationModel | `order` | |

### `OrderValidationModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| brand | OrderValidationBrandModel | `brand` | Used to display brand name read-only |
| items | List\<OrderValidationItemModel\> | `items` | Order line items — used by damaged item screen to resolve `productId` |

### `OrderValidationBrandModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | Sent as `brandId` in wrong/damaged item requests |
| name | String | `name` | Displayed read-only in form |

### `OrderValidationItemModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| productId | String | `productId` | Used as `productId` in damaged item request body |
| productName | String | `productName` | Shown to user in the damaged item product name field |

### Request body models *(all need toJson)*

**`MissingItemRequestModel`**
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| missingItemName | String | `missingItemName` | |
| brandName | String | `brandName` | Manually entered by user |
| imageUrl | String? | `imageUrl` | Optional photo URL |
| notes | String? | `notes` | Optional |

**`WrongItemRequestModel`**
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| brandId | String | `brandId` | From order validation |
| photoUrls | List\<String\> | `photoUrls` | Required |
| resolution | String | `resolution` | `exchange` or `refund` |

**`DamagedItemRequestModel`**
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| brandId | String | `brandId` | From order validation |
| productId | String | `productId` | From order validation |
| photoUrls | List\<String\> | `photoUrls` | Required |
| notes | String? | `notes` | Optional |

**`LateOrderRequestModel`**
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| notes | String? | `notes` | Optional |

**`CancelOrderRequestModel`**
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| reason | String | `reason` | Predefined: `changed_mind`, `found_better_price`, `ordered_by_mistake`, `delivery_too_long`, `other` |
| comments | String? | `comments` | Optional |

### `CancelOrderResponseModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| data | CancelOrderDataModel | `data` | |

### `CancelOrderDataModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| order | CancelledOrderModel | `order` | |

### `CancelledOrderModel`
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| id | String | `id` | |
| status | String | `status` | `cancellation_requested` |
| message | String | `message` | |

---

## 6. Shared (Favorites Feature Toggle — used by Product & Brands features)

### Product Feature — Favorite Toggle Response
```
data layer: lib/features/product/data/models/toggle_favorite_response_model.dart
```
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| message | String | `message` | e.g., "Product added to favorites." |

### Brands Feature — Follow Toggle Response
```
data layer: lib/features/brands/data/models/follow_brand_response_model.dart
```
| Field | Type | JSON key | Notes |
|-------|------|----------|-------|
| success | bool | `success` | |
| message | String | `message` | e.g., "Brand followed successfully." |

---

## State Models (Cubit Layer Summary)

### `NotificationsState` (freezed)
```
lib/features/notifications/presentation/cubits/notifications_state.dart
```
```dart
// Notifications list
initial()
notificationsLoading()
notificationsSuccess(NotificationsResponseModel data)
notificationsError(String message)
markAllReadLoading()
markAllReadSuccess()
markAllReadError(String message)

// Settings
settingsLoading()
settingsSuccess(NotificationSettingsModel settings)
settingsError(String message)
settingsUpdateLoading()
settingsUpdateSuccess(NotificationSettingsModel settings)
settingsUpdateError(String message)
```

### `FavoritesState` (freezed)
```
lib/features/favorite/presentation/cubits/favorites_state.dart
```
```dart
initial()
// Products (via PagingController — state emitted for non-paging events)
productsError(String message)    // paging handles loading/success internally
// Brands
brandsError(String message)
```
Note: Because `infinite_scroll_pagination` manages page state via `PagingController`, the cubit only needs to emit errors. The paging controller's `appendPage`/`error` calls handle loading/success.

### `ProductState` additions (freezed — appended to existing)
```
// Favorite toggle (appended to existing ProductState)
favoriteLoading()
favoriteSuccess(bool isFavorite)
favoriteError(String message)
```

### `ReviewsState` (freezed)
```
lib/features/product/presentation/cubits/reviews_state.dart
```
```dart
initial()
// Reviews list (via PagingController — errors only emitted via state)
reviewsError(String message)
// Submit review
submitLoading()
submitSuccess(CreatedReviewModel review)
submitError(String message)
// Update review
updateLoading()
updateSuccess()
updateError(String message)
```

### `HelpCenterCubitState` (freezed)
```
lib/features/help_center/presentation/cubits/help_center_state.dart
```
```dart
initial()
contactInfoLoading()
contactInfoSuccess(ContactInfoModel contactInfo)
contactInfoError(String message)
```

### `BrandsState` additions (freezed — appended to existing)
```
// Follow/unfollow (appended to existing BrandsState)
followLoading(String brandId)
followSuccess(String brandId, bool isFollowing)
followError(String brandId, String message)
```

### `OrderIssuesState` (freezed)
```
lib/features/help_center/presentation/cubits/order_issues_state.dart
```
```dart
initial()
// Order validation (shared by wrong item and damaged item screens)
orderValidationLoading()
orderValidationSuccess(OrderValidationModel order)
orderValidationError(String message)
// Image upload
imageUploadLoading()
imageUploadSuccess(String imageUrl)
imageUploadError(String message)
// Issue submission (shared by all 5 issue types)
issueSubmitting()
issueSubmitSuccess(OrderIssueModel issue)
issueSubmitError(String message)
// Cancel order submission
cancelSubmitting()
cancelSubmitSuccess(CancelledOrderModel order)
cancelSubmitError(String message)
```
