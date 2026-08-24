# API Review Report
**Generated:** 2026-04-22  
**Source files:** `DASHBOARD_API_REQUIREMENTS.md` + `dashboard-api-contracts.md`  
**Assumption:** All contracted (MISSING) endpoints are treated as implemented.

---

## Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Endpoint, shape, and params match the UI need |
| ⚠️ P | Params gap — endpoint correct but missing query params the UI needs |
| ⚠️ S | Shape mismatch — right endpoint, but response missing a field the UI widget needs |
| ❌ W | Wrong endpoint — requirements points to an incorrect path or method |
| ❌ A | Auth mismatch — endpoint exists but auth rules prevent the intended actor |
| ❓ | Unverifiable — not documented in contracts at all |

---

## AUTH

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Login | Authenticate | `POST /api/v1/auth/login` | ⚠️ S | Login response returns `user` object with no `role` field. Requirements claim routing to Admin/Vendor dashboard is done via role from token. Role must be decoded from the JWT payload — not available in the response `user` object for state hydration. Confirm the JWT contains `role` claim and that `SharedPrefHelper` stores/exposes it. |
| Login | Store token | Token from login | ✅ | — |
| Login | Route by role | Token role claim | ⚠️ S | Same as above — `role` not in response body, only extractable from JWT. |
| Create Account | Register | `POST /api/v1/auth/register` | ✅ | Creates `customer` role only — correct for this screen. |
| Create Account | Receive token | Token from register | ✅ | — |
| Forgot Password | Request reset | `POST /api/v1/auth/forget-password` | ✅ | — |
| Verify OTP | Verify code | `POST /api/v1/auth/verify-otp` | ✅ | Contract shape matches UI need. |
| New Password | Reset password | `POST /api/v1/auth/reset-password` | ✅ | — |
| Edit Profile | Change password | `POST /api/v1/auth/change-password` | ✅ | — |

---

## ADMIN

### Dashboard

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Admin Dashboard | Fetch stats | `GET /api/v1/admin/dashboard/stats` | ✅ | Returns `totalUsers`, `totalOrders`, `totalRevenue`, `activeVendors`, `statusBreakdown`. All fields available for `DashboardStatCard`. |
| Admin Dashboard | Fetch sales chart | `GET /api/v1/admin/dashboard/sales-chart` | ✅ | Returns `data[]` with `date`, `sales`, `orderCount`. Matches `SalesPerformanceChart` needs. |

---

### Users Management

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Users List | Fetch users (all roles) | `GET /api/v1/admin/users` | ✅ | Contracted. Shape and params match. |
| Users List | Search users | `GET /api/v1/admin/users?search=...` | ✅ | Contracted. Matches `fullName`, `email`, `phoneNumber`. |
| Users List | Filter by role | `GET /api/v1/admin/users?role=brand_owner\|customer` | ✅ | Contracted. `role` param documented. |
| Users List | Fetch user stats | `GET /api/v1/admin/users/stats` | ✅ | Contracted. Returns `totalCustomers`, `totalBrandOwners`, `newRegistrations`, `growthPercentage`. |
| Add New User | Create vendor | `POST /api/v1/admin/brand-owners` | ✅ | — |
| Add New User | Create customer | `POST /api/v1/auth/register` with `role=customer` | ❌ W | Contract for `POST /api/v1/auth/register` **hardcodes** `customer` role — the request body has no `role` field and the description says "creates user with `customer` role". Passing `role=customer` may happen to work but it is not documented. More critically: **no way to pass any role** via this endpoint. |
| Add New User | Create admin | `POST /api/v1/auth/register` with `role=admin` | ❌ W | Same endpoint; contract explicitly creates `customer` role only. Creating an `admin` account via this endpoint is unsupported per the contract. A separate admin-creation endpoint is needed (e.g. `POST /api/v1/admin/users` or `POST /api/v1/admin/admins`). |
| Vendor Details | Fetch vendor info | `GET /api/v1/admin/brand-owners/:brandOwnerId` | ⚠️ S | Response returns user fields only (`id`, `fullName`, `email`, etc.). **No `brandId` field**. The same screen calls `GET /api/v1/brands/:brandId/products` for `VendorProductsTable` — there is no way to resolve `brandId` from this response. Brand owner → brand ID link is missing. |
| Vendor Details | Fetch vendor stats | `GET /api/v1/admin/brand-owners/:brandOwnerId/stats` | ✅ | Contracted. Returns `totalOrders`, `totalRevenue`, `totalProducts`, `avgRating`, `returnCount`. |
| Vendor Details | Fetch vendor products | `GET /api/v1/brands/:brandId/products` | ⚠️ S | Endpoint and shape are correct, but `brandId` is not derivable from the brand owner response (see row above). Blocked until brand owner response includes `brandId`. |
| Vendor Details | Fetch vendor revenue | `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue` | ✅ | Contracted. Returns time-bucketed `revenue` + `orderCount`. |
| Vendor Details | Update vendor | `PUT /api/v1/admin/brand-owners/:brandOwnerId` | ✅ | — |
| Vendor Details | Delete vendor | `DELETE /api/v1/admin/brand-owners/:brandOwnerId` | ✅ | — |
| Customer Details | Fetch customer info | `GET /api/v1/admin/customers/:customerId` | ✅ | Contracted. Returns full profile with `totalOrders`, `totalSpent`. |
| Customer Details | Fetch customer stats | `GET /api/v1/admin/customers/:customerId/stats` | ✅ | Contracted. Returns `ordersByStatus`, `avgOrderValue`, `totalReturns`. |
| Customer Details | Fetch order history | `GET /api/v1/admin/customers/:customerId/orders` | ✅ | Contracted. Paginated list with `brand` and `itemCount`. |
| Customer Details | Fetch activity | `GET /api/v1/admin/customers/:customerId/activity` | ✅ | Contracted. Returns `order_placed`, `review_added` events. |
| Customer Details | Update customer | `PUT /api/v1/admin/customers/:customerId` | ✅ | Contracted. |
| Customer Details | Delete customer | `DELETE /api/v1/admin/customers/:customerId` | ✅ | Contracted. |

---

### Orders Management

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Orders List | Fetch orders | `GET /api/v1/admin/orders` | ✅ | Available. Pagination + status filter work. |
| Orders List | Search by customer/tracking | `GET /api/v1/admin/orders` | ⚠️ P | `search` param not implemented. Already noted as Partial in requirements — confirmed by contract. |
| Orders List | Sort orders | `GET /api/v1/admin/orders` | ⚠️ P | `sort` param not implemented. Confirmed by contract. |
| Orders List | Fetch order stats | `GET /api/v1/admin/orders/stats` | ✅ | Contracted. Returns `ordersByStatus`, `averageOrderValue`, `totalRevenue`, `comparison`. |
| Order Details | Fetch full order | `GET /api/v1/admin/orders/:orderId` | ✅ | Single response covers customer info, items, payment, delivery, timeline. All `OrderProgressTimeline` and `InfoCell` fields present. |
| Order Details | Update status | `PATCH /api/v1/admin/orders/:orderId/status` | ✅ | Valid transitions documented. |

> **Backend routing note:** `GET /api/v1/admin/orders/stats` and `GET /api/v1/admin/orders/issues` share the `/admin/orders/` prefix with `GET /api/v1/admin/orders/:orderId`. If route ordering isn't explicit in the backend, Express (or equivalent) may match `stats` and `issues` as orderId values. The backend must declare these static sub-routes **before** the `:orderId` dynamic route.

---

### Returns Management

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Returns | Fetch all issues | `GET /api/v1/admin/orders/issues` | ✅ | Contracted. Returns flat list with `ticketNumber`, `type`, `status`, `orderId`, `trackingId`, customer context. |
| Returns | Search returns | `GET /api/v1/admin/orders/issues?status=...&type=...` | ✅ | Contracted. `status` and `type` filters documented. |
| Returns | Filter returns | `GET /api/v1/admin/orders/issues?status=...&type=...` | ✅ | Same as above. |
| Returns | Update issue status | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | ✅ | Contracted. Transitions `submitted → under_review → resolved/rejected`. |
| Returns | Fetch return detail | `GET /api/v1/orders/:orderId/issues/:issueId` | ✅ | Available. Returns full issue with `orderItem`, `notes`, `attachmentUrls`, `adminNote`. |

---

### System Settings

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Settings | Fetch config | `GET /api/v1/admin/settings` | ✅ | — |
| Settings | Update config | `PATCH /api/v1/admin/settings` | ✅ | Super Admin only — correct. |
| Settings | Payment toggles | `PATCH /api/v1/admin/settings/payment-methods` | ✅ | Contracted. Accepts `methods[]` with `type` + `enabled` + `config`. |
| Settings | Notification toggles | `PATCH /api/v1/admin/settings/notifications` | ✅ | Contracted. Accepts `channels` + `templates`. |

---

### Edit Profile (Admin)

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Edit Profile | Fetch profile | `GET /api/v1/users/profile` | ✅ | Returns all profile fields including `avatarUrl`. |
| Edit Profile | Update profile | `PUT /api/v1/users/profile` | ✅ | Accepts `fullName`, `phoneNumber`, `dob`, `gender`, `avatarUrl`. |
| Edit Profile | Upload avatar | `POST /api/v1/uploads/images` | ✅ | Returns `fileId` + `url`; pass `url` as `avatarUrl` in profile update. |
| Edit Profile | Manage addresses | `GET /api/v1/addresses` | ✅ | Returns list with `city`, `street`, `buildingNumber`, `floor`, `isDefault`. |
| Edit Profile | Change password | `POST /api/v1/auth/change-password` | ✅ | — |

---

## VENDOR

### Dashboard

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Vendor Dashboard | Fetch stats | `GET /api/v1/vendor/dashboard/stats` | ✅ | Returns `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount`. |
| Vendor Dashboard | Fetch sales chart | `GET /api/v1/vendor/dashboard/sales-chart` | ✅ | Returns `data[]` with `date`, `sales`, `orderCount`. |

---

### Orders

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Orders List | Fetch orders | `GET /api/v1/brands/:brandId/orders` | ✅ | Pagination + status filter work. |
| Orders List | Search orders | `GET /api/v1/brands/:brandId/orders` | ⚠️ P | `search` param not implemented. Confirmed by contract. |
| Orders List | Sort orders | `GET /api/v1/brands/:brandId/orders` | ⚠️ P | `sort` param not implemented. Confirmed by contract. |
| Order Details | Fetch full order | `GET /api/v1/brands/:brandId/orders/:orderId` | ⚠️ S | Response returns items, customer, shipping, totals — **but no `timeline` field**. The admin order detail has `timeline[]`; vendor order detail does not. `OrderProgressTimeline` widget is listed as a consumer — it will have no data. Either backend needs to add `timeline` to the vendor order detail, or the widget must be removed/disabled on the vendor side. |
| Order Details | Update status | `PATCH /api/v1/brands/:brandId/orders/:orderId/status` | ✅ | — |

---

### Products

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Manage Products | Fetch products list | `GET /api/v1/products?brandId=...` | ✅ | — |
| Manage Products | Search products | `GET /api/v1/products?search=...` | ✅ | Confirmed working. |
| Manage Products | Filter by category | `GET /api/v1/products?categoryId=...` | ✅ | — |
| Manage Products | Fetch product stats | `GET /api/v1/vendor/products/stats` | ✅ | Contracted. Returns `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `topSelling[]`, `averageRating`. All fields needed by `ProductSummaryCard` are present. |
| Add/Edit Product | Create product | `POST /api/v1/products` | ✅ | — |
| Add/Edit Product | Fetch product | `GET /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Update product | `PUT /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Delete product | `DELETE /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Upload images | `POST /api/v1/uploads/images` | ✅ | — |
| Add/Edit Product | Add variant | `POST /api/v1/products/variants` | ✅ | `productId` in body, `variant` object. |
| Add/Edit Product | Edit variant | `PUT /api/v1/products/variants` | ✅ | `productId` + `variantIndex` in body. |
| Add/Edit Product | Delete variant | `DELETE /api/v1/products/variants` | ✅ | `productId` + `variantIndex` in body. |
| Add/Edit Product | Fetch categories | `GET /api/v1/categories` | ❓ | **Not documented in the contracts at all.** The contracts only document `GET /api/v1/brands/:brandId/categories` (per-brand categories). A standalone global categories endpoint for the `AddProductCategoryCard` picker is missing from the contract. This needs to be added or the picker should use a different endpoint. |

---

### Store Profile

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Store Profile | Fetch store info | `GET /api/v1/brands/me` | ✅ | Returns name, description, imageUrl, owner. |
| Store Profile | Fetch store categories | `GET /api/v1/brands/:brandId/categories` | ✅ | Returns brand + categories with `productCount`. Correct for `BrandCategoriesTabBar`. |
| Store Profile | Fetch store products | `GET /api/v1/brands/:brandId/products` | ✅ | — |
| Edit Store Profile | Fetch store info | `GET /api/v1/brands/me` | ✅ | — |
| Edit Store Profile | Update store info | `PUT /api/v1/brands/:brandId` | ⚠️ S | Contract only accepts `name` and `description` (localized objects). **No `imageUrl` field** in the request body. After uploading a logo/cover via `POST /api/v1/uploads/images`, there is no way to persist the URL back to the brand. `VisualIdentitySection` upload will be a dead end until `imageUrl` (or equivalent) is added to the brand update endpoint. |
| Edit Store Profile | Upload store assets | `POST /api/v1/uploads/images` | ✅ | Upload works, but the returned URL cannot be saved — see row above. |
| Edit Store Profile | Fetch sections | `GET /api/v1/brands/:brandId/categories` | ✅ | — |
| Edit Store Profile | Add section | `POST /api/v1/brands/:brandId/sections` | ✅ | Contracted. Accepts `title`, `description`, `productIds`, `displayOrder`, `isActive`. |
| Edit Store Profile | Update section | `PUT /api/v1/brands/:brandId/sections/:sectionId` | ✅ | Contracted. Partial update. |
| Edit Store Profile | Delete section | `DELETE /api/v1/brands/:brandId/sections/:sectionId` | ✅ | Contracted. |

---

### Reviews

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Products Reviews | Fetch all reviews | `GET /api/v1/brands/:brandId/reviews` | ✅ | Contracted. Returns `summary` with `averageRating`, `totalReviews`, `ratingDistribution`. |
| Products Reviews | Filter by product | `GET /api/v1/brands/:brandId/reviews?productId=...` | ✅ | Contracted. |
| Products Reviews | Filter by rating | `GET /api/v1/brands/:brandId/reviews?rating=...` | ✅ | Contracted. |
| Product Review Detail | Fetch review summary | `GET /api/v1/products/:productId/reviews` | ⚠️ S | Response `summary` only contains `averageRating` and `totalReviews`. **No `ratingDistribution`**. The `RatingBreakdownSection` widget (which renders per-star counts) cannot be populated from this endpoint. The brand-level reviews endpoint has `ratingDistribution` but the product-level one does not. Backend needs to add `ratingDistribution` to `GET /api/v1/products/:productId/reviews` summary. |
| Product Review Detail | Fetch rating breakdown | `GET /api/v1/products/:productId/reviews` | ⚠️ S | Same as above — `ratingDistribution` missing. |
| Product Review Detail | Fetch individual reviews | `GET /api/v1/products/:productId/reviews` | ✅ | `reviews[]` array with user, rating, comment is present. |
| Product Review Detail | Delete review | `DELETE /api/v1/products/:productId/reviews/:reviewId` | ❌ A | Contract states "Only the review author can delete it." The vendor is not the review author. **Vendors cannot delete reviews via this endpoint.** A separate admin/vendor-facing delete endpoint is needed, or the existing endpoint's auth needs to be broadened to include `brand_owner` for their own products' reviews. |

---

### Returns (Vendor)

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Returns | Fetch returns | `GET /api/v1/admin/orders/issues` | ⚠️ P | Contracted but role-scope mechanism unresolved. Whether this endpoint filters by the authenticated vendor's brand or returns all platform issues is TBD with backend (per Section 3.6 note). |
| Returns | Search returns | `GET /api/v1/admin/orders/issues?status=...&type=...` | ⚠️ P | Same concern as above. |
| Returns | Filter returns | `GET /api/v1/admin/orders/issues?status=...&type=...` | ⚠️ P | Same concern as above. |
| Returns | Update issue status | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | ✅ | Contracted. Auth covers `Admin or Brand Owner`. |
| Returns | Fetch return detail | `GET /api/v1/orders/:orderId/issues/:issueId` | ✅ | Available. |

---

### Edit Profile (Vendor)

Same as Admin Edit Profile — all ✅. Shared endpoints `GET/PUT /api/v1/users/profile`, `GET /api/v1/addresses`, `POST /api/v1/uploads/images`, `POST /api/v1/auth/change-password`.

---

## Summary of Issues

### ❌ Blocking Issues (must fix before building UI)

| # | Area | Issue | Action Required |
|---|------|-------|-----------------|
| 1 | Admin — Add New User | `POST /api/v1/auth/register` does not accept a `role` field — cannot create `admin` accounts | Add a separate endpoint, e.g. `POST /api/v1/admin/users` that accepts a `role` param |
| 2 | Admin — Vendor Details | `GET /api/v1/admin/brand-owners/:brandOwnerId` response has no `brandId` — cannot call `GET /api/v1/brands/:brandId/products` | Add `brandId` to the brand owner response |
| 3 | Vendor — Edit Store Profile | `PUT /api/v1/brands/:brandId` does not accept `imageUrl` — logo/cover upload result cannot be saved | Add `imageUrl` (or `logoUrl`/`coverUrl`) to the brand update request body |
| 4 | Vendor — Product Review Detail | `GET /api/v1/products/:productId/reviews` summary missing `ratingDistribution` — `RatingBreakdownSection` cannot render | Add `ratingDistribution` to the product reviews summary response |
| 5 | Vendor — Delete Review | `DELETE /api/v1/products/:productId/reviews/:reviewId` allows only the review author to delete — vendor cannot delete inappropriate reviews | Extend auth to allow `brand_owner` to delete reviews on their own products, or add a dedicated moderation endpoint |
| 6 | Vendor — Add/Edit Product | `GET /api/v1/categories` not documented in contracts — `AddProductCategoryCard` has no endpoint to fetch the category list | Document and implement `GET /api/v1/categories` |

### ⚠️ Shape / Param Gaps (can mock for now, need backend fix before go-live)

| # | Area | Issue |
|---|------|-------|
| 7 | Auth — Login/Register | `role` not in response user object — must decode from JWT for dashboard routing. Confirm JWT payload includes `role` claim. |
| 8 | Vendor — Order Details | `GET /api/v1/brands/:brandId/orders/:orderId` missing `timeline[]` — `OrderProgressTimeline` widget will have no data on vendor side |
| 9 | Admin/Vendor — Orders | `GET /api/v1/admin/orders` and `GET /api/v1/brands/:brandId/orders` missing `search` and `sort` params (already ⚠️ Partial in requirements, confirmed by contracts) |
| 10 | Vendor — Returns | `GET /api/v1/admin/orders/issues` role-scoping for vendor unresolved — pending backend confirmation |

### Backend Architecture Note

`GET /api/v1/admin/orders/stats` and `GET /api/v1/admin/orders/issues` use a path that can collide with `GET /api/v1/admin/orders/:orderId`. Backend must declare `stats` and `issues` as **static routes before the dynamic `:orderId` route**.
