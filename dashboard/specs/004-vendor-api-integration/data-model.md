# Data Model: Vendor API Integration

**Branch**: `004-vendor-api-integration` | **Date**: 2026-06-16

All models use `@JsonSerializable`. Field types follow Principle V: enums for finite string sets, `DateTime` for ISO-8601 timestamps, `bool` for flags. All enums declared in `lib/core/helpers/constants.dart`.

---

## Shared / Core

### `core/network/models/upload_response_model.dart` (PROMOTED from profile)

```dart
@JsonSerializable()
class UploadResponseData {
  final String fileId;
  final String url;
}

@JsonSerializable()
class UploadApiResponse {
  final bool success;
  final UploadResponseData data;
}
```

---

## Vendor Dashboard Feature

### `vendor/data/models/vendor_stats_model.dart`

Maps `GET /vendor/dashboard/stats` response.

```dart
@JsonSerializable()
class VendorStatsData {
  final String period;        // raw string — no semantic typing needed here
  final int totalSales;
  final int totalOrders;
  final double totalRevenue;
  final double avgRating;
  final int returnCount;
}

@JsonSerializable()
class VendorStatsApiResponse {
  final bool success;
  final VendorStatsData data;
}
```

### `vendor/data/models/sales_chart_model.dart`

Maps `GET /vendor/dashboard/sales-chart` response.

```dart
@JsonSerializable()
class SalesChartDataPoint {
  final String date;          // "2026-01" — display string, no DateTime conversion needed
  final double sales;
  final int orderCount;
}

@JsonSerializable()
class SalesChartData {
  final String period;
  final List<SalesChartDataPoint> data;
}

@JsonSerializable()
class SalesChartApiResponse {
  final bool success;
  final SalesChartData data;
}
```

### `vendor/data/models/brand_model.dart`

Maps `GET /brands/me` response — used by `BrandService`.

```dart
@JsonSerializable()
class BrandNameLocale {
  final String name;
  final String? description;
}

@JsonSerializable()
class BrandName {
  final BrandNameLocale en;
  final BrandNameLocale ar;
}

@JsonSerializable()
class BrandModel {
  final String id;
  final BrandName name;
  final String? imageUrl;
  final String owner;
  final DateTime createdAt;
  final DateTime updatedAt;
}

@JsonSerializable()
class GetMyBrandApiResponse {
  final bool success;

  @JsonKey(name: 'data')
  final GetMyBrandData data;
}

@JsonSerializable()
class GetMyBrandData {
  final BrandModel brand;
}
```

---

## Vendor Orders Feature

### `orders/data/models/vendor_order_list_item_model.dart`

Maps rows in `GET /brands/:brandId/orders`.

```dart
@JsonSerializable()
class VendorOrderPreviewProduct {
  final String id;
  final String name;
  final String imagePath;
}

@JsonSerializable()
class VendorOrderPreviewItem {
  final VendorOrderPreviewProduct product;
  final int quantity;
  final double priceAtPurchase;
  final double lineTotal;
}

@JsonSerializable()
class VendorOrderCustomer {
  final String id;
  final String fullName;
  final String email;
}

@JsonSerializable()
class VendorOrderListItem {
  final String id;
  final String trackingId;
  final VendorOrderCustomer customer;
  final VendorOrderPreviewItem? previewItem;
  final int itemCount;
  final double total;
  final OrderStatus status;           // reuse existing enum from constants.dart
  final DateTime createdAt;
}

@JsonSerializable()
class VendorOrdersListData {
  final List<VendorOrderListItem> orders;
  final PaginationModel pagination;   // reuse core/network/models/pagination_model.dart
}

@JsonSerializable()
class VendorOrdersListApiResponse {
  final bool success;
  final VendorOrdersListData data;
}
```

### `orders/data/models/vendor_order_detail_model.dart`

Maps `GET /brands/:brandId/orders/:orderId`.

```dart
@JsonSerializable()
class VendorOrderDetailCustomer {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
}

// Reuse from core/network/models/:
// - ShippingAddressModel (already in orders/data/models/)
// - OrderItemModel (already in orders/data/models/)
// - OrderTimelineModel (already in orders/data/models/)

@JsonSerializable()
class VendorOrderDetailModel {
  final String id;
  final String trackingId;
  final VendorOrderDetailCustomer customer;
  final List<OrderItemModel> items;         // reuse existing
  final double subtotal;
  final double shippingCost;
  final double total;
  final OrderStatus status;
  final ShippingAddressModel shippingAddress; // reuse existing
  final DateTime createdAt;
  final List<OrderTimelineModel> timeline;  // reuse existing
}

@JsonSerializable()
class VendorOrderDetailApiResponse {
  final bool success;
  final VendorOrderDetailModel data;
}
```

**Note**: `OrderItemModel`, `ShippingAddressModel`, `OrderTimelineModel` already exist in `features/orders/data/models/`. Reuse them directly — they have identical shape.

---

## Products Feature

### `products/data/models/product_list_item_model.dart`

Maps rows in `GET /products`.

```dart
@JsonSerializable()
class ProductBrandRef {
  final String id;
  final String name;
}

@JsonSerializable()
class ProductCategoryRef {
  final String id;
  final String name;
}

@JsonSerializable()
class ProductListItem {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final ProductBrandRef brand;
  final ProductCategoryRef category;
  final DateTime createdAt;
}

@JsonSerializable()
class ProductsListData {
  final List<ProductListItem> products;
  final PaginationModel pagination;
}

@JsonSerializable()
class ProductsListApiResponse {
  final bool success;
  final ProductsListData data;
}
```

### `products/data/models/product_variant_model.dart`

```dart
@JsonSerializable()
class ProductVariantModel {
  final String? id;
  final String? size;
  final String? color;
  final String? colorHex;
  final int stock;
  final String? sku;
}
```

### `products/data/models/product_detail_model.dart`

Maps `GET /products/:productId`.

```dart
@JsonSerializable()
class ProductDetailModel {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final List<String> imageUrls;
  final ProductBrandRef brand;
  final ProductCategoryRef category;
  final String? description;
  final List<ProductVariantModel> variants;
  final DateTime createdAt;
}

@JsonSerializable()
class ProductDetailApiResponse {
  final bool success;
  final ProductDetailModel data; // or data.product — verify with backend
}
```

### `products/data/models/product_stats_model.dart`

Maps `GET /vendor/dashboard/products-stats`.

```dart
@JsonSerializable()
class TopSellingProductModel {
  final String productId;
  final String name;
  final int soldCount;
}

@JsonSerializable()
class ProductStatsModel {
  final int totalProducts;
  final int lowStockProducts;
  final int outOfStockProducts;
  final List<TopSellingProductModel> topSelling;
  final double averageRating;
}

@JsonSerializable()
class ProductStatsApiResponse {
  final bool success;
  final ProductStatsModel data;
}
```

### `products/data/models/create_product_request_model.dart`

```dart
@JsonSerializable()
class CreateProductRequestModel {
  final String name;
  final double price;
  final String? description;
  final String categoryId;
  final List<String> imageUrls;
  // variants are added separately via POST /products/variants
}
```

### `products/data/models/product_variant_request_model.dart`

```dart
@JsonSerializable()
class ProductVariantBody {
  final String? size;
  final String? color;
  final String? colorHex;
  final int stock;
  final String? sku;
}

@JsonSerializable()
class CreateVariantRequestModel {
  final String productId;
  final ProductVariantBody variant;
}

@JsonSerializable()
class UpdateVariantRequestModel {
  final String variantId;
  final ProductVariantBody variant;
}

@JsonSerializable()
class DeleteVariantRequestModel {
  final String variantId;
}
```

---

## Store Feature

### `store/data/models/brand_detail_model.dart`

Maps `GET /brands/me` at the store level (more complete than the `BrandService` cached model).

```dart
// Reuses BrandNameLocale and BrandName from vendor/data/models/brand_model.dart
// OR — since these are shared, promote BrandName types to core/network/models/

@JsonSerializable()
class BrandDetailModel {
  final String id;
  final BrandName name;
  final String? imageUrl;
  final String? logoUrl;
  final String? coverUrl;
  final String owner;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### `store/data/models/brand_category_model.dart`

Maps rows in `GET /brands/:brandId/categories`.

```dart
@JsonSerializable()
class CategoryLocaleContent {
  final String name;
  final String? description;
}

@JsonSerializable()
class CategoryContent {
  final CategoryLocaleContent en;
  final CategoryLocaleContent ar;
}

@JsonSerializable()
class BrandCategoryModel {
  final String id;
  final String slug;
  final CategoryContent content;
  final int productCount;
}

@JsonSerializable()
class BrandCategoriesData {
  final List<BrandCategoryModel> categories;
}

@JsonSerializable()
class BrandCategoriesApiResponse {
  final bool success;
  final BrandCategoriesData data;
}
```

### `store/data/models/update_brand_request_model.dart`

```dart
@JsonSerializable()
class UpdateBrandRequestModel {
  final BrandName? name;
  final BrandName? description;   // uses same locale structure
  final String? imageUrl;
  final String? logoUrl;
  final String? coverUrl;
  final List<String>? categoryIds;
}
```

---

## Reviews Feature

### `reviews/data/models/review_summary_model.dart`

```dart
@JsonSerializable()
class ReviewSummaryModel {
  final double averageRating;
  final int totalReviews;
  final Map<String, int> ratingDistribution; // keys "1"–"5"
}
```

### `reviews/data/models/reviews_pagination_model.dart`

```dart
@JsonSerializable()
class ReviewsPaginationModel {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int limit;
}
```

### `reviews/data/models/review_list_item_model.dart`

```dart
@JsonSerializable()
class ReviewUserModel {
  final String id;
  final String fullName;
}

@JsonSerializable()
class ReviewProductModel {
  final String id;
  final String name;
}

@JsonSerializable()
class ReviewListItemModel {
  final String id;
  final int rating;
  final String? comment;
  final ReviewUserModel user;
  final ReviewProductModel? product;   // present in brand reviews, absent in product-specific
  final DateTime createdAt;
  final DateTime updatedAt;
}

@JsonSerializable()
class ReviewsData {
  final ReviewSummaryModel summary;
  final List<ReviewListItemModel> reviews;
  final ReviewsPaginationModel pagination;
}

@JsonSerializable()
class ReviewsApiResponse {
  final bool success;
  final ReviewsData data;
}
```

---

## Returns / Issues Feature (Vendor Extension)

### `returns/data/models/vendor_issue_list_item_model.dart`

Maps rows in `GET /brands/:brandId/issues`.

```dart
@JsonSerializable()
class VendorIssueCustomerRef {
  final String id;
  final String fullName;
}

@JsonSerializable()
class VendorIssueListItemModel {
  final String id;
  final String ticketNumber;
  final IssueType type;             // reuse enum from constants.dart
  final IssueStatus status;         // reuse enum from constants.dart
  final String orderId;
  final String trackingId;
  final VendorIssueCustomerRef customer;
  final DateTime createdAt;
}

@JsonSerializable()
class VendorIssuesListData {
  final List<VendorIssueListItemModel> issues;
  final PaginationModel pagination;
}

@JsonSerializable()
class VendorIssuesListApiResponse {
  final bool success;
  final VendorIssuesListData data;
}
```

**Note**: `IssueDetailModel` and `UpdateIssueStatusRequestModel` already exist in `returns/data/models/` and are reused as-is for vendor issue detail and status update.

---

## Profile / Addresses Feature (Extension)

### `profile/data/models/address_model.dart`

Maps `GET /addresses` response rows.

```dart
@JsonSerializable()
class AddressModel {
  final String id;
  final String city;
  final String street;
  final String? buildingNumber;
  final String? floor;
  final bool isDefault;
}
```

### `profile/data/models/create_address_request_model.dart`

```dart
@JsonSerializable()
class CreateAddressRequestModel {
  final String city;
  final String street;
  final String? buildingNumber;
  final String? floor;
  final bool isDefault;
}
```

---

---

## Admin Vendor + Brand Creation (US8 — added 2026-06-19)

### `users/data/models/vendor_create_request_model.dart`

Payload for `POST /api/v1/admin/brand-owners`.

```dart
@JsonSerializable()
class VendorCreateRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final String phoneNumber;
  final UserGender gender;   // enum from constants.dart with @JsonValue
  final String dob;          // ISO date string: "1990-01-15"
}

@JsonSerializable()
class CreateBrandOwnerResponseModel {
  final String id;
  final String fullName;
  final String email;
}

@JsonSerializable()
class CreateBrandOwnerApiResponse {
  final bool success;
  final CreateBrandOwnerResponseModel data;
}
```

### `users/data/models/brand_create_request_model.dart`

Payload for `POST /api/v1/brands` (admin-initiated; English-only at creation).

```dart
// Import BrandName, BrandNameLocale from lib/core/network/models/brand_name_model.dart

@JsonSerializable()
class BrandCreateRequestModel {
  final BrandName name;           // populated en-only: BrandName(en: BrandNameLocale(name: storeName), ar: BrandNameLocale(name: ''))
  final BrandName? description;   // optional; same en-only pattern
  final String? logoUrl;          // from prior POST /uploads/images
  final List<String> categoryIds;
}
```

---

## Admin Categories Management (US10 — added 2026-06-19)

### `core/network/models/category_content_model.dart` (PROMOTED from store feature)

Shared by both `store/data/models/brand_category_model.dart` and the new categories feature.

```dart
@JsonSerializable()
class CategoryLocaleContent {
  final String? name;
  final String? description;
}

@JsonSerializable()
class CategoryContent {
  final CategoryLocaleContent en;
  final CategoryLocaleContent ar;
}
```

**Migration**: Remove the existing `CategoryLocaleContent` and `CategoryContent` definitions from
`lib/features/store/data/models/brand_category_model.dart` and replace with an import of the promoted
types from `lib/core/network/models/category_content_model.dart`.

### `categories/data/models/category_model.dart`

Maps rows from `GET /api/v1/categories` flat list.

```dart
@JsonSerializable()
class CategoryModel {
  final String id;
  final String slug;
  final CategoryContent content;  // import from lib/core/network/models/category_content_model.dart
  final int level;                // 0 = main category; > 0 = sub-category
  final String? parentId;         // null for main categories; parent's id for sub-categories
}

@JsonSerializable()
class CategoriesListData {
  final List<CategoryModel> categories;
  final PaginationModel pagination;  // reuse from lib/core/network/models/pagination_model.dart
}

@JsonSerializable()
class CategoriesListApiResponse {
  final bool success;
  final CategoriesListData data;
}
```

**Partition rule**: Client groups flat list into hierarchy without a second API call:
- Main categories: `categories.where((c) => c.level == 0)`
- Sub-categories by parent: `Map.fromEntries(mainCategories.map((m) => MapEntry(m.id, categories.where((c) => c.parentId == m.id).toList())))`

### `categories/data/models/category_request_model.dart`

CRUD payloads — used by stubbed Cubit methods until backend confirms endpoint paths.

```dart
@JsonSerializable()
class CreateCategoryRequestModel {
  final CategoryContent content;   // bilingual name + description
  final String slug;
  final String? parentId;          // null for main category; parent id for sub-category
}

@JsonSerializable()
class UpdateCategoryRequestModel {
  final CategoryContent? content;
  final String? slug;
}
```

---

## State Definitions — New (US8, US9, US10)

### UsersState additions (vendor+brand creation — US8)

```dart
  const factory UsersState.createVendorWithBrandLoading() = CreateVendorWithBrandLoading;
  const factory UsersState.createVendorWithBrandSuccess() = CreateVendorWithBrandSuccess;
  const factory UsersState.createVendorError({required String message}) = CreateVendorError;
  const factory UsersState.createBrandError({required String message}) = CreateBrandError;
```

### UsersState additions (vendor product delete — US9)

```dart
  const factory UsersState.vendorProductDeleteLoading() = VendorProductDeleteLoading;
  const factory UsersState.vendorProductDeleteSuccess() = VendorProductDeleteSuccess;
  const factory UsersState.vendorProductDeleteError({required String message}) = VendorProductDeleteError;
```

### CategoriesState (new — US10)

```dart
@freezed
class CategoriesState with _$CategoriesState {
  const factory CategoriesState.initial() = _Initial;

  // Paginated list fetch (errors surfaced via PagingController; state emitted on first-page error)
  const factory CategoriesState.fetchLoading() = CategoriesFetchLoading;
  const factory CategoriesState.fetchSuccess({required List<CategoryModel> categories}) = CategoriesFetchSuccess;
  const factory CategoriesState.fetchError({required String message}) = CategoriesFetchError;

  // Category create (stubbed until backend confirms)
  const factory CategoriesState.createLoading() = CategoryCreateLoading;
  const factory CategoriesState.createSuccess() = CategoryCreateSuccess;
  const factory CategoriesState.createError({required String message}) = CategoryCreateError;

  // Category update (stubbed)
  const factory CategoriesState.updateLoading() = CategoryUpdateLoading;
  const factory CategoriesState.updateSuccess() = CategoryUpdateSuccess;
  const factory CategoriesState.updateError({required String message}) = CategoryUpdateError;

  // Category delete (stubbed)
  const factory CategoriesState.deleteLoading() = CategoryDeleteLoading;
  const factory CategoriesState.deleteSuccess() = CategoryDeleteSuccess;
  const factory CategoriesState.deleteError({required String message}) = CategoryDeleteError;
}
```

---

## Entity Relationships

```
BrandService (session cache)
  └─ BrandModel (GET /brands/me)
       └─ id: String  ──────────────────────────────────────────────┐
                                                                     │ brandId
VendorDashboardCubit                                                 │
  ├─ BrandService.init() → GET /brands/me (first load only)         │
  ├─ VendorStatsData   ← GET /vendor/dashboard/stats                │
  └─ SalesChartData    ← GET /vendor/dashboard/sales-chart          │
                                                                     │
VendorOrdersCubit (concern groups in OrdersCubit)                   │
  ├─ VendorOrderListItem[]  ← GET /brands/«brandId»/orders ─────────┤
  ├─ VendorOrderDetailModel ← GET /brands/«brandId»/orders/:id ─────┤
  └─ status update          ← PATCH /brands/«brandId»/orders/:id ───┤
                                                                     │
ProductsCubit                                                        │
  ├─ ProductStatsModel  ← GET /vendor/dashboard/products-stats      │
  ├─ ProductListItem[]  ← GET /products?brandId=«brandId» ──────────┤
  ├─ ProductDetailModel ← GET /products/:productId                   │
  ├─ image upload loop  ← POST /uploads/images (UploadApiService)   │
  ├─ product CRUD       ← POST/PUT/DELETE /products                  │
  └─ variant CRUD       ← POST/PUT/DELETE /products/variants        │
                                                                     │
StoreCubit                                                           │
  ├─ BrandDetailModel   ← GET /brands/me (via BrandService)         │
  ├─ BrandCategoryModel[] ← GET /brands/«brandId»/categories ───────┤
  └─ update brand       ← PUT /brands/«brandId» ─────────────────────┤
                                                                     │
ReviewsCubit                                                         │
  ├─ ReviewsData        ← GET /brands/«brandId»/reviews ────────────┤
  ├─ ReviewsData        ← GET /products/:productId/reviews           │
  └─ delete review      ← DELETE /products/:productId/reviews/:id   │
                                                                     │
ReturnsCubit (vendor concern groups)                                 │
  ├─ VendorIssueListItem[] ← GET /brands/«brandId»/issues ──────────┘
  ├─ IssueDetailModel  ← GET /orders/:orderId/issues/:issueId
  └─ status update     ← PATCH /orders/:orderId/issues/:issueId/status

ProfileCubit (address concern groups)
  ├─ ProfileUserModel  ← GET /users/profile (existing)
  ├─ AddressModel[]    ← GET /addresses
  └─ CRUD              ← POST/PUT/DELETE /addresses/:addressId
```

---

## State Definitions — Summary

### VendorDashboardState (new)

```dart
@freezed
class VendorDashboardState with _$VendorDashboardState {
  const factory VendorDashboardState.initial() = _Initial;

  // BrandService init
  const factory VendorDashboardState.brandInitLoading() = VendorBrandInitLoading;
  const factory VendorDashboardState.brandInitSuccess() = VendorBrandInitSuccess;
  const factory VendorDashboardState.brandInitError({required String message}) = VendorBrandInitError;

  // Stats
  const factory VendorDashboardState.statsLoading() = VendorStatsLoading;
  const factory VendorDashboardState.statsSuccess(VendorStatsData stats) = VendorStatsSuccess;
  const factory VendorDashboardState.statsError({required String message}) = VendorStatsError;

  // Sales chart
  const factory VendorDashboardState.chartLoading() = VendorChartLoading;
  const factory VendorDashboardState.chartSuccess(SalesChartData chart) = VendorChartSuccess;
  const factory VendorDashboardState.chartError({required String message}) = VendorChartError;
}
```

### OrdersState additions (vendor concern groups)

```dart
  // Vendor Orders list
  const factory OrdersState.vendorOrdersLoading() = VendorOrdersLoading;
  const factory OrdersState.vendorOrdersSuccess(List<VendorOrderListItem> orders, PaginationModel pagination) = VendorOrdersSuccess;
  const factory OrdersState.vendorOrdersError({required String message}) = VendorOrdersError;

  // Vendor Order detail
  const factory OrdersState.vendorOrderDetailLoading() = VendorOrderDetailLoading;
  const factory OrdersState.vendorOrderDetailSuccess(VendorOrderDetailModel order) = VendorOrderDetailSuccess;
  const factory OrdersState.vendorOrderDetailError({required String message}) = VendorOrderDetailError;

  // Vendor Order status update (item-level, non-blocking)
  const factory OrdersState.vendorOrderStatusLoading() = VendorOrderStatusLoading;
  const factory OrdersState.vendorOrderStatusSuccess() = VendorOrderStatusSuccess;
  const factory OrdersState.vendorOrderStatusError({required String message}) = VendorOrderStatusError;
```

### ProductsState (new)

```dart
@freezed
class ProductsState with _$ProductsState {
  const factory ProductsState.initial() = _Initial;

  // Stats card
  const factory ProductsState.statsLoading() = ProductStatsLoading;
  const factory ProductsState.statsSuccess(ProductStatsModel stats) = ProductStatsSuccess;
  const factory ProductsState.statsError({required String message}) = ProductStatsError;

  // Product list
  const factory ProductsState.listLoading() = ProductListLoading;
  const factory ProductsState.listSuccess(List<ProductListItem> products, PaginationModel pagination) = ProductListSuccess;
  const factory ProductsState.listError({required String message}) = ProductListError;

  // Product detail (edit mode pre-fill)
  const factory ProductsState.detailLoading() = ProductDetailLoading;
  const factory ProductsState.detailSuccess(ProductDetailModel product) = ProductDetailSuccess;
  const factory ProductsState.detailError({required String message}) = ProductDetailError;

  // Image upload (aggregate all concurrent uploads)
  const factory ProductsState.uploadLoading() = ProductUploadLoading;
  const factory ProductsState.uploadSuccess(List<String> urls) = ProductUploadSuccess;
  const factory ProductsState.uploadError({required String message}) = ProductUploadError;

  // Product save (create or update)
  const factory ProductsState.saveLoading() = ProductSaveLoading;
  const factory ProductsState.saveSuccess() = ProductSaveSuccess;
  const factory ProductsState.saveError({required String message}) = ProductSaveError;

  // Product delete
  const factory ProductsState.deleteLoading() = ProductDeleteLoading;
  const factory ProductsState.deleteSuccess() = ProductDeleteSuccess;
  const factory ProductsState.deleteError({required String message}) = ProductDeleteError;

  // Variant CRUD
  const factory ProductsState.variantSaveLoading() = VariantSaveLoading;
  const factory ProductsState.variantSaveSuccess() = VariantSaveSuccess;
  const factory ProductsState.variantSaveError({required String message}) = VariantSaveError;
  const factory ProductsState.variantDeleteLoading() = VariantDeleteLoading;
  const factory ProductsState.variantDeleteSuccess() = VariantDeleteSuccess;
  const factory ProductsState.variantDeleteError({required String message}) = VariantDeleteError;
}
```

### StoreState (new)

```dart
@freezed
class StoreState with _$StoreState {
  const factory StoreState.initial() = _Initial;

  // Profile load
  const factory StoreState.profileLoading() = StoreProfileLoading;
  const factory StoreState.profileSuccess(BrandDetailModel brand) = StoreProfileSuccess;
  const factory StoreState.profileError({required String message}) = StoreProfileError;

  // Categories load
  const factory StoreState.categoriesLoading() = StoreCategoriesLoading;
  const factory StoreState.categoriesSuccess(List<BrandCategoryModel> categories) = StoreCategoriesSuccess;
  const factory StoreState.categoriesError({required String message}) = StoreCategoriesError;

  // Profile update
  const factory StoreState.updateLoading() = StoreUpdateLoading;
  const factory StoreState.updateSuccess() = StoreUpdateSuccess;
  const factory StoreState.updateError({required String message}) = StoreUpdateError;
}
```

### ReviewsState (new)

```dart
@freezed
class ReviewsState with _$ReviewsState {
  const factory ReviewsState.initial() = _Initial;

  // Brand reviews list (with summary)
  const factory ReviewsState.brandReviewsLoading() = BrandReviewsLoading;
  const factory ReviewsState.brandReviewsSuccess(ReviewsData data) = BrandReviewsSuccess;
  const factory ReviewsState.brandReviewsError({required String message}) = BrandReviewsError;

  // Product review detail
  const factory ReviewsState.productReviewsLoading() = ProductReviewsLoading;
  const factory ReviewsState.productReviewsSuccess(ReviewsData data) = ProductReviewsSuccess;
  const factory ReviewsState.productReviewsError({required String message}) = ProductReviewsError;

  // Review delete (item-level)
  const factory ReviewsState.deleteLoading() = ReviewDeleteLoading;
  const factory ReviewsState.deleteSuccess() = ReviewDeleteSuccess;
  const factory ReviewsState.deleteError({required String message}) = ReviewDeleteError;
}
```

### ReturnsState additions (vendor concern groups)

```dart
  // Vendor brand issues list
  const factory ReturnsState.vendorIssuesLoading() = VendorIssuesLoading;
  const factory ReturnsState.vendorIssuesSuccess(List<VendorIssueListItemModel> issues, PaginationModel pagination) = VendorIssuesSuccess;
  const factory ReturnsState.vendorIssuesError({required String message}) = VendorIssuesError;
```

### ProfileState additions (address concern groups)

```dart
  // Addresses list
  const factory ProfileState.addressesLoading() = AddressesLoading;
  const factory ProfileState.addressesSuccess(List<AddressModel> addresses) = AddressesSuccess;
  const factory ProfileState.addressesError({required String message}) = AddressesError;

  // Address save (create or update)
  const factory ProfileState.addressSaveLoading() = AddressSaveLoading;
  const factory ProfileState.addressSaveSuccess() = AddressSaveSuccess;
  const factory ProfileState.addressSaveError({required String message}) = AddressSaveError;

  // Address delete
  const factory ProfileState.addressDeleteLoading() = AddressDeleteLoading;
  const factory ProfileState.addressDeleteSuccess() = AddressDeleteSuccess;
  const factory ProfileState.addressDeleteError({required String message}) = AddressDeleteError;
```
