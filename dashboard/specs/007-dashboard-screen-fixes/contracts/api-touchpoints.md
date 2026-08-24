# API Touchpoints — Dashboard Screen Fixes

**No new endpoints are introduced.** Every endpoint this feature relies on already exists in the
Retrofit services. The work is wiring existing params/operations into the UI. This document records
the exact existing contracts each requirement depends on, so implementation does not invent new ones.

## Reviews (`reviews_api_service.dart`) — FR-043

Already supports the `rating` query param on both review fetches:

```dart
@GET('/brands/{brandId}/reviews')
Future<ReviewsApiResponse> getBrandReviews(@Path('brandId') String brandId, {
  @Query('page') int? page, @Query('limit') int? limit,
  @Query('productId') String? productId,
  @Query('rating') int? rating,        // 1–5; OMIT for "All Reviews"
  @Query('search') String? search,
});

@GET('/products/{productId}/reviews')
Future<ReviewsApiResponse> getProductReviews(@Path('productId') String productId, {
  @Query('page') int? page, @Query('limit') int? limit,
  @Query('rating') int? rating,        // 1–5; OMIT for "All Reviews"
});
```

**Action**: Thread `rating` from the Product Reviews **list** screen filter → `ReviewsCubit` →
existing fetch call. No service change required.

## Returns (`returns_api_service.dart`) — FR-032, FR-033, FR-042

Admin and vendor fetches already exist with **identical request/response shapes**, differing only by
path:

```dart
@GET(ReturnsApi.issues)            // admin
Future<IssueListApiResponse> getIssues({...status, type, search...});

@GET(ReturnsApi.vendorBrandIssues) // vendor — same shape, vendor-scoped path
Future<VendorIssuesListApiResponse> getBrandIssues(@Path('brandId') String brandId, {...});
```

**Action**: UI parity only. The `status` query/field stays in the contract but is **omitted from the
UI** (commented out). Badge renders `IssueType`. The `updateIssueStatus` PATCH stays in the service but
the vendor screen's status-advance buttons that call it are commented out (FR-042).

## Products (`products_api_service.dart`) — FR-020…FR-026, FR-038…FR-041

All product CRUD, categories, and variant endpoints already exist:

```dart
@GET(ProductsApi.products)        getProducts({brandId, page, limit, categoryId, search});
@POST(ProductsApi.products)       createProduct(CreateProductRequestModel);   // "Add Product"
@PUT(ProductsApi.productDetail)   updateProduct(productId, CreateProductRequestModel); // "Save Changes"
@DELETE(ProductsApi.productDetail) deleteProduct(productId);
@GET(ProductsApi.categories)      getCategories();   // filter client-side to selected collection's subcategories
@POST/@PUT/@DELETE productVariants (color options / variants)
```

**Action**:
- Add/Edit Product: capture all inputs into `CreateProductRequestModel` + variant models; call
  create vs update by mode; primary button label "Add Product" (create) / "Save Changes" (edit).
- Subcategory scoping (FR-023): filter `getCategories()` result by the selected collection (parent) id.
- Manage Products listing/search/filter (FR-038, FR-041): use `getProducts` with `categoryId`/`search`,
  rendered via `AppTable` + pagination row.

## Image / Logo Upload — FR-020, FR-031, FR-047

**Action**: Reuse the app's existing file-picker + upload helper (located during implementation). No new
upload endpoint defined here; wire the resulting URL/id into `CreateProductRequestModel` (product image)
and `update_brand_request_model.dart` (store logo). On failure, surface an error and keep the previous
image (spec edge case).

## Profile / Customer / Vendor updates — FR-004, FR-005

**Action**: Existing update endpoints (`profile`, `customer_detail`, `vendor_detail` services) are
unchanged. The success response/refreshed model must repopulate on-screen fields. Customer order-history
fetch must fire exactly once per request (FR-007) — fix the duplicate-trigger, not the contract.

---

**Summary**: 0 new endpoints, 0 new request/response models. All requirements are satisfied by wiring
existing service methods and params into corrected UI flows.
