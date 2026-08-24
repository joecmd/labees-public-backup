# API Integration Guide — Labees Dashboard

**Purpose:** Implementation reference for wiring confirmed backend endpoints into the dashboard UI.  
**Base URL:** `https://<host>/api/v1`  
**Last updated:** 2026-06-13

---

## Source of Truth

**Use `report/mobile-dashboard-api-contracts.md` as the sole source of truth for what is implemented.**

Do not use `report/DASHBOARD_API_REQUIREMENTS.md` to decide what to implement. The requirements file's status column (`✅ Available`, `⚠️ Partial`, `📋 Contracted`, `❌ No Contract`) is stale — many items it still marks as `📋 Contracted` are already confirmed in the contracts file. The requirements file is useful only for understanding which widget or screen needs which data. For implementation status, always go to the contracts file.

---

## Do Not Implement — Hard Stop

The following features have **no contract**. Do not create any Retrofit method, model, cubit call, or repository method for them. Do not leave placeholder or TODO code. Disable or hide the UI control entirely and move on.

| Feature | Affects | Reason |
|---|---|---|
| Stock filter chip | `ManageProductsScreen` | `?inStock=` param not in contracts |
| Reviews text search bar | `ProductsReviewsScreen` | `?search=` param not in contracts |
| Add / edit / delete store sections | `EditStoreProfileScreen` | `POST/PUT/DELETE /brands/:brandId/sections` not in contracts |
| Standalone vendor returns list | `ProcessReturnsScreen` (vendor) | `GET /brands/:brandId/issues` not in contracts |
| Two-step OTP verify UX | `VerifyOtpScreen` | No standalone `verify-otp` endpoint — implement as combined reset form only |

These correspond to the `⚠️ Partial` and `❌ No Contract` rows in the requirements file that are still unresolved. When you encounter a widget that depends on one of these, hide it — do not mock it, do not stub it, do not leave it visible but broken.

---

## Auth Header

All authenticated endpoints require:
```
Authorization: Bearer <accessToken>
```
Store the token via `SharedPrefHelper` after login/register. Never hardcode or pass inline.

---

## Role Routing

After login, use `data.user.role` from the response to route:

| Role | Destination |
|---|---|
| `admin` / `super_admin` | Admin Dashboard |
| `brand_owner` | Vendor Dashboard |
| `customer` | Customer App (out of scope for this dashboard) |

---

## Critical Dependency: Vendor `brandId`

Many vendor endpoints require a `brandId` path param. The vendor does **not** receive this at login.

**Flow:** On vendor app init, call `GET /api/v1/brands/me` → extract `data.brand.id` → store it → use it in all subsequent vendor calls.

Endpoints that need `brandId`:
- `GET /brands/:brandId/orders`
- `GET /brands/:brandId/orders/:orderId`
- `PATCH /brands/:brandId/orders/:orderId/status`
- `PUT /brands/:brandId`
- `GET /brands/:brandId/categories`
- `GET /brands/:brandId/products`
- `GET /brands/:brandId/reviews`

---

## Image Upload Flow

Used for: avatar, brand logo/cover, product images.

1. `POST /api/v1/uploads/images` — multipart/form-data, field name: `image`
2. Get `data.url` from response
3. Pass that URL to the relevant update endpoint (`avatarUrl`, `imageUrl`, `logoUrl`, `coverUrl`)

Never pass a local file path directly to profile/brand/product endpoints.

---

## Pagination Pattern

All list endpoints follow the same shape:

```json
{
  "data": {
    "<items>": [...],
    "pagination": { "page": 1, "limit": 10, "total": 100, "totalPages": 10 }
  }
}
```

Use `infinite_scroll_pagination` (`PagingController`) for all unbounded lists. The Cubit owns the `PagingController` and disposes it in `close()`.

---

## Error Handling

All endpoints return errors in:
```json
{ "success": false, "message": "..." }
```
Or for validation:
```json
{ "success": false, "message": "Validation failed", "errors": [{ "field": "...", "message": "..." }] }
```

Use `ApiErrorHandler` → `Either<ApiErrorModel, T>`. Always use `result.fold(...)`. Never bare `try/catch`.

---

## Screens — Implementation Status

### AUTH

#### LoginScreen — ✅ Fully Implementable
- `POST /api/v1/auth/login` — public
- Use `data.user.role` for routing, `data.token` for storage

#### CreateAccountScreen — ✅ Fully Implementable
- `POST /api/v1/auth/register` — public
- Always creates `customer` role. Not for admin/vendor creation.

#### ResetPasswordScreen — ✅ Fully Implementable
- `POST /api/v1/auth/forget-password` — body: `{ phoneNumber }`
- Dev OTP is hardcoded: `314159`

#### VerifyOtpScreen + NewPasswordScreen — ⚠️ Partial
- **No standalone verify endpoint.** Use `POST /api/v1/auth/reset-password` as combined verify + reset.
- Body: `{ phoneNumber, otp, newPassword, confirmPassword }`
- **Disable:** Two-step UX (verify first, then show password form). Implement as single combined form instead.

#### Change Password — ✅ Fully Implementable
- `POST /api/v1/auth/change-password` — auth required
- Body: `{ currentPassword, newPassword }`

---

### ADMIN

#### AdminDashboardScreen — ✅ Fully Implementable
- `GET /api/v1/admin/dashboard/stats?period=monthly` → feeds `DashboardStatCard` widgets
  - Response fields: `totalUsers`, `totalOrders`, `totalRevenue`, `activeVendors`, `statusBreakdown[]`
- `GET /api/v1/admin/dashboard/sales-chart?period=monthly` → feeds `SalesPerformanceChart`
  - Response fields: `data[].date`, `data[].sales`, `data[].orderCount`
- `period` param values: `daily`, `weekly`, `monthly`, `yearly`

#### UsersManagementScreen — ✅ Fully Implementable
- `GET /api/v1/admin/users` → `AppTable` widget
  - Params: `page`, `limit`, `role` (`customer`|`brand_owner`|`admin`), `search` (fullName/email/phone)
- `GET /api/v1/admin/users/stats` → `AppStatCard` widgets
  - Response fields: `totalCustomers`, `totalBrandOwners`, `newRegistrations`, `growthPercentage`

#### AddNewUserScreen — ✅ Fully Implementable
| User type | Endpoint |
|---|---|
| Vendor | `POST /api/v1/admin/brand-owners` |
| Customer | `POST /api/v1/auth/register` (hardcodes `customer` role) |
| Admin | `POST /api/v1/admin/users` with `"role": "admin"` in body |

#### VendorDetailsScreen — ✅ Fully Implementable
- `GET /api/v1/admin/brand-owners/:brandOwnerId` → `VendorDetailInfoPanel`
  - Response includes `brandId` and `brand` — extract `brandId` here to pass to products endpoint
- `GET /api/v1/admin/brand-owners/:brandOwnerId/stats` → `VendorDetailStatCard`
  - Fields: `totalOrders`, `totalRevenue`, `totalProducts`, `avgRating`, `returnCount`
- `GET /api/v1/brands/:brandId/products` → `VendorProductsTable`
- `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue?period=monthly` → `VendorPerformanceCard`
  - Fields: `data[].date`, `data[].revenue`, `data[].orderCount`
- `PUT /api/v1/admin/brand-owners/:brandOwnerId` — update
- `DELETE /api/v1/admin/brand-owners/:brandOwnerId` — delete

#### CustomerDetailsScreen — ✅ Fully Implementable
- `GET /api/v1/admin/customers/:customerId` → `CustomerInfoCard`
  - Fields: full profile + `totalOrders`, `totalSpent`
- `GET /api/v1/admin/customers/:customerId/stats` → stat cards
  - Fields: `ordersByStatus`, `avgOrderValue`, `totalReturns`
- `GET /api/v1/admin/customers/:customerId/orders?page&limit&status` → `CustomerOrderHistoryTable`
- `GET /api/v1/admin/customers/:customerId/activity` → `CustomerActivityInsightsCard`
  - Fields: `activities[].type`, `activities[].description`, `activities[].timestamp`
  - Types: `order_placed`, `review_added`
- `PUT /api/v1/admin/customers/:customerId` — update
- `DELETE /api/v1/admin/customers/:customerId` — delete

#### AdminOrdersManagementScreen — ✅ Fully Implementable
- `GET /api/v1/admin/orders` → `AppTable`
  - Params: `page`, `limit`, `status`, `search` (customer name or tracking ID), `sort` (e.g. `createdAt_desc`, `total_asc`)
- `GET /api/v1/admin/orders/stats?period=monthly` → `AppStatCard`
  - Fields: `ordersByStatus`, `averageOrderValue`, `totalRevenue`, `comparison.growthPercentage`
- **Route ordering note:** Backend declares `/orders/stats` and `/orders/issues` before `/:orderId` — no action needed on frontend.

#### OrderDetailsScreen (Admin) — ✅ Fully Implementable
- `GET /api/v1/admin/orders/:orderId` — single call covers everything
  - Customer info, items, shipping address, payment totals, `timeline[]`
- `PATCH /api/v1/admin/orders/:orderId/status` — body: `{ "status": "preparing" }`
- Valid transitions: `pending→preparing|cancelled`, `preparing→out_for_delivery|cancelled`, `out_for_delivery→delivered`, `cancellation_requested→cancelled`

#### ProcessReturnsScreen (Admin) — ✅ Fully Implementable
- `GET /api/v1/admin/orders/issues` → `ReturnCard` list
  - Params: `page`, `limit`, `status` (`submitted`|`under_review`|`resolved`|`rejected`), `type`
  - Fields per item: `ticketNumber`, `type`, `status`, `orderId`, `trackingId`, `customer`
- `GET /api/v1/orders/:orderId/issues/:issueId` → `ReturnDetailCard`
  - Fields: `ticketNumber`, `type`, `status`, `resolution`, `notes`, `attachmentUrls[]`, `orderItem`
- `PATCH /api/v1/orders/:orderId/issues/:issueId/status`
  - Body: `{ "status": "under_review", "adminNote": "..." }`
  - Transitions: `submitted→under_review|rejected`, `under_review→resolved|rejected`

#### AdminSystemSettingsScreen — ✅ Fully Implementable
- `GET /api/v1/admin/settings` → form fields
  - Fields: `shippingFee`, `freeShippingThreshold`, `taxPercent`, `supportPhone`, `supportEmail`
- `PATCH /api/v1/admin/settings` — `super_admin` only; `admin` role gets 403
- `PATCH /api/v1/admin/settings/payment-methods`
  - Body: `{ "methods": [{ "type": "credit_card", "enabled": true }, ...] }`
- `PATCH /api/v1/admin/settings/notifications`
  - Body: `{ "channels": { "email": true, "push": true, "sms": false }, "templates": { ... } }`

#### EditProfileScreen (Admin) — ✅ Fully Implementable
- `GET /api/v1/users/profile` → `ProfileInformationSection`
- `PUT /api/v1/users/profile` — fields: `fullName`, `phoneNumber`, `dob`, `gender`, `avatarUrl`
- Avatar: upload via `POST /uploads/images` → use returned `url` as `avatarUrl`
- `GET /api/v1/addresses` → `ManageAddressesSection`
- `POST /api/v1/auth/change-password` → `ChangePasswordSection`

---

### VENDOR

#### VendorDashboardScreen — ✅ Fully Implementable
- `GET /api/v1/vendor/dashboard/stats?period=monthly`
  - Fields: `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount`
  - Scoped to authenticated vendor automatically — no `brandId` needed
- `GET /api/v1/vendor/dashboard/sales-chart?period=monthly`
  - Fields: `data[].date`, `data[].sales`, `data[].orderCount`

#### VendorOrdersScreen — ✅ Fully Implementable
- `GET /api/v1/brands/:brandId/orders`
  - Params: `page`, `limit`, `status`, `search`, `sort`
  - Each item includes `previewItem` (first product image/name), `itemCount`, `total`, `customer`

#### OrderDetailsScreen (Vendor) — ✅ Fully Implementable
- `GET /api/v1/brands/:brandId/orders/:orderId`
  - Includes `items[]`, `customer`, `shippingAddress`, `subtotal`, `shippingCost`, `total`, `timeline[]`
- `PATCH /api/v1/brands/:brandId/orders/:orderId/status`
  - Vendor transitions only: `pending→preparing`, `preparing→out_for_delivery`

#### ManageProductsScreen — ⚠️ Partial
- `GET /api/v1/products?brandId=:brandId&page&limit&search&categoryId` → `ProductListingTable`
- `GET /api/v1/vendor/dashboard/products-stats` → `ProductSummaryCard`
  - Fields: `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `topSelling[]`, `averageRating`
- **Disable:** Stock filter chip — `?inStock=` param has no contract. Hide or show as "coming soon".

#### AddEditProductScreen — ✅ Fully Implementable
- `POST /api/v1/products` — create
- `GET /api/v1/products/:productId` — fetch for edit mode
- `PUT /api/v1/products/:productId` — update
- `DELETE /api/v1/products/:productId` — delete
- `POST /api/v1/uploads/images` — image upload (get `url`, include in product payload)
- `POST /api/v1/products/variants` — body: `{ productId, variant: { size, color, colorHex, stock, sku } }`
- `PUT /api/v1/products/variants` — edit variant
- `DELETE /api/v1/products/variants` — delete variant
- `GET /api/v1/categories?page&limit` → `AddProductCategoryCard` — public, no auth needed
  - Use `content.en.name` or `content.ar.name` based on locale

#### StoreProfileScreen — ✅ Fully Implementable
- `GET /api/v1/brands/me` → `StoreProfileHero`
- `GET /api/v1/brands/:brandId/categories` → `BrandCategoriesTabBar`
- `GET /api/v1/brands/:brandId/products?page&limit&categoryId` → product grid

#### EditStoreProfileScreen — ⚠️ Partial
- `GET /api/v1/brands/me` — pre-populate form
- `PUT /api/v1/brands/:brandId` — accepts `name`, `description`, `imageUrl`, `logoUrl`, `coverUrl`
- Asset upload: `POST /uploads/images` → use `url` as `imageUrl`/`logoUrl`/`coverUrl`
- `GET /api/v1/brands/:brandId/categories` → `StoreSectionsGroup`
- **Disable:** Add/edit/delete sections — `POST/PUT/DELETE /brands/:brandId/sections` not contracted. Hide section management controls entirely.

#### ProductsReviewsScreen — ⚠️ Partial
- `GET /api/v1/brands/:brandId/reviews` → `ProductReviewTable`
  - Params: `page`, `limit`, `productId` (filter by product), `rating` (1–5)
  - Response includes `summary.averageRating`, `summary.ratingDistribution`, `reviews[]` (each with `product` field)
- **Disable:** Text search bar — `?search=` param has no contract. Hide `ProductsReviewsSearchBar` or render it disabled.

#### ProductReviewDetailScreen — ✅ Fully Implementable
- `GET /api/v1/products/:productId/reviews`
  - `summary`: `averageRating`, `totalReviews`, `ratingDistribution` → `RatingBreakdownSection`
  - `reviews[]`: `rating`, `comment`, `user.fullName`, `createdAt` → `ReviewCard`
- `DELETE /api/v1/products/:productId/reviews/:reviewId` — `brand_owner` can delete any review on own products

#### ProcessReturnsScreen (Vendor) — ⚠️ Partial
- `GET /api/v1/orders/:orderId/issues` — per-order issues list
  - Role-scoped automatically: vendor sees only orders for their brand
- `GET /api/v1/orders/:orderId/issues/:issueId` → `ReturnDetailCard`
- `PATCH /api/v1/orders/:orderId/issues/:issueId/status` — `brand_owner` auth included
- **Limitation:** No bulk "all returns for my brand" endpoint. `GET /api/v1/brands/:brandId/issues` is not contracted.
  - **Workaround:** Either drive the returns list from a known order context (e.g. clicking from order detail), or note this screen needs the bulk endpoint before it can show a standalone returns list.

#### EditProfileScreen (Vendor) — ✅ Fully Implementable
- Identical to Admin EditProfileScreen — same shared endpoints.

