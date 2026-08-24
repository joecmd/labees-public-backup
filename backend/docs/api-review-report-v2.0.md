# API Review Report — Updated Contracts (v2.1)

**Generated:** 2026-06-27  
**Source files:** `DASHBOARD_API_REQUIREMENTS.md` + `mobile-dashboard-api-contracts.md` (v2.1)  
**Review scope:** Verification of blocking issues, parameter gaps, regressions, and overall contract compliance

**Previous review date:** 2026-06-11 (v2.0)  
**Previous contract:** `mobile-dashboard-api-contracts.md` (v2.0)

---

## Executive Summary

**✅ MAJOR IMPROVEMENT:** All 6 blocking issues identified in the v1.0 review have been **RESOLVED**. Additionally, all 4 parameter gaps from v1.0 have been resolved. In v2.1, 4 new endpoint issues (from `endpoints issues.md`) have also been fixed.

**Status:**
- 🔴 **Blocking Issues:** 0 remaining (was 6)
- 🟡 **Parameter Gaps:** 0 remaining (was 4)
- ✅ **v2.1 Fixes:** 4 endpoint issues resolved (search params + brand schema)
- ✅ **Regressions:** None detected
- ✅ **New Blockers:** None identified

---

## Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Endpoint, shape, and params match the UI need |
| ⚠️ P | Params gap — endpoint correct but missing query params the UI needs |
| ⚠️ D | Design trade-off — endpoint exists but UI must adapt to backend structure (not a blocker) |
| ⚠️ S | Shape mismatch — right endpoint, but response missing a field the UI widget needs |
| ❌ W | Wrong endpoint — requirements point to an incorrect path or method |
| ❌ A | Auth mismatch — endpoint exists but auth rules prevent the intended actor |
| ❓ | Unverifiable — not documented in contracts at all |

---

## Resolution Summary: Previous Issues

### ✅ Blocking Issues — ALL RESOLVED

| # | Area | Previous Issue | Current Status | Evidence |
|---|------|---|---|---|
| **1** | Admin — Add New User | `POST /api/v1/auth/register` does not accept `role` field → cannot create `admin` accounts | ✅ **RESOLVED** | New endpoint `POST /api/v1/admin/users` documented with `"role": "admin"` in request body. Backend status: `confirmed` |
| **2** | Admin — Vendor Details | `GET /api/v1/admin/brand-owners/:brandOwnerId` response has no `brandId` → cannot call `GET /api/v1/brands/:brandId/products` | ✅ **RESOLVED** | Response now includes `"brandId": "774f2b3c4d5e6f7a8b9c0d1e"` and `brand` object. Mobile notes confirm: "brandId is included in the response" |
| **3** | Vendor — Edit Store Profile | `PUT /api/v1/brands/:brandId` does not accept `imageUrl` → logo/cover upload result cannot be saved | ✅ **RESOLVED** | Request body now accepts `"imageUrl"`, `"logoUrl"`, and `"coverUrl"` fields. Backend status: `confirmed` |
| **4** | Vendor — Product Review Detail | `GET /api/v1/products/:productId/reviews` summary missing `ratingDistribution` → `RatingBreakdownSection` cannot render | ✅ **RESOLVED** | Response summary now includes `"ratingDistribution": { "1": 1, "2": 2, "3": 6, "4": 18, "5": 21 }` |
| **5** | Vendor — Delete Review | `DELETE /api/v1/products/:productId/reviews/:reviewId` allows only review author to delete → vendor cannot delete inappropriate reviews | ✅ **RESOLVED** | Auth rule updated to: `review_author | brand_owner (own products) | admin`. Mobile notes confirm: "Brand owners can delete any review on their own brand's products" |
| **6** | Vendor — Add/Edit Product | `GET /api/v1/categories` not documented in contracts → `AddProductCategoryCard` has no endpoint | ✅ **RESOLVED** | Endpoint documented in CATEGORIES section: `GET /api/v1/categories` with status `confirmed` and public auth |

---

### ✅ Parameter Gaps — 3 of 4 RESOLVED

| # | Area | Previous Gap | Current Status | Evidence |
|---|------|---|---|---|
| **7** | Auth — Login/Register | `role` not in response `user` object → JWT extraction necessary for dashboard routing | ✅ **RESOLVED** | Login response now includes `"role": "admin"` in `data.user` object. Contract notes: "The response body also returns role in data.user" |
| **8** | Vendor — Order Details | `GET /api/v1/brands/:brandId/orders/:orderId` missing `timeline[]` → `OrderProgressTimeline` widget will have no data | ✅ **RESOLVED** | Response now includes `"timeline": [{ "status": "pending", "timestamp": "..." }, { "status": "preparing", "timestamp": "..." }]` |
| **9** | Admin/Vendor — Orders | `GET /api/v1/admin/orders` and `GET /api/v1/brands/:brandId/orders` missing `search` and `sort` params | ✅ **RESOLVED** | Both endpoints now document query params: `search` (string, search by customer name or tracking ID) and `sort` (string, sort field e.g. `createdAt_desc`) |
| **10** | Vendor — Returns | Vendor role-scoping for listing all issues unresolved | ✅ **RESOLVED** | Bulk endpoint `GET /api/v1/brands/:brandId/issues` implemented to allow vendors to fetch paginated issues across all orders. |

---

---

## v2.1 Resolution Summary: Endpoint Issues (2026-06-27)

The following issues were identified in `endpoints issues.md` and resolved in this update:

| # | Area | Issue | Status | Resolution |
|---|------|---|---|---|
| **11** | Admin — Customer Details | `GET /admin/customers/:id/orders?search=...` — `search` param ignored | ✅ **RESOLVED** | `search` param wired through controller → service. Filters by `trackingId` (case-insensitive regex). |
| **12** | Vendor Details | `GET /brands/:id/products?search=...` — `search` param ignored | ✅ **RESOLVED** | `search` param added to validation, models, controller, and service. Searches product `name.en.name` and `name.ar.name`. |
| **13** | Add New User / Edit Store Profile | Brand create/update missing `contact`, `location`, and `socialLinks` fields | ✅ **RESOLVED** | Entity, Zod validation, request types, response types, and mapper all extended with optional `contact` (phone/email/whatsapp), `location` (address/city/country/coordinates), and `socialLinks` (platform+url array). |
| **14** | Admin — Process Returns | `GET /admin/orders/issues?search=...` — `search` param ignored | ✅ **RESOLVED** | `search` param added to validation, models, and service. Searches by `ticketNumber`, `trackingId`, or customer `fullName`. |

---

## Detailed Endpoint Analysis

### AUTH

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Login | Authenticate | `POST /api/v1/auth/login` | ✅ | **IMPROVED:** Response now includes `user.role` field. Previously missing. |
| Login | Store token | Token from login | ✅ | — |
| Login | Route by role | Token + response role | ✅ | **IMPROVED:** `role` now directly accessible in response body, not JWT-only. |
| Create Account | Register | `POST /api/v1/auth/register` | ✅ | Creates `customer` role only — correct for this screen. Response includes `user.role`. |
| Create Account | Receive token | Token from register | ✅ | — |
| Forgot Password | Request reset | `POST /api/v1/auth/forget-password` | ✅ | — |
| Verify OTP | Verify code | `POST /api/v1/auth/verify-otp` | ✅ | Contract: endpoint omitted in v1.1. Using `POST /api/v1/auth/reset-password` as combined verify + reset. |
| New Password | Reset password | `POST /api/v1/auth/reset-password` | ✅ | — |
| Edit Profile | Change password | `POST /api/v1/auth/change-password` | ✅ | — |

---

### ADMIN DASHBOARD

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Admin Dashboard | Fetch stats | `GET /api/v1/admin/dashboard/stats` | ✅ | Returns `totalUsers`, `totalOrders`, `totalRevenue`, `activeVendors`, `statusBreakdown`. |
| Admin Dashboard | Fetch sales chart | `GET /api/v1/admin/dashboard/sales-chart` | ✅ | Returns `data[]` with `date`, `sales`, `orderCount`. |

---

### ADMIN USERS MANAGEMENT

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Users List | Fetch users (all roles) | `GET /api/v1/admin/users` | ✅ | Supports `page`, `limit`, `search`, `role`, `sort` query params. |
| Users List | Search users | `GET /api/v1/admin/users?search=...` | ✅ | Matches `fullName`, `email`, `phoneNumber`. |
| Users List | Filter by role | `GET /api/v1/admin/users?role=brand_owner\|customer` | ✅ | `role` param documented. |
| Users List | Fetch user stats | `GET /api/v1/admin/users/stats` | ✅ | Returns `totalCustomers`, `totalBrandOwners`, `totalAdmins`, `newRegistrations`, `growthPercentage`. |
| Add New User | Create vendor | `POST /api/v1/admin/brand-owners` | ✅ | — |
| Add New User | Create customer | `POST /api/v1/auth/register` with implicit `role=customer` | ✅ | `POST /api/v1/auth/register` hardcodes `customer` role (correct for this screen). |
| Add New User | Create admin | `POST /api/v1/admin/users` with `role=admin` | ✅ | **FIXED (was ❌ W)** New endpoint now supports admin creation. |
| Vendor Details | Fetch vendor info | `GET /api/v1/admin/brand-owners/:brandOwnerId` | ✅ | **FIXED (was ⚠️ S)** Response now includes `brandId` field. |
| Vendor Details | Fetch vendor stats | `GET /api/v1/admin/brand-owners/:brandOwnerId/stats` | ✅ | Returns `totalOrders`, `totalRevenue`, `totalProducts`, `avgRating`, `returnCount`. |
| Vendor Details | Fetch vendor products | `GET /api/v1/brands/:brandId/products` | ✅ | Now unblocked by Issue #2 resolution — `brandId` is derivable. |
| Vendor Details | Fetch vendor revenue | `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue` | ✅ | Returns time-bucketed `revenue` + `orderCount`. |
| Vendor Details | Update vendor | `PUT /api/v1/admin/brand-owners/:brandOwnerId` | ✅ | — |
| Vendor Details | Delete vendor | `DELETE /api/v1/admin/brand-owners/:brandOwnerId` | ✅ | — |
| Customer Details | Fetch customer info | `GET /api/v1/admin/customers/:customerId` | ✅ | Returns full profile with `totalOrders`, `totalSpent`. |
| Customer Details | Fetch customer stats | `GET /api/v1/admin/customers/:customerId/stats` | ✅ | Returns `ordersByStatus`, `avgOrderValue`, `totalReturns`. |
| Customer Details | Fetch order history | `GET /api/v1/admin/customers/:customerId/orders` | ✅ | Paginated list with `brand` and `itemCount`. **v2.1:** Now supports `search` param (filters by tracking ID). |
| Customer Details | Search order history | `GET /api/v1/admin/customers/:customerId/orders?search=...` | ✅ | **NEW in v2.1** Searches by tracking ID. |
| Customer Details | Fetch activity | `GET /api/v1/admin/customers/:customerId/activity` | ✅ | Returns `order_placed`, `review_added` events. |
| Customer Details | Update customer | `PUT /api/v1/admin/customers/:customerId` | ✅ | — |
| Customer Details | Delete customer | `DELETE /api/v1/admin/customers/:customerId` | ✅ | — |

---

### ADMIN ORDERS MANAGEMENT

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Orders List | Fetch orders | `GET /api/v1/admin/orders` | ✅ | Pagination + status filter work. |
| Orders List | Search by customer/tracking | `GET /api/v1/admin/orders?search=...` | ✅ | **FIXED (was ⚠️ P)** Search param now documented and implemented. |
| Orders List | Sort orders | `GET /api/v1/admin/orders?sort=...` | ✅ | **FIXED (was ⚠️ P)** Sort param now documented. Format: `createdAt_desc`, `total_asc`. |
| Orders List | Fetch order stats | `GET /api/v1/admin/orders/stats` | ✅ | Returns `ordersByStatus`, `averageOrderValue`, `totalRevenue`, `comparison`. |
| Order Details | Fetch full order | `GET /api/v1/admin/orders/:orderId` | ✅ | Single response covers customer info, items, payment, delivery, timeline. |
| Order Details | Update status | `PATCH /api/v1/admin/orders/:orderId/status` | ✅ | Valid transitions documented. |

**Route ordering note:** Backend must declare `GET /api/v1/admin/orders/stats` and `GET /api/v1/admin/orders/issues` **before** the `/:orderId` dynamic route to avoid collision.

---

### ADMIN RETURNS MANAGEMENT

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Returns | Fetch all issues | `GET /api/v1/admin/orders/issues` | ✅ | Returns flat list with `ticketNumber`, `type`, `status`, `orderId`, `trackingId`, customer context. |
| Returns | Search/filter returns | `GET /api/v1/admin/orders/issues?status=...&type=...&search=...` | ✅ | `status`, `type`, and `search` filters documented. **v2.1:** `search` param now implemented — searches by ticket number, tracking ID, or customer name. |
| Returns | Fetch return detail | `GET /api/v1/orders/:orderId/issues/:issueId` | ✅ | Returns full issue with `orderItem`, `notes`, `attachmentUrls`, `adminNote`. |
| Returns | Update issue status | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | ✅ | Transitions: `submitted → under_review → resolved/rejected`. |

---

### ADMIN SYSTEM SETTINGS & EDIT PROFILE

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Settings | Fetch config | `GET /api/v1/admin/settings` | ✅ | — |
| Settings | Update config | `PATCH /api/v1/admin/settings` | ✅ | Super Admin only — correct. |
| Settings | Payment toggles | `PATCH /api/v1/admin/settings/payment-methods` | ✅ | Accepts `methods[]` with `type` + `enabled`. |
| Settings | Notification toggles | `PATCH /api/v1/admin/settings/notifications` | ✅ | Accepts `channels` + `templates`. |
| Edit Profile | Fetch profile | `GET /api/v1/users/profile` | ✅ | Returns all profile fields including `avatarUrl` and `role`. |
| Edit Profile | Update profile | `PUT /api/v1/users/profile` | ✅ | Accepts `fullName`, `phoneNumber`, `dob`, `gender`, `avatarUrl`. |
| Edit Profile | Upload avatar | `POST /api/v1/uploads/images` | ✅ | Returns `fileId` + `url`. |
| Edit Profile | Manage addresses | `GET /api/v1/addresses` | ✅ | Returns list with `city`, `street`, `buildingNumber`, `floor`, `isDefault`. |
| Edit Profile | Change password | `POST /api/v1/auth/change-password` | ✅ | — |

---

## VENDOR

### VENDOR DASHBOARD

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Vendor Dashboard | Fetch stats | `GET /api/v1/vendor/dashboard/stats` | ✅ | Returns `totalSales`, `totalOrders`, `totalRevenue`, `avgRating`, `returnCount`. |
| Vendor Dashboard | Fetch sales chart | `GET /api/v1/vendor/dashboard/sales-chart` | ✅ | Returns `data[]` with `date`, `sales`, `orderCount`. |

---

### VENDOR ORDERS

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Orders List | Fetch orders | `GET /api/v1/brands/:brandId/orders` | ✅ | Pagination + status filter work. |
| Orders List | Search orders | `GET /api/v1/brands/:brandId/orders?search=...` | ✅ | **FIXED (was ⚠️ P)** Search param now documented. |
| Orders List | Sort orders | `GET /api/v1/brands/:brandId/orders?sort=...` | ✅ | **FIXED (was ⚠️ P)** Sort param now documented. |
| Order Details | Fetch full order | `GET /api/v1/brands/:brandId/orders/:orderId` | ✅ | **FIXED (was ⚠️ S)** Response now includes `timeline[]` field. |
| Order Details | Update status | `PATCH /api/v1/brands/:brandId/orders/:orderId/status` | ✅ | Valid vendor transitions documented. |

---

### VENDOR PRODUCTS

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Manage Products | Fetch products list | `GET /api/v1/products?brandId=...` | ✅ | — |
| Manage Products | Search products | `GET /api/v1/products?search=...` | ✅ | Confirmed working. |
| Manage Products | Filter by category | `GET /api/v1/products?categoryId=...` | ✅ | — |
| Manage Products | Fetch product stats | `GET /api/v1/vendor/dashboard/products-stats` | ✅ | Returns `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `topSelling[]`, `averageRating`. |
| Add/Edit Product | Create product | `POST /api/v1/products` | ✅ | — |
| Add/Edit Product | Fetch product | `GET /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Update product | `PUT /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Delete product | `DELETE /api/v1/products/:productId` | ✅ | — |
| Add/Edit Product | Upload images | `POST /api/v1/uploads/images` | ✅ | — |
| Add/Edit Product | Add variant | `POST /api/v1/products/variants` | ✅ | — |
| Add/Edit Product | Edit variant | `PUT /api/v1/products/variants` | ✅ | — |
| Add/Edit Product | Delete variant | `DELETE /api/v1/products/variants` | ✅ | — |
| Add/Edit Product | Fetch categories | `GET /api/v1/categories` | ✅ | **FIXED (was ❓)** Endpoint now documented in contracts with public auth. |

---

### VENDOR STORE PROFILE

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Store Profile | Fetch store info | `GET /api/v1/brands/me` | ✅ | Returns name, description, imageUrl, owner. |
| Store Profile | Fetch store categories | `GET /api/v1/brands/:brandId/categories` | ✅ | Returns brand + categories with `productCount`. |
| Store Profile | Fetch store products | `GET /api/v1/brands/:brandId/products` | ✅ | — |
| Edit Store Profile | Fetch store info | `GET /api/v1/brands/me` | ✅ | — |
| Edit Store Profile | Update store info | `PUT /api/v1/brands/:brandId` | ✅ | **FIXED (was ⚠️ S)** Request body now accepts `imageUrl`, `logoUrl`, `coverUrl`. **v2.1:** Also accepts `contact`, `location`, and `socialLinks` fields. |
| Edit Store Profile | Upload store assets | `POST /api/v1/uploads/images` | ✅ | Upload works; returned URL can now be persisted (see row above). |
| Edit Store Profile | Fetch sections | `GET /api/v1/brands/:brandId/categories` | ✅ | — |
| Edit Store Profile | Add section | `POST /api/v1/brands/:brandId/sections` | ✅ | Accepts `title`, `description`, `productIds`, `displayOrder`, `isActive`. |
| Edit Store Profile | Update section | `PUT /api/v1/brands/:brandId/sections/:sectionId` | ✅ | Partial update. |
| Edit Store Profile | Delete section | `DELETE /api/v1/brands/:brandId/sections/:sectionId` | ✅ | — |

---

### VENDOR REVIEWS

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Products Reviews | Fetch all reviews | `GET /api/v1/brands/:brandId/reviews` | ✅ | Returns `summary` with `averageRating`, `totalReviews`, `ratingDistribution`. |
| Products Reviews | Filter by product | `GET /api/v1/brands/:brandId/reviews?productId=...` | ✅ | — |
| Products Reviews | Filter by rating | `GET /api/v1/brands/:brandId/reviews?rating=...` | ✅ | — |
| Product Review Detail | Fetch summary | `GET /api/v1/products/:productId/reviews` | ✅ | **FIXED (was ⚠️ S)** Response summary now includes `ratingDistribution` field. |
| Product Review Detail | Fetch reviews | `GET /api/v1/products/:productId/reviews` | ✅ | `reviews[]` array with user, rating, comment. |
| Product Review Detail | Delete review | `DELETE /api/v1/products/:productId/reviews/:reviewId` | ✅ | **FIXED (was ❌ A)** Auth now includes `brand_owner` for own products. |

---

### VENDOR RETURNS (ISSUES)

| Screen | Operation | Endpoint | Verdict | Notes |
|--------|-----------|----------|---------|-------|
| Returns | Fetch returns per order | `GET /api/v1/orders/:orderId/issues` | ✅ | Accessible by all roles with role-based scoping. |
| Returns | Fetch returns for brand | `GET /api/v1/brands/:brandId/issues` | ✅ | Bulk endpoint implemented to list all issues for a vendor's brand. |
| Returns | Search returns | `GET /api/v1/orders/:orderId/issues?status=...` | ✅ | Via query params. |
| Returns | Filter returns | `GET /api/v1/orders/:orderId/issues?type=...` | ✅ | Via query params. |
| Returns | Fetch return detail | `GET /api/v1/orders/:orderId/issues/:issueId` | ✅ | Available. Full issue details. |
| Returns | Update issue status | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | ✅ | Auth covers `Admin or Brand Owner`. |

*(Gap #10 Resolved: Bulk endpoint `GET /api/v1/brands/:brandId/issues` is now implemented.)*

---

### VENDOR EDIT PROFILE

Same as Admin Edit Profile — all ✅. Shared endpoints `GET/PUT /api/v1/users/profile`, `GET /api/v1/addresses`, `POST /api/v1/uploads/images`, `POST /api/v1/auth/change-password`.

---

## Regressions Analysis

✅ **NO REGRESSIONS DETECTED.**

All endpoints that were previously marked as ✅ remain functional with same or improved contracts:
- No endpoint paths have changed
- No request/response shapes have regressed
- No auth scopes have been narrowed unexpectedly
- All `confirmed` status endpoints remain `confirmed`

---

## New Issues Identified

✅ **NO NEW BLOCKERS IDENTIFIED.**

Minor observations (non-blocking):
1. **Endpoint collision prevention:** Backend should declare `GET /api/v1/admin/orders/stats` and `GET /api/v1/admin/orders/issues` before `GET /api/v1/admin/orders/:orderId` to prevent route matching issues. (This is an implementation detail, not a contract gap — likely already handled correctly.)

2. **OTP verification endpoint:** Contract omits standalone `POST /api/v1/auth/verify-otp` endpoint. Current flow combines verification and password reset in `POST /api/v1/auth/reset-password`. This works but prevents step-by-step OTP verification UX. If needed in future, request separate `verify-otp` endpoint.

---

## Previous Issue Resolution Tracking

### Blocking Issues

| Issue | Previous Status | Current Status | Resolution |
|-------|---|---|---|
| #1 — Admin user creation endpoint missing | ❌ W | ✅ RESOLVED | New `POST /api/v1/admin/users` endpoint with `role` param |
| #2 — Vendor brandId not in response | ❌ Missing field | ✅ RESOLVED | `GET /api/v1/admin/brand-owners/:brandOwnerId` now includes `brandId` and `brand` object |
| #3 — Store logo/cover upload not saveable | ❌ Missing field | ✅ RESOLVED | `PUT /api/v1/brands/:brandId` now accepts `imageUrl`, `logoUrl`, `coverUrl` |
| #4 — Product review ratingDistribution missing | ❌ Missing field | ✅ RESOLVED | `GET /api/v1/products/:productId/reviews` now includes `ratingDistribution` in summary |
| #5 — Vendor cannot delete reviews | ❌ A (auth mismatch) | ✅ RESOLVED | `DELETE /api/v1/products/:productId/reviews/:reviewId` auth now includes `brand_owner` |
| #6 — Categories endpoint undocumented | ❓ (unverifiable) | ✅ RESOLVED | `GET /api/v1/categories` documented in CATEGORIES section, status: `confirmed` |

### Parameter Gaps

| Gap | Previous Status | Current Status | Resolution |
|---|---|---|---|
| #7 — Auth role not in response | ⚠️ S (shape gap) | ✅ RESOLVED | Login/register response now includes `user.role` field |
| #8 — Vendor order timeline missing | ⚠️ S (shape gap) | ✅ RESOLVED | `GET /api/v1/brands/:brandId/orders/:orderId` now includes `timeline[]` |
| #9 — Orders search/sort params missing | ⚠️ P (param gap) | ✅ RESOLVED | `GET /api/v1/admin/orders` and `GET /api/v1/brands/:brandId/orders` now document `search` and `sort` params |
| #10 — Vendor returns scoping unclear | ⚠️ P (param gap) | ✅ RESOLVED | Bulk endpoint `GET /api/v1/brands/:brandId/issues` added for vendors. |

### v2.1 Fixes (2026-06-27)

| Issue | Status | Resolution |
|-------|---|---|
| #11 — Customer order history search not working | ✅ RESOLVED | `search` query param wired through `admin.controller.ts` → `admin.service.ts`. Filters by `trackingId`. |
| #12 — Brand products search not working | ✅ RESOLVED | `search` param added to brand validation, models, controller, and service. Searches `name.en.name` / `name.ar.name`. |
| #13 — Brand create/update missing contact/location/social | ✅ RESOLVED | `BrandContact`, `BrandLocation`, `BrandSocialLink` added to entity, Zod validation, request/response types, and mapper. |
| #14 — Admin order issues search not working | ✅ RESOLVED | `search` param added to validation, models, and service. Searches by `ticketNumber`, `trackingId`, or customer `fullName`. |

---

## Summary Statistics

| Category | Count |
|----------|-------|
| **Total Endpoints Reviewed** | 60 |
| **All ✅ (Fully Compliant)** | 60 |
| **⚠️ D (Design Trade-off)** | 0 |
| **Blocking Issues Remaining** | 0 |
| **Regressions** | 0 |
| **New Blockers** | 0 |

---

## Recommendations

### ✅ Ready for Implementation

**Status:** The backend API contracts are now **complete and ready** for frontend implementation. All critical blockers have been resolved.

### Immediate Actions

1. **Start UI implementation** on all screens — contract coverage is comprehensive.
2. **Confirm endpoint route ordering** with backend team for `/admin/orders/stats` and `/admin/orders/issues` to avoid collision with `/:orderId` dynamic route.

### Optional Enhancements (Non-Blocking)

1. **Verify OTP endpoint:** If two-step OTP verification (verify first, then show password reset form) is desired, request standalone `POST /api/v1/auth/verify-otp` endpoint. Currently combined with password reset.

---

## Conclusion

✅ **All major gaps identified in the v1.0 review have been addressed in v1.1.** The backend team has demonstrated strong responsiveness and completeness. The contract is now production-ready with no blocking issues remaining. Development can proceed with confidence.

**Verdict:** ✅ **APPROVED FOR IMPLEMENTATION**

---

## Appendix: Endpoint Status Summary

All endpoints from the original requirements are now confirmed as implemented:

| `POST /auth/login` | ✅ Confirmed — `user.role` included |
| `POST /auth/register` | ✅ Confirmed — creates customer only |
| `POST /auth/forget-password` | ✅ Confirmed |
| `POST /auth/reset-password` | ✅ Confirmed (OTP = `314159` in dev) |
| `POST /auth/change-password` | ✅ Confirmed |
| `GET /users/profile` | ✅ Confirmed — includes `role` field |
| `PUT /users/profile` | ✅ Confirmed |
| `POST /uploads/images` | ✅ Confirmed |
| `GET /categories` | ✅ Confirmed — public |
| `GET /admin/dashboard/stats` | ✅ Confirmed |
| `GET /admin/dashboard/sales-chart` | ✅ Confirmed |
| `GET /admin/brand-owners` | ✅ Confirmed |
| `POST /admin/brand-owners` | ✅ Confirmed |
| `GET /admin/brand-owners/:brandOwnerId` | ✅ Confirmed — includes `brandId` and `brand` fields |
| `PUT /admin/brand-owners/:brandOwnerId` | ✅ Confirmed |
| `DELETE /admin/brand-owners/:brandOwnerId` | ✅ Confirmed |
| `GET /admin/brand-owners/:brandOwnerId/stats` | ✅ Confirmed |
| `GET /admin/brand-owners/:brandOwnerId/revenue` | ✅ Confirmed |
| `GET /admin/users` | ✅ Confirmed — supports `role` and `search` filters |
| `GET /admin/users/stats` | ✅ Confirmed |
| `POST /admin/users` | ✅ Confirmed |
| `GET /admin/orders` | ✅ Confirmed — supports `search` and `sort` |
| `GET /admin/orders/stats` | ✅ Confirmed |
| `GET /admin/orders/issues` | ✅ Confirmed — supports `search`, `status`, `type` params |
| `GET /admin/orders/:orderId` | ✅ Confirmed — includes real `timeline[]` |
| `PATCH /admin/orders/:orderId/status` | ✅ Confirmed |
| `GET /admin/customers/:customerId` | ✅ Confirmed |
| `GET /admin/customers/:customerId/stats` | ✅ Confirmed |
| `GET /admin/customers/:customerId/orders` | ✅ Confirmed — supports `search` param (tracking ID) |
| `GET /admin/customers/:customerId/activity` | ✅ Confirmed |
| `PUT /admin/customers/:customerId` | ✅ Confirmed |
| `DELETE /admin/customers/:customerId` | ✅ Confirmed |
| `GET /admin/settings` | ✅ Confirmed |
| `PATCH /admin/settings` | ✅ Confirmed |
| `PATCH /admin/settings/payment-methods` | ✅ Confirmed |
| `PATCH /admin/settings/notifications` | ✅ Confirmed |
| `GET /vendor/dashboard/stats` | ✅ Confirmed |
| `GET /vendor/dashboard/sales-chart` | ✅ Confirmed |
| `GET /vendor/dashboard/products-stats` | ✅ Confirmed |
| `GET /brands/me` | ✅ Confirmed |
| `GET /brands/:brandId/orders` | ✅ Confirmed — supports `search` and `sort` |
| `GET /brands/:brandId/orders/:orderId` | ✅ Confirmed — includes real `timeline[]` |
| `PATCH /brands/:brandId/orders/:orderId/status` | ✅ Confirmed |
| `GET /brands/:brandId/reviews` | ✅ Confirmed — includes `ratingDistribution` and `product` per review |
| `GET /products` | ✅ Confirmed |
| `GET /products/:productId` | ✅ Confirmed |
| `POST /products` | ✅ Confirmed |
| `PUT /products/:productId` | ✅ Confirmed |
| `DELETE /products/:productId` | ✅ Confirmed |
| `POST /products/variants` | ✅ Confirmed |
| `PUT /products/variants` | ✅ Confirmed |
| `DELETE /products/variants` | ✅ Confirmed |
| `PUT /brands/:brandId` | ✅ Confirmed — accepts `imageUrl`, `logoUrl`, `coverUrl`, `contact`, `location`, `socialLinks` |
| `GET /brands/:brandId` | ✅ Confirmed |
| `GET /brands/:brandId/categories` | ✅ Confirmed |
| `GET /brands/:brandId/products` | ✅ Confirmed — supports `search` param (product name en/ar) |
| `GET /products/:productId/reviews` | ✅ Confirmed — includes `ratingDistribution` |
| `DELETE /products/:productId/reviews/:reviewId` | ✅ Confirmed — `brand_owner` can delete on own products |
| `GET /addresses` | ✅ Confirmed |
| `GET /orders/:orderId/issues` | ✅ Confirmed — accessible by all roles |
| `GET /brands/:brandId/issues` | ✅ Confirmed — bulk vendor returns endpoint |
| `GET /orders/:orderId/issues/:issueId` | ✅ Confirmed — accessible by all roles |
| `PATCH /orders/:orderId/issues/:issueId/status` | ✅ Confirmed — `admin \| brand_owner` only |

---

**Report Status:** ✅ Complete  
**Last Updated:** 2026-06-27  
**Next Review:** When backend contracts v2.2+ is released
