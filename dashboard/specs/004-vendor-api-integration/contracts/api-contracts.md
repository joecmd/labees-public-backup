# API Contracts Reference: Vendor API Integration

**Source**: `report/used/mobile-dashboard-api-contracts v4.0.md`  
**Status**: All vendor endpoints are `confirmed` in the backend codebase.  
**Base URL**: `https://<host>/api/v1` — defined as `ApiConstants.baseUrl`

---

## Vendor Dashboard Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/vendor/dashboard/stats` | `brand_owner` | Dashboard stats (totalSales, totalOrders, totalRevenue, avgRating, returnCount) | VendorDashboardCubit |
| `GET` | `/vendor/dashboard/sales-chart` | `brand_owner` | Sales chart data (date, sales, orderCount) | VendorDashboardCubit |
| `GET` | `/vendor/dashboard/products-stats` | `brand_owner` | Product stats (totalProducts, lowStockProducts, etc.) | ProductsCubit |
| `GET` | `/brands/me` | `brand_owner` | Get authenticated vendor's brand | BrandService |

**Query params for stats/chart**: `period` (optional) — `daily`, `weekly`, `monthly`, `yearly`. Default: `monthly`.

---

## Vendor Orders Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/brands/:brandId/orders` | `brand_owner` | Paginated order list | OrdersCubit |
| `GET` | `/brands/:brandId/orders/:orderId` | `brand_owner` | Order detail with timeline | OrdersCubit |
| `PATCH` | `/brands/:brandId/orders/:orderId/status` | `brand_owner` | Advance order status | OrdersCubit |

**List query params**: `page`, `limit`, `status` (OrderStatus enum value), `search`, `sort`  
**Valid vendor transitions**: `pending → preparing`, `preparing → out_for_delivery`  
**Request body**: `{ "status": "preparing" }`

---

## Products Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/products` | public | Product list (filtered by brandId, categoryId, search) | ProductsCubit |
| `GET` | `/products/:productId` | public | Product detail (for edit mode pre-fill) | ProductsCubit |
| `POST` | `/products` | `brand_owner` | Create product | ProductsCubit |
| `PUT` | `/products/:productId` | `brand_owner` | Update product | ProductsCubit |
| `DELETE` | `/products/:productId` | `brand_owner` | Delete product | ProductsCubit |
| `POST` | `/products/variants` | `brand_owner` | Add variant | ProductsCubit |
| `PUT` | `/products/variants` | `brand_owner` | Update variant | ProductsCubit |
| `DELETE` | `/products/variants` | `brand_owner` | Delete variant | ProductsCubit |
| `GET` | `/categories` | public | Category list (for category picker) | ProductsCubit |
| `POST` | `/uploads/images` | `brand_owner` | Upload product image | ProductsCubit (via UploadApiService) |

**Product list query params**: `page`, `limit`, `brandId`, `categoryId`, `search`, `inStock`  
**Variant request body**: `{ "productId": "...", "variant": { "size": "L", "color": "Navy", "colorHex": "#001F5B", "stock": 20, "sku": "..." } }`

---

## Store Profile Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/brands/me` | `brand_owner` | Load brand profile (via BrandService) | StoreCubit |
| `GET` | `/brands/:brandId/categories` | public | Assigned main categories | StoreCubit |
| `PUT` | `/brands/:brandId` | `brand_owner` | Update brand profile | StoreCubit |
| `POST` | `/uploads/images` | `brand_owner` | Upload logo/cover | StoreCubit (via UploadApiService) |

**Update request body**: `{ "name": { "en": {...}, "ar": {...} }, "description": {...}, "imageUrl": "...", "logoUrl": "...", "coverUrl": "...", "categoryIds": ["..."] }`  
**Error**: 422 if removing a category that has linked products — surface via AppNotifications.showError()

---

## Reviews Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/brands/:brandId/reviews` | `brand_owner` | Brand reviews with summary | ReviewsCubit |
| `GET` | `/products/:productId/reviews` | public | Per-product reviews with ratingDistribution | ReviewsCubit |
| `DELETE` | `/products/:productId/reviews/:reviewId` | `brand_owner` | Delete review | ReviewsCubit |

**Brand reviews query params**: `page`, `limit`, `productId`, `rating` (1-5), `search`  
**Pagination shape** (reviews only): `{ currentPage, totalPages, totalItems, limit }` — distinct from standard `{ page, limit, total, totalPages }`

---

## Returns / Issues Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/brands/:brandId/issues` | `brand_owner` | Vendor brand issues list | ReturnsCubit |
| `GET` | `/orders/:orderId/issues/:issueId` | `brand_owner` | Issue detail | ReturnsCubit |
| `PATCH` | `/orders/:orderId/issues/:issueId/status` | `brand_owner` | Update issue status | ReturnsCubit |

**Issues list query params**: `page`, `limit`, `status` (IssueStatus enum), `type` (IssueType enum)  
**Valid vendor transitions**: `submitted → under_review`, `under_review → resolved`, `under_review → rejected`  
**Request body**: `{ "status": "under_review" }`

---

## Profile / Addresses Endpoints

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `GET` | `/users/profile` | any auth | Load profile (already implemented) | ProfileCubit |
| `PUT` | `/users/profile` | any auth | Update profile (already implemented) | ProfileCubit |
| `POST` | `/auth/change-password` | any auth | Change password (already implemented) | ProfileCubit |
| `GET` | `/addresses` | any auth | List vendor addresses | ProfileCubit |
| `POST` | `/addresses` | any auth | Create address | ProfileCubit |
| `PUT` | `/addresses/:addressId` | any auth | Update address | ProfileCubit |
| `DELETE` | `/addresses/:addressId` | any auth | Delete address | ProfileCubit |
| `POST` | `/uploads/images` | any auth | Upload avatar (already implemented) | ProfileCubit (via UploadApiService) |

---

## Shared / Upload

| Method | Path | Auth | Purpose | Used By |
|--------|------|------|---------|---------|
| `POST` | `/uploads/images` | any auth | Upload single image, returns `{ fileId, url }` | ProductsCubit, StoreCubit, ProfileCubit |

**Request**: `multipart/form-data` with field `image` (file)  
**Response**: `{ "success": true, "data": { "fileId": "...", "url": "https://cdn.labees.com/..." } }`

---

---

## Admin Vendor + Brand Creation Endpoints (US8 — added 2026-06-19)

| Method | Path | Auth | Purpose | Cubit |
|--------|------|------|---------|-------|
| `POST` | `/admin/brand-owners` | `admin` | Create vendor user account | UsersCubit |
| `POST` | `/brands` | `admin \| brand_owner` | Create brand (store) linked to vendor | UsersCubit |

**`POST /admin/brand-owners` request body**:
```json
{
  "fullName": "Ahmed Hassan",
  "email": "ahmed@example.com",
  "password": "Password123!",
  "confirmPassword": "Password123!",
  "phoneNumber": "+201234567890",
  "gender": "male",
  "dob": "1990-01-15"
}
```
**`POST /admin/brand-owners` response** (on success):
```json
{ "success": true, "data": { "id": "vendor-uuid", "fullName": "Ahmed Hassan", "email": "ahmed@example.com" } }
```
**Error**: 400 if email already in use — surface via `AppNotifications.showError()`; DO NOT call `POST /brands`.

**`POST /brands` request body** (English-only at admin creation time; Arabic filled by vendor later):
```json
{
  "name": { "en": { "name": "My Store" } },
  "description": { "en": { "name": "Store description" } },
  "logoUrl": "https://cdn.labees.com/logo.jpg",
  "categoryIds": ["cat-uuid-1", "cat-uuid-2"]
}
```
**Error**: If `POST /brands` fails after vendor creation succeeded — surface via `AppNotifications.showError()` with a "Retry Brand Creation" action button; tapping it re-attempts `POST /brands` only.

---

## Admin Product Delete from Vendor Context (US9 — added 2026-06-19)

| Method | Path | Auth | Purpose | Service |
|--------|------|------|---------|---------|
| `DELETE` | `/products/:productId` | `admin \| brand_owner` | Delete product (admin context) | AdminApiService |

**Note**: Same endpoint as `ProductsApiService.deleteProduct` — admin auth grants same permission. Called from `UsersCubit` via `AdminApiService` to avoid cross-feature import from `products` feature.

**Error**: 422 if product is part of active orders — surface via `AppNotifications.showError()` with the server's reason; row remains in VendorProductsTable.

---

## Admin Categories Endpoints (US10 — added 2026-06-19)

| Method | Path | Auth | Status | Purpose | Cubit |
|--------|------|------|--------|---------|-------|
| `GET` | `/categories` | public | ✅ Confirmed | Paginated flat list of all categories (main + sub) | CategoriesCubit |
| `POST` | `/admin/categories` | `admin` | ⚠️ Assumed — awaiting confirmation | Create category | CategoriesCubit (stubbed) |
| `PUT` | `/admin/categories/:categoryId` | `admin` | ⚠️ Assumed — awaiting confirmation | Update category | CategoriesCubit (stubbed) |
| `DELETE` | `/admin/categories/:categoryId` | `admin` | ⚠️ Assumed — awaiting confirmation | Delete category | CategoriesCubit (stubbed) |

**`GET /categories` query params**: `page` (int, default 1), `limit` (int, default 20)  
**`GET /categories` response shape**:
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "cat-uuid",
        "slug": "fashion",
        "content": {
          "en": { "name": "Fashion", "description": "All fashion items" },
          "ar": { "name": "موضة", "description": "جميع الموضة" }
        },
        "level": 0,
        "parentId": null
      },
      {
        "id": "sub-uuid",
        "slug": "mens-fashion",
        "content": { "en": { "name": "Men's Fashion" }, "ar": { "name": "موضة رجالية" } },
        "level": 1,
        "parentId": "cat-uuid"
      }
    ],
    "pagination": { "page": 1, "limit": 20, "total": 45, "totalPages": 3 }
  }
}
```

**CRUD assumed request body** (POST create / PUT update):
```json
{
  "content": {
    "en": { "name": "Fashion", "description": "All fashion items" },
    "ar": { "name": "موضة", "description": "جميع الموضة" }
  },
  "slug": "fashion",
  "parentId": null
}
```
Sub-category creation: set `parentId` to the parent main category's `id`.

**CRUD stubs**: All three CRUD Cubit methods are implemented but body-stubbed with `// TODO(#categories-crud): awaiting backend confirmation of admin category CRUD endpoints` until the backend team confirms endpoint availability.

**Category removal error**: If admin tries to delete a category that still has products, backend returns 422 — surface via `AppNotifications.showError()`.

---

## Error Response Format (Universal)

```json
{ "success": false, "message": "Descriptive error message" }
```

| Code | Meaning |
|------|---------|
| 400 | Validation error |
| 401 | Missing/invalid token → handled globally by DioClient 401 interceptor |
| 403 | Insufficient permissions |
| 404 | Not found |
| 422 | Business rule violation (e.g., category removal with linked products) |
| 500 | Server error |
