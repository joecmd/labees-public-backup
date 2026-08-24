# Backend API Gap Verification Report

**Verified:** 2026-05-04  
**Verified against:** Actual codebase (controllers, routes, DTOs, services, guards, mappers)  
**Source report:** `api-review-report.md` (generated 2026-04-22 from contracts only)  
**Methodology:** Every reported issue verified against controllers, routes, validation schemas, service logic, and response mappers — not against contracts alone.

---

## Executive Summary

| Category | Count |
|---|---|
| Total issues reviewed from report | 10 (numbered issues) |
| Additional endpoint gaps found (report marked ✅ but missing in backend) | 17 |
| Confirmed missing endpoints (total) | 18+ |
| Confirmed shape mismatches | 7 |
| Confirmed param gaps | 4 |
| Confirmed auth/scope issues | 3 |
| Confirmed routing bugs | 1 (dead route) |
| Report issues that were incorrect or already implemented | 2 |

**Critical finding:** The source report assumed all *contracted* endpoints were implemented. In reality, **17 contracted endpoints do not exist in the backend**. The majority of the Admin dashboard functionality (users, customers, order stats, returns, advanced settings, and vendor stats) is documented in contracts but has zero backend implementation.

**Highest-priority backend fixes:**
1. Add `role` to login/register response and user profile — mobile cannot route to admin/vendor dashboard without it
2. Implement all missing admin endpoints (users, customers, order stats, issues)
3. Add `brandId` to brand owner response — vendor product table is fully blocked
4. Fix `GET /brands/me` dead route (routing order bug)
5. Add `imageUrl`/`logoUrl`/`coverUrl` to `PUT /brands/:brandId`
6. Add `ratingDistribution` to `GET /products/:productId/reviews` summary
7. Implement `GET /brands/:brandId/reviews` for vendor review management
8. Implement `PATCH /orders/:orderId/issues/:issueId/status`
9. Add `timeline[]` to vendor order detail response

---

## Confirmed Blocking Issues

| Priority | Area | Reported Issue | Codebase Finding | Evidence | Required Fix |
|---|---|---|---|---|---|
| P0 | Auth — Role | JWT does not include `role`; login/register response has no `role` | **Confirmed.** `JwtPayload` type is `{id, email, fullName, gender}` — no `role`. Login and register responses return `{user: {id, fullName, email, gender, phoneNumber, dob, createdAt}, token}`. Profile (`GET /users/profile`) also omits `role`. Mobile has **zero** mechanism to determine user role. | `src/auth/jwt.types.ts:1-6`, `src/auth/auth.service.ts:51-70`, `src/users/user.service.ts:20-29` | Add `role` to `JwtPayload`; include `role` in `AuthResponse.user`; include `role` in `UserProfileResponse` |
| P0 | Admin — Create Admin User | `POST /auth/register` cannot create admin accounts | **Confirmed.** `registerSchema` strips `role` (it's not in the schema — Zod drops unknown keys). `UserModel` defaults `role` to `customer`. No `POST /admin/users` or equivalent admin-creation endpoint exists. | `src/auth/auth.validations.ts:5-52`, `src/entities/user.entity.ts:33-37`, `src/admins/admin.routes.ts` (entire file — no `/users` route) | Add `POST /api/v1/admin/users` that accepts `role` and creates admin or customer accounts |
| P0 | Admin — Brand Owner Detail | `GET /admin/brand-owners/:brandOwnerId` response has no `brandId` | **Confirmed.** `formatBrandOwnerResponse()` returns `{id, fullName, email, gender, phoneNumber, dob, role, createdAt, updatedAt}` — no brand reference. The Vendor Details screen calls `GET /brands/:brandId/products` using this response, and `brandId` cannot be resolved. | `src/admins/admin.service.ts:142-164`, `src/entities/brand.entity.ts:8-9` (Brand has `owner` ObjectId) | Add `brandId` and `brand: {id, name}` to brand owner response by joining Brand where `owner == brandOwnerId` |
| P0 | Vendor — Edit Store Profile | `PUT /brands/:brandId` does not accept `imageUrl` | **Confirmed.** `updateBrandSchema = createBrandSchema.partial()`. `createBrandSchema` only defines `name` and `description`. The `Brand` entity has `imageUrl: String` and it IS returned in mapper responses, but the update endpoint cannot receive it. | `src/brands/brand.validations.ts:21`, `src/entities/brand.entity.ts:8`, `src/brands/brand.mapper.ts:62-65` | Add `imageUrl` (and optionally `logoUrl`, `coverUrl`) to `updateBrandSchema` and update `UpdateBrandRequest` model |
| P0 | Vendor — Product Reviews | `GET /products/:productId/reviews` summary missing `ratingDistribution` | **Confirmed.** Aggregation pipeline only computes `averageRating` and `totalReviews`. `toSummary()` mapper returns `{averageRating, totalReviews}`. No per-star distribution is calculated anywhere. | `src/product-reviews/product-review.service.ts:67-81`, `src/product-reviews/product-review.mapper.ts:34-44` | Add `$group` stage with per-rating count, or add a separate `$facet` stage, and include `ratingDistribution: {1:n, 2:n, ...5:n}` in summary |
| P0 | Vendor — Delete Review | `DELETE /products/:productId/reviews/:reviewId` is author-only; vendor cannot delete reviews on own products | **Confirmed.** Service checks `existingReview.user.toString() !== userId` and throws 403. `brandOwnerOnly` guard is not applied — any authenticated user can attempt deletion, but only the review's original author succeeds. | `src/product-reviews/product-review.service.ts:183-197`, `src/product-reviews/product-review.routes.ts:43-47` | Allow `brand_owner` to delete reviews on their own products: check that `req.user.role === brand_owner` AND the product's `brand` belongs to the authenticated user |
| P0 | Vendor — Returns | `PATCH /orders/:orderId/issues/:issueId/status` does not exist | **Confirmed.** `issue.routes.ts` has only `GET /:orderId/issues`, `GET /:orderId/issues/:issueId`, `POST /:orderId/issues`, and `POST /:orderId/cancel`. No status update route exists. | `src/order-issues/issue.routes.ts:1-35` | Implement `PATCH /orders/:orderId/issues/:issueId/status` with `admin` and `brand_owner` guards, transitions `submitted → under_review → resolved/rejected` |
| P0 | GET /brands/me — Dead Route | `GET /brands/me` is an unreachable dead route | **New bug (not in report).** `brand.routes.ts` registers `GET /:brandId` (public, no auth) BEFORE the `router.use(authenticate)` middleware and the `/me` route. Express matches `/brands/me` against `/:brandId` first; `brandParamsSchema` rejects `"me"` as an invalid ObjectId and returns 400. The `/me` handler is never invoked. | `src/brands/brand.routes.ts:36-62` (route order) | Move `router.get('/me', ...)` BEFORE the public `GET /:brandId` route, or restructure: put `/me` above `/:brandId` and apply `authenticate + brandOwnerOnly` inline |

---

## Confirmed Shape / Param Gaps

| Priority | Endpoint | Gap Type | Expected by UI/Mobile | Actual Codebase Behavior | Evidence | Required Fix |
|---|---|---|---|---|---|---|
| P0 | `POST /auth/login` | missing_response_field | `user.role` in login response for dashboard routing | Response returns `{user: {id, fullName, email, gender, phoneNumber, dob, createdAt}, token}` — no `role` | `src/auth/auth.service.ts:56-70` | Add `role: user.role` to `AuthResponse.user` in both login and register |
| P0 | `GET /users/profile` | missing_response_field | `role` in profile response | `UserProfileResponse` is `{id, fullName, email, gender, phoneNumber, dob, avatarUrl, createdAt, updatedAt}` — no `role` | `src/users/user.service.ts:20-29` | Add `role` to `UserProfileResponse` |
| P0 | `GET /admin/brand-owners/:brandOwnerId` | missing_response_field | `brandId` (and `brand.name`) to resolve vendor's brand for product listing | `formatBrandOwnerResponse` returns only user fields, no brand relationship | `src/admins/admin.service.ts:142-164` | Join Brand on `owner == brandOwnerId` and include `brandId`, `brand: {id, name}` |
| P1 | `GET /brands/:brandId/orders/:orderId` | missing_response_field | `timeline[]` for `OrderProgressTimeline` widget | `OrderMapper.toBrandDetailedResponse` delegates to `toDetailedResponse` which returns `{id, trackingId, brand, items, subtotal, shippingCost, total, status, shippingAddress, createdAt}` — no timeline | `src/orders/order.mapper.ts:105-118` | Add `timeline[]` to `BrandOrderDetailedResponse` (mirrors admin order detail timeline logic) |
| P1 | `GET /admin/orders` | missing_query_param | `search` (customer name, tracking ID), `sort` (createdAt, total) | `adminOrderListQuerySchema` accepts `page`, `limit`, `status` only. Service filter only applies `status` | `src/admins/admin.validations.ts:120-136`, `src/admins/admin-dashboard.service.ts:258-307` | Add `search` and `sort` to `adminOrderListQuerySchema` and apply in `getAdminOrders` filter/sort |
| P1 | `GET /brands/:brandId/orders` | missing_query_param | `search` (customer name, tracking ID), `sort` | `orderListQuerySchema` accepts `page`, `limit`, `status` only. `getBrandOrders` service applies `status` only | `src/orders/order.validations.ts:17-33`, `src/orders/order.service.ts:56-85` | Add `search` and `sort` to `orderListQuerySchema` and apply in `getBrandOrders` |
| P1 | `PUT /brands/:brandId` | missing_request_field | `imageUrl`, `logoUrl`, `coverUrl` (store visual identity) | `updateBrandSchema` is `createBrandSchema.partial()` = `{name?, description?}` only | `src/brands/brand.validations.ts:21`, `src/brands/brand.service.ts:69-108` | Add `imageUrl: z.string().url().optional()` (and logo/cover variants) to `updateBrandSchema` |
| P1 | `GET /products/:productId/reviews` | missing_response_field | `summary.ratingDistribution` (per-star count for `RatingBreakdownSection`) | Aggregation computes `{averageRating, totalReviews}` only. `toSummary` returns those two fields | `src/product-reviews/product-review.service.ts:67-81`, `src/product-reviews/product-review.mapper.ts:34-44` | Add per-rating distribution via `$group` + `$push` or `$cond` and include in response |

---

## Confirmed Auth / Scope Issues

| Priority | Endpoint | Intended Actor | Actual Auth Logic | Risk | Evidence | Required Fix |
|---|---|---|---|---|---|---|
| P0 | `POST /auth/login`, `POST /auth/register`, `GET /users/profile` | Admin, Brand Owner, Customer | Auth works correctly but `role` is never returned in the response. The middleware fetches `role` from DB (correct), but the response shape omits it. | Mobile cannot route to admin/vendor dashboard — routing requires knowing the user's role after login | `src/auth/auth.service.ts:51-70`, `src/auth/jwt.types.ts:1-6`, `src/users/user.service.ts:20-29` | Include `role` in login, register, and profile responses. Optionally add `role` to JWT payload for offline decoding. |
| P1 | `DELETE /products/:productId/reviews/:reviewId` | Brand Owner (for own products' reviews) | Only the review author (`existingReview.user === userId`) can delete. Any other authenticated user gets 403. No role-based check for brand ownership. | Vendors cannot moderate inappropriate reviews on their own products | `src/product-reviews/product-review.service.ts:183-197` | Check if `req.user.role === brand_owner` AND the product's brand belongs to the requester; allow deletion in that case |
| P1 | `GET /orders/:orderId/issues`, `GET /orders/:orderId/issues/:issueId` | Admin, Brand Owner | `getCustomerOrder` fetches `OrderModel.findOne({ _id: orderId, customer: customerId })`. Only the customer who placed the order can access issues. Admins and brand owners receive "Order not found" 404. | Admins and brand owners cannot view or manage customer issues | `src/order-issues/issue.service.ts:65-73` | Add role-based branching: admin gets unrestricted access; brand_owner checks if order's brand belongs to them; customer checks ownership as today |

---

## Missing Endpoints (Confirmed Not in Codebase)

> **Note:** The source report marked most of these ✅ because its assumption was that all contracted endpoints are implemented. After inspecting the actual routes, controllers, and services, all of the following are confirmed absent.

| Priority | Needed Endpoint | Needed By | Current Alternative | Why Alternative Fails | Recommended Implementation |
|---|---|---|---|---|---|
| P0 | `GET /admin/users` | Admin Users List screen — shows all users (admins, customers, vendors) | None | No listing endpoint at all | Add to `admin.routes.ts`; filter by `role` query param; add to `AdminService` |
| P0 | `GET /admin/users/stats` | Admin Users List — `UserStatCard` widgets | None | No stats endpoint | Add aggregate: `totalCustomers`, `totalBrandOwners`, `newRegistrations`, `growthPercentage` |
| P0 | `GET /admin/orders/stats` | Admin Orders List — `OrderStatCard` | None | None | Add aggregate: orders by status, `averageOrderValue`, `totalRevenue`, period comparison |
| P0 | `GET /admin/orders/issues` | Admin Returns screen — flat issues list | `GET /orders/:orderId/issues` (per-order only) | Scoped to one order; customer-only access; no global listing | Add admin-scoped endpoint that queries `IssueModel.find()` with `status`, `type` filters and pagination |
| P0 | `GET /admin/customers/:customerId` | Admin Customer Details | None | None | Add to `admin.routes.ts` + service: return user profile with aggregated order totals |
| P0 | `GET /admin/customers/:customerId/stats` | Customer Details stat cards | None | None | Aggregate `ordersByStatus`, `avgOrderValue`, `totalReturns` for the customer |
| P0 | `GET /admin/customers/:customerId/orders` | Customer order history table | None | None | Filter `OrderModel` by `customer == customerId` with pagination |
| P0 | `GET /admin/customers/:customerId/activity` | Customer activity timeline | None | None | Aggregate order events and reviews for the customer |
| P0 | `PUT /admin/customers/:customerId` | Admin edit customer | None | None | Extend `AdminService` with customer update; reuse user validation schema |
| P0 | `DELETE /admin/customers/:customerId` | Admin delete customer | None | None | `UserModel.findOneAndDelete({_id, role: customer})` |
| P0 | `GET /admin/brand-owners/:brandOwnerId/stats` | Vendor Details stat cards | None | None | Aggregate orders, revenue, products, rating, return count for the vendor's brand |
| P0 | `GET /admin/brand-owners/:brandOwnerId/revenue` | Vendor revenue chart | None | None | Time-bucketed revenue aggregate for the vendor's brand |
| P0 | `POST /admin/users` | Add New User screen (create admin or customer) | `POST /auth/register` | Register strips `role`, always creates `customer` | New admin-only endpoint accepting `{fullName, email, password, phoneNumber, gender, dob, role}` |
| P1 | `PATCH /admin/settings/payment-methods` | Admin Settings — payment toggles | `PATCH /admin/settings` | General settings only handles shipping/tax/support fields. No `methods[]` array accepted. | Add dedicated handler or extend settings schema with `paymentMethods[]` |
| P1 | `PATCH /admin/settings/notifications` | Admin Settings — notification toggles | `PATCH /admin/settings` | Same — no notification channels or templates in schema | Add `notifications: {channels, templates}` to settings schema |
| P1 | `GET /brands/:brandId/reviews` | Vendor Reviews screen — product reviews across the brand | `GET /products/:productId/reviews` (per-product only) | Scoped to one product; vendor cannot get an aggregated brand-level view | Add to `brand.routes.ts`: aggregate reviews for all products in the brand with `productId`, `rating` filter; include `ratingDistribution` in summary |
| P1 | `PATCH /orders/:orderId/issues/:issueId/status` | Admin/Vendor Returns — status update | None | Not implemented at all | Add to `issue.routes.ts` with `adminOnly` or `brandOwnerOrAdmin` guard; transition `submitted → under_review → resolved/rejected` |
| P1 | `GET /vendor/products/stats` | Vendor Products screen — `ProductSummaryCard` | None | Not implemented (vendor dashboard only has `/stats` and `/sales-chart`) | Add `GET /vendor/dashboard/products-stats` (or mount under `/vendor/products/stats`): aggregate `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `topSelling[]`, `averageRating` |

---

## Issues Not Reproduced / Already Implemented

| Reported Issue | Codebase Finding | Evidence | Conclusion |
|---|---|---|---|
| `GET /api/v1/categories` not documented in contracts — `AddProductCategoryCard` has no endpoint | Endpoint **EXISTS** and is publicly accessible without authentication | `src/categories/category.routes.ts:13` — `router.get('/', categoryController.getAllCategories)` registered and mounted at `v1Router.use('/categories', categoryRoutes)` in `src/routes/v1/index.ts` | **Report incorrect.** The report flagged this as a *contract documentation gap*, not a backend gap. The backend has `GET /api/v1/categories` fully implemented. Mobile can use it immediately. |
| Route collision risk: `GET /admin/orders/stats` and `GET /admin/orders/issues` may match `GET /admin/orders/:orderId` | The collision is **not currently applicable** because neither `stats` nor `issues` routes exist in `admin.routes.ts` | `src/admins/admin.routes.ts:72-89` — route order is `GET /orders` → `GET /orders/:orderId` → `PATCH /orders/:orderId/status`. No static sub-routes exist. | **Moot today, but must be addressed when implementing.** When adding `GET /admin/orders/stats` and `GET /admin/orders/issues`, they **must** be declared before `GET /admin/orders/:orderId` to prevent the collision. |

---

## Backend Routing Risks

### `/api/v1/brands/me` — Confirmed Dead Route

**Route declaration order in `src/brands/brand.routes.ts`:**
```
Line 33:  router.get('/', ...)                          # public — lists brands
Line 37:  router.get('/:brandId', validateParams(...))  # public — catches /brands/me HERE
Line 43:  router.get('/:brandId/categories', ...)       # public
Line 51:  router.get('/:brandId/products', ...)         # public
Line 59:  router.use(authenticate)                      # auth middleware
Line 62:  router.get('/me', brandOwnerOnly, ...)        # NEVER REACHED
```

**What happens for `GET /brands/me`:**
1. Express tests `GET /` — no match.
2. Express tests `GET /:brandId` — matches, sets `brandId = "me"`.
3. `validateParams(brandParamsSchema)` runs: `"me"` fails the `/^[0-9a-fA-F]{24}$/` ObjectId regex.
4. Middleware returns `400 Bad Request` — request ends here.
5. `authenticate` never runs. `/me` route is never reached.

**Status:** Confirmed routing bug. The `/me` handler at line 62 is dead code as written.

**Required fix:** Move `router.get('/me', brandOwnerOnly, brandController.getMyBrand)` to line 33 (before any `/:brandId` route), applying `authenticate` and `brandOwnerOnly` inline:

```ts
router.get('/me', authenticate, brandOwnerOnly, brandController.getMyBrand);
// Then the public /:brandId route
router.get('/:brandId', validateParams(brandParamsSchema), brandController.getBrand);
```

---

### `/api/v1/admin/orders/stats` and `/api/v1/admin/orders/issues` — Future Routing Risk

**Current state:** Neither route exists → no collision possible today.

**Required order when implementing:**
```ts
// CORRECT — static routes first
router.get('/orders/stats', adminController.getOrderStats);
router.get('/orders/issues', adminController.getOrderIssues);
router.get('/orders/:orderId', validateParams(...), adminController.getAdminOrderById);
router.patch('/orders/:orderId/status', ...);
```

If these two static routes are registered **after** `/:orderId`, Express will match `stats` and `issues` as `orderId` values, and the `validateParams` ObjectId check will return 400 (rejecting them as non-ObjectId strings). This means the static routes would be silently unreachable — no runtime crash, just wrong behavior. Must be declared before `:orderId`.

---

## Recommended Implementation Plan

### P0 — Must Fix Before UI/Mobile Integration

These gaps block any UI/mobile screen from functioning.

| Fix | File(s) to Change |
|---|---|
| Add `role` to login, register, and profile responses | `src/auth/auth.service.ts`, `src/auth/auth.models.ts`, `src/users/user.service.ts`, `src/users/user.models.ts` |
| Optionally add `role` to JWT payload | `src/auth/jwt.types.ts`, `src/auth/token.service.ts` |
| Fix `GET /brands/me` dead route (move before `/:brandId`) | `src/brands/brand.routes.ts` |
| Add `brandId` + `brand: {id, name}` to brand owner response | `src/admins/admin.service.ts`, `src/admins/admin.models.ts` |
| Add `imageUrl` to `PUT /brands/:brandId` update schema | `src/brands/brand.validations.ts`, `src/brands/brand.models.ts` |
| Implement `GET /admin/users` with `role` filter + pagination | `src/admins/admin.routes.ts`, `src/admins/admin.controller.ts`, `src/admins/admin.service.ts` |
| Implement `GET /admin/users/stats` | Same files |
| Implement `POST /admin/users` (admin-only user creation with `role`) | Same files |
| Implement `GET /admin/orders/stats` — **declare before `/:orderId`** | Same files |
| Implement `GET /admin/orders/issues` (flat, paginated, status+type filter) — **declare before `/:orderId`** | Same files |
| Implement `GET /admin/customers/:customerId` and all sub-endpoints | `src/admins/admin.routes.ts`, `src/admins/admin.controller.ts`, `src/admins/admin.service.ts` |
| Implement `GET /admin/brand-owners/:brandOwnerId/stats` and `/revenue` | Same files |
| Implement `PATCH /orders/:orderId/issues/:issueId/status` | `src/order-issues/issue.routes.ts`, `src/order-issues/issue.controller.ts`, `src/order-issues/issue.service.ts` |
| Add vendor access to issue endpoints (admin/brand_owner branching in issue service) | `src/order-issues/issue.service.ts` |
| Implement `GET /brands/:brandId/reviews` | `src/brands/brand.routes.ts`, `src/brands/brand.controller.ts`, `src/brands/brand.service.ts` |
| Add `ratingDistribution` to `GET /products/:productId/reviews` | `src/product-reviews/product-review.service.ts`, `src/product-reviews/product-review.mapper.ts`, `src/product-reviews/product-review.models.ts` |
| Implement `GET /vendor/dashboard/products-stats` | `src/vendor-dashboard/vendor-dashboard.routes.ts`, `src/vendor-dashboard/vendor-dashboard.controller.ts`, `src/admins/admin-dashboard.service.ts` |
| Add `timeline[]` to vendor order detail | `src/orders/order.mapper.ts`, `src/orders/order.models.ts` |

### P1 — Must Fix Before Go-Live

| Fix | File(s) to Change |
|---|---|
| Add `search` and `sort` params to `GET /admin/orders` | `src/admins/admin.validations.ts`, `src/admins/admin-dashboard.service.ts` |
| Add `search` and `sort` params to `GET /brands/:brandId/orders` | `src/orders/order.validations.ts`, `src/orders/order.service.ts` |
| Allow brand_owner to delete reviews on own products | `src/product-reviews/product-review.service.ts`, `src/product-reviews/product-review.routes.ts` |
| Implement `PATCH /admin/settings/payment-methods` | `src/admins/admin.routes.ts`, `src/admins/admin.controller.ts`, `src/admins/admin-dashboard.service.ts`, system settings entity |
| Implement `PATCH /admin/settings/notifications` | Same files |

### P2 — Cleanup / Contract Alignment

| Fix | Description |
|---|---|
| Update `dashboard-api-contracts.md` | Remove all ✅ statuses for endpoints that don't exist; reflect true codebase state |
| Add `role` notes to mobile contract | Document that role is now available in response; remove JWT-decode dependency |
| Write OpenAPI/Swagger decorators | Add route-level documentation inline with implementation |
| Add `GET /admin/users` search by `email`, `phoneNumber`, `fullName` | Contract requires text search across those three fields |
| Audit issue access control end-to-end | Ensure brand_owner can only see issues for their own brand's orders |

---

## Test Coverage Recommendations

| Area | Test Type | Scenario | Expected Result |
|---|---|---|---|
| Auth | E2E | `POST /auth/login` returns `user.role` | Response body has `data.user.role` equal to the user's role |
| Auth | E2E | `GET /users/profile` returns `user.role` | Response body has `data.user.role` |
| Auth | Unit | `registerSchema` strips unknown `role` field | Parsed output has no `role` key |
| Admin Users | E2E | `GET /admin/users?role=customer` as admin | Returns paginated customer list, non-customer roles excluded |
| Admin Users | Auth | `GET /admin/users` as customer | 403 Forbidden |
| Admin Users | E2E | `POST /admin/users` with `role=admin` | Creates admin; returned user has `role: "admin"` |
| Brand Owner Detail | E2E | `GET /admin/brand-owners/:id` for a vendor with a brand | Response includes `brandId` equal to the vendor's brand `_id` |
| Brand Owner Detail | E2E | `GET /admin/brand-owners/:id` for a vendor without a brand | Response has `brandId: null` |
| Brands Me | E2E | `GET /brands/me` as authenticated brand owner | Returns 200 with brand data (after routing fix) |
| Brands Me | E2E | `GET /brands/me` as unauthenticated user | 401 Unauthorized (not 400 Bad Request) |
| Brand Update | E2E | `PUT /brands/:brandId` with `imageUrl` | 200; returned brand has `imageUrl` updated |
| Brand Update | E2E | `PUT /brands/:brandId` with unknown field | 400 or field silently ignored |
| Product Reviews | E2E | `GET /products/:productId/reviews` | Response `data.summary` includes `ratingDistribution.1` through `ratingDistribution.5` |
| Review Delete | Auth | `DELETE /products/:productId/reviews/:reviewId` as brand_owner who owns the product | 200 (allowed after fix) |
| Review Delete | Auth | `DELETE /products/:productId/reviews/:reviewId` as brand_owner who does NOT own the product | 403 Forbidden |
| Vendor Orders | E2E | `GET /brands/:brandId/orders/:orderId` | Response includes `timeline[]` array with at least one entry |
| Admin Orders | E2E | `GET /admin/orders?search=john` | Returns orders where customer name matches |
| Admin Orders | E2E | `GET /admin/orders/stats` | Returns order count breakdown and revenue (after implementing; declared BEFORE `/:orderId`) |
| Admin Orders | Routing | `GET /admin/orders/stats` route declared before `GET /admin/orders/:orderId` | 200 (not 400 ObjectId validation error) |
| Issues | Auth | `GET /orders/:orderId/issues` as admin | 200 (after fix — currently 404) |
| Issues | Auth | `PATCH /orders/:orderId/issues/:issueId/status` as brand_owner | 200 with updated status |
| Issues | Auth | `PATCH /orders/:orderId/issues/:issueId/status` as customer | 403 Forbidden |
| Issues | E2E | Issue status transition `submitted → under_review` | 200; `data.issue.status == "under_review"` |
| Issues | E2E | Invalid issue status transition `resolved → submitted` | 400 Bad Request |
| Brand Reviews | E2E | `GET /brands/:brandId/reviews` | Returns paginated reviews with `summary.ratingDistribution` |
| Brand Reviews | E2E | `GET /brands/:brandId/reviews?productId=...` | Reviews filtered to that product only |
| Vendor Products Stats | E2E | `GET /vendor/dashboard/products-stats` | Returns `totalProducts`, `lowStockProducts`, `outOfStockProducts`, `topSelling[]`, `averageRating` |
