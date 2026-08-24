# Labees Dashboard — Comprehensive API Requirements

A detailed mapping of all endpoints needed by the dashboard, organized by role and screen.
Focuses on *what data is needed*, not *what specific fields* — backend decides structure.

**Legend:**
- ✅ **Available** — endpoint exists in backend and covers the need
- ⚠️ **Partial** — endpoint exists but missing some required capabilities (search, sort, filters)
- 📋 **Contracted** — endpoint does not exist yet but is fully documented in the API contracts; shape confirmed, pending implementation
- ❌ **No Contract** — requirement has no documented endpoint in the API contracts at all

---

# AUTH

## Section: Authentication

### Screen: Login (`LoginScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Authenticate user (email/password) | ✅ Available | `POST /api/v1/auth/login` | `LoginFormFields` widget |
| Store authentication token | ✅ Available | Token from `POST /api/v1/auth/login` | `SharedPrefHelper` |
| Route to appropriate dashboard (Admin/Vendor) | ✅ Available | Token includes user role | `go_router` navigation |

### Screen: Create Account (`CreateAccountScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Register new user account | ✅ Available | `POST /api/v1/auth/register` | `CreateAccountText`, form fields |
| Receive authentication token | ✅ Available | Token from `POST /api/v1/auth/register` | `SharedPrefHelper` |
| Navigate to OTP verification | ✅ Available | `POST /api/v1/auth/register` response | Route navigation |

### Screen: Forgot Password (`ResetPasswordScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Request password reset | ✅ Available | `POST /api/v1/auth/forget-password` | Phone number input field |
| Receive OTP code | ✅ Available | Response from endpoint | Success feedback |

### Screen: Verify OTP (`VerifyOtpScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Verify 6-digit OTP code | 📋 Contracted | `POST /api/v1/auth/verify-otp` — returns `resetToken` valid 10 min | OTP input field |
| Receive reset token for next step | 📋 Contracted | Response from `POST /api/v1/auth/verify-otp` — `{ verified, resetToken, expiresAt }` | Route navigation to new password screen |

### Screen: New Password (`NewPasswordScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Reset password with new credentials | ✅ Available | `POST /api/v1/auth/reset-password` | Password form fields |

### Screen: Edit Profile (Password Management)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Change current password | ✅ Available | `POST /api/v1/auth/change-password` | `ChangePasswordSection` widget |

---

# ADMIN

## Section: Dashboard

### Screen: Admin Dashboard (`AdminDashboardScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch dashboard statistics | ✅ Available | `GET /api/v1/admin/dashboard/stats` | `DashboardStatCard` widgets |
| Fetch sales performance data | ✅ Available | `GET /api/v1/admin/dashboard/sales-chart` | `SalesPerformanceChart` widget |

---

## Section: Users Management

### Screen: Users List (`UsersManagementScreen`)
> Note: `GET /api/v1/admin/brand-owners` (pagination only, no search/sort) can serve as an interim fallback for the vendor-only view until the contracted unified endpoint is implemented.

| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch paginated users list (all roles) | 📋 Contracted | `GET /api/v1/admin/users` — full-text search, role filter, sort, pagination all documented | Users table (`AppTable` widget) |
| Search users | 📋 Contracted | `GET /api/v1/admin/users?search=...` — matches fullName, email, phoneNumber | `AppTextFormField` search bar |
| Filter by user type (Vendor/Customer) | 📋 Contracted | `GET /api/v1/admin/users?role=brand_owner\|customer` — role filter documented | Filter chips |
| Fetch user statistics | 📋 Contracted | `GET /api/v1/admin/users/stats` — counts by role, new registrations, growth percentage documented | `AppStatCard` widgets |

### Screen: Add New User (`AddNewUserScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Create vendor account | ✅ Available | `POST /api/v1/admin/brand-owners` | Vendor form submission |
| Create customer account | ✅ Available | `POST /api/v1/auth/register` with role=customer | Customer form submission |
| Create admin account | ✅ Available | `POST /api/v1/auth/register` with role=admin | Admin form submission |

### Screen: Vendor Details (`VendorDetailsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch vendor information | ✅ Available | `GET /api/v1/admin/brand-owners/:brandOwnerId` | `VendorDetailInfoPanel` widget |
| Fetch vendor statistics | 📋 Contracted | `GET /api/v1/admin/brand-owners/:brandOwnerId/stats` — orders, revenue, products, avgRating, returnCount documented | `VendorDetailStatCard` widgets |
| Fetch vendor products | ✅ Available | `GET /api/v1/brands/:brandId/products` | `VendorProductsTable` widget |
| Fetch vendor revenue data | 📋 Contracted | `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue` — time-bucketed revenue + orderCount documented | `VendorPerformanceCard` widget |
| Update vendor information | ✅ Available | `PUT /api/v1/admin/brand-owners/:brandOwnerId` | `VendorDetailInfoPanel` edit form |
| Delete vendor account | ✅ Available | `DELETE /api/v1/admin/brand-owners/:brandOwnerId` | Delete action buttons |

### Screen: Customer Details (`CustomerDetailsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch customer information | 📋 Contracted | `GET /api/v1/admin/customers/:customerId` — full profile with totalOrders, totalSpent documented | `CustomerInfoCard` widget |
| Fetch customer statistics | 📋 Contracted | `GET /api/v1/admin/customers/:customerId/stats` — orders by status, avgOrderValue, totalReturns documented | `VendorDetailStatCard` widgets |
| Fetch customer order history | 📋 Contracted | `GET /api/v1/admin/customers/:customerId/orders` — paginated order list with brand info documented | `CustomerOrderHistoryTable` widget |
| Fetch customer activity insights | 📋 Contracted | `GET /api/v1/admin/customers/:customerId/activity` — timeline of order_placed, review_added events documented | `CustomerActivityInsightsCard` widget |
| Update customer information | 📋 Contracted | `PUT /api/v1/admin/customers/:customerId` — partial update documented | Customer edit form |
| Delete customer account | 📋 Contracted | `DELETE /api/v1/admin/customers/:customerId` — documented | Delete action |

---

## Section: Orders

### Screen: Orders Management (`AdminOrdersManagementScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch all orders (paginated) | ✅ Available | `GET /api/v1/admin/orders` | `AppTable` widget (orders table) |
| Search orders | ⚠️ Partial | `GET /api/v1/admin/orders` — status filter works; search by customer name or tracking ID not implemented | `AppTextFormField` search bar |
| Filter/sort orders | ⚠️ Partial | `GET /api/v1/admin/orders?status=...` — status filter works; sort not supported | Filter chips, column headers |
| Fetch order statistics | 📋 Contracted | `GET /api/v1/admin/orders/stats` — status breakdown, avgOrderValue, revenue, period comparison documented | `AppStatCard` widgets |

### Screen: Order Details (`OrderDetailsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch order details | ✅ Available | `GET /api/v1/admin/orders/:orderId` | `OrderProgressTimeline`, `InfoCell` widgets |
| Fetch customer information | ✅ Available | Embedded in order response — `customer` object with id, fullName, email, phone | Customer info section |
| Fetch order items | ✅ Available | Embedded in order response — `items` array with product, variantDetails, quantity, priceAtPurchase, lineTotal | `OrderItemsTable` widget |
| Fetch payment information | ✅ Available | Embedded in order response — `subtotal`, `shippingCost`, `total` | Payment section |
| Fetch delivery details | ✅ Available | Embedded in order response — `shippingAddress` object | Delivery section |
| Update order status | ✅ Available | `PATCH /api/v1/admin/orders/:orderId/status` | `OrderDetailsActionRow` button |

---

## Section: Returns (Order Issues)

### Screen: Returns Management (`ProcessReturnsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch all return requests (aggregated) | 📋 Contracted | `GET /api/v1/admin/orders/issues` — flat list with status/type filters and customer context documented | `ReturnCard` list (left panel) |
| Search returns | 📋 Contracted | `GET /api/v1/admin/orders/issues?status=...&type=...` — status and issue type filters documented | `ReturnSearchBar` widget |
| Filter returns by status/type | 📋 Contracted | `GET /api/v1/admin/orders/issues?status=submitted&type=damaged_item` — documented | `ReturnFilterChip` widgets |
| Update issue status (resolve/reject) | 📋 Contracted | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` — transitions: submitted→under_review→resolved\|rejected documented | `ReturnDetailCard` action button |
| Fetch return details | ✅ Available | `GET /api/v1/orders/:orderId/issues/:issueId` | `ReturnDetailCard` widget (right panel) |

---

## Section: System Settings

### Screen: System Settings (`AdminSystemSettingsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch platform configuration | ✅ Available | `GET /api/v1/admin/settings` | Settings form fields |
| Update platform configuration | ✅ Available | `PATCH /api/v1/admin/settings` (Super Admin only) | Save settings button |
| Manage payment method toggles | 📋 Contracted | `PATCH /api/v1/admin/settings/payment-methods` — credit_card, cod, apple_pay enable/disable documented | Payment toggle switches |
| Manage notification toggles | 📋 Contracted | `PATCH /api/v1/admin/settings/notifications` — channels (push, sms, email) and templates documented | Notification toggle switches |

### Screen: Edit Profile (`EditProfileScreen` — Admin)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch user profile data | ✅ Available | `GET /api/v1/users/profile` | `ProfileInformationSection` widget |
| Update user profile | ✅ Available | `PUT /api/v1/users/profile` | Profile form submission |
| Upload avatar | ✅ Available | `POST /api/v1/uploads/images` — returns `fileId` + `url`; pass `avatarUrl` to profile update | Avatar upload |
| Manage addresses | ✅ Available | `GET /api/v1/addresses` | `ManageAddressesSection` widget |
| Change password | ✅ Available | `POST /api/v1/auth/change-password` | `ChangePasswordSection` widget |

---

# VENDOR

## Section: Dashboard

### Screen: Vendor Dashboard (`VendorDashboardScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch vendor statistics | ✅ Available | `GET /api/v1/vendor/dashboard/stats` | `DashboardStatCard` widgets |
| Fetch sales performance data | ✅ Available | `GET /api/v1/vendor/dashboard/sales-chart` | `SalesPerformanceChart` widget |

---

## Section: Orders

### Screen: Orders List (`VendorOrdersScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch vendor orders (paginated) | ⚠️ Partial | `GET /api/v1/brands/:brandId/orders?page=X&limit=Y` — pagination works; search/sort not supported | `OrdersTable` widget |
| Search orders | ⚠️ Partial | `GET /api/v1/brands/:brandId/orders` — search by customer or tracking ID not implemented | `OrdersSearchBar` widget |
| Filter orders by status | ✅ Available | `GET /api/v1/brands/:brandId/orders?status=...` | `OrdersFilterChip` widgets |
| Sort orders | ⚠️ Partial | Sort params not implemented | Sort functionality |

### Screen: Order Details (`OrderDetailsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch order details | ✅ Available | `GET /api/v1/brands/:brandId/orders/:orderId` | `OrderProgressTimeline`, `InfoCell` widgets |
| Fetch customer information | ✅ Available | Embedded in order response — `customer` object with id, fullName, email, phone | Customer info section |
| Fetch order items | ✅ Available | Embedded in order response — `items` array with product, variantDetails, quantity, priceAtPurchase, lineTotal | `OrderItemsTable` widget |
| Fetch payment information | ✅ Available | Embedded in order response — `subtotal`, `shippingCost`, `total` | Payment section |
| Fetch delivery details | ✅ Available | Embedded in order response — `shippingAddress` object | Delivery section |
| Update order status | ✅ Available | `PATCH /api/v1/brands/:brandId/orders/:orderId/status` | `OrderDetailsActionRow` button |

---

## Section: Products

### Screen: Manage Products (`ManageProductsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch products list (paginated) | ✅ Available | `GET /api/v1/products?page=X&limit=Y&brandId=...` | `ProductListingTable` widget |
| Search products | ✅ Available | `GET /api/v1/products?search=...` — search by product name confirmed | `ManageProductsSearchBar` widget |
| Filter by category | ✅ Available | `GET /api/v1/products?categoryId=...` or `?categoryIds=...` — confirmed | Filter chips |
| Fetch product statistics | 📋 Contracted | `GET /api/v1/vendor/products/stats` — totalProducts, lowStock, outOfStock, topSelling, avgRating documented | `ProductSummaryCard` widgets |

### Screen: Add/Edit Product (`AddEditProductScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Create new product | ✅ Available | `POST /api/v1/products` | Form submission button |
| Fetch product data (edit mode) | ✅ Available | `GET /api/v1/products/:productId` | Pre-populate form fields |
| Update product | ✅ Available | `PUT /api/v1/products/:productId` | Form submission button |
| Delete product | ✅ Available | `DELETE /api/v1/products/:productId` | Delete button |
| Upload product images | ✅ Available | `POST /api/v1/uploads/images` | `AddProductUploadCard` widget |
| Add product variant | ✅ Available | `POST /api/v1/products/variants` (productId in body) | Variant submission |
| Edit product variant | ✅ Available | `PUT /api/v1/products/variants` (productId + variantIndex in body) | Variant edit |
| Delete product variant | ✅ Available | `DELETE /api/v1/products/variants` (productId + variantIndex in body) | Variant delete |
| Fetch categories | ✅ Available | `GET /api/v1/categories` | `AddProductCategoryCard` picker |

---

## Section: Store Profile

### Screen: Store Profile View (`StoreProfileScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch store information | ✅ Available | `GET /api/v1/brands/me` | `StoreProfileHero` widget |
| Fetch store categories | ✅ Available | `GET /api/v1/brands/:brandId/categories` | `BrandCategoriesTabBar` widget |
| Fetch store products | ✅ Available | `GET /api/v1/brands/:brandId/products` | Product grid |

### Screen: Edit Store Profile (`EditStoreProfileScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch store information | ✅ Available | `GET /api/v1/brands/me` | Form fields |
| Update store information | ✅ Available | `PUT /api/v1/brands/:brandId` | Form submission |
| Upload store assets | ✅ Available | `POST /api/v1/uploads/images` — returns `fileId` + `url` | `VisualIdentitySection` upload |
| Fetch store sections/categories | ✅ Available | `GET /api/v1/brands/:brandId/categories` | `StoreSectionsGroup` widget |
| Add store section | 📋 Contracted | `POST /api/v1/brands/:brandId/sections` — title, description, productIds, displayOrder, isActive documented | Add new section button |
| Update store section | 📋 Contracted | `PUT /api/v1/brands/:brandId/sections/:sectionId` — partial update documented | Edit section |
| Delete store section | 📋 Contracted | `DELETE /api/v1/brands/:brandId/sections/:sectionId` — documented (products not deleted) | Remove section |

---

## Section: Reviews

### Screen: Products Reviews (`ProductsReviewsScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch all product reviews (aggregated) | 📋 Contracted | `GET /api/v1/brands/:brandId/reviews` — with summary (avgRating, totalReviews, ratingDistribution) documented | `ProductReviewTable` widget |
| Filter by product | 📋 Contracted | `GET /api/v1/brands/:brandId/reviews?productId=...` — productId filter documented | Filter |
| Filter by rating | 📋 Contracted | `GET /api/v1/brands/:brandId/reviews?rating=...` — rating filter (1-5) documented | `RatingFilterChip` widgets |

### Screen: Product Review Detail (`ProductReviewDetailScreen`)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch product review summary | ✅ Available | `GET /api/v1/products/:productId/reviews` | `ProductRatingSummary` widget |
| Fetch rating breakdown | ✅ Available | `GET /api/v1/products/:productId/reviews` — `summary` object included in response | `RatingBreakdownSection` widget |
| Fetch individual reviews | ✅ Available | `GET /api/v1/products/:productId/reviews` | `ReviewCard` widgets |
| Delete inappropriate review | ✅ Available | `DELETE /api/v1/products/:productId/reviews/:reviewId` | Delete action |

---

## Section: Returns (Order Issues)

### Screen: Returns Management (`ProcessReturnsScreen`)
> Note: Section 3.6 of the API contracts explicitly states vendor uses the same endpoints as Section 2.5 Returns & Order Issues. The auth/role-scope mechanism — whether the admin `GET /api/v1/admin/orders/issues` endpoint is scoped by role, or a dedicated `GET /api/v1/vendor/orders/issues` route will be added — needs confirmation from the backend team before wiring up.

| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch vendor return requests (aggregated) | 📋 Contracted | `GET /api/v1/admin/orders/issues` — Section 3.6 references Section 2.5 for vendor; status/type filters documented; role-scope mechanism pending backend confirmation | `ReturnCard` list |
| Search returns | 📋 Contracted | `GET /api/v1/admin/orders/issues?status=...&type=...` — per Section 3.6 reference to Section 2.5; pending role-scope confirmation | `ReturnSearchBar` widget |
| Filter returns | 📋 Contracted | `GET /api/v1/admin/orders/issues?status=...&type=...` — per Section 3.6 reference to Section 2.5; pending role-scope confirmation | `ReturnFilterChip` widgets |
| Update issue status (resolve/reject) | 📋 Contracted | `PATCH /api/v1/orders/:orderId/issues/:issueId/status` — same endpoint as admin, brand_owner auth documented | Action button |
| Fetch return details | ✅ Available | `GET /api/v1/orders/:orderId/issues/:issueId` | `ReturnDetailCard` widget |

### Screen: Edit Profile (`EditProfileScreen` — Vendor)
| Operation | Status | Backend Endpoint | Used in Screen Component |
|---|---|---|---|
| Fetch user profile data | ✅ Available | `GET /api/v1/users/profile` | `ProfileInformationSection` widget |
| Update user profile | ✅ Available | `PUT /api/v1/users/profile` | Profile form submission |
| Upload avatar | ✅ Available | `POST /api/v1/uploads/images` — returns `fileId` + `url`; pass `avatarUrl` to profile update | Avatar upload |
| Manage addresses | ✅ Available | `GET /api/v1/addresses` | `ManageAddressesSection` widget |
| Change password | ✅ Available | `POST /api/v1/auth/change-password` | `ChangePasswordSection` widget |

---

# SUMMARY

## Endpoint Status Counts

| Role | ✅ Available | ⚠️ Partial | 📋 Contracted | ❌ No Contract | Total Operations |
|---|---|---|---|---|---|
| Auth | 8 | 0 | 2 | 0 | 10 |
| Admin | 23 | 4 | 20 | 0 | 47 |
| Vendor | 38 | 3 | 12 | 2 | 55 |
| **Total** | **69** | **7** | **34** | **2** | **112** |

## ❌ True Gaps — Requirements With No Contract

These are requirements the dashboard needs but have **no documented endpoint** in the API contracts at all. These must be discussed and contracted with the backend team before implementation.

1. **Product stock filter** — `GET /api/v1/products` has no `?stock=` or `?inStock=` param in the contract. Needed by `ManageProductsScreen` stock filter chip.
2. **Reviews text search** — `GET /api/v1/brands/:brandId/reviews` supports `rating` and `productId` filters but no free-text `search` param. Needed by `ProductsReviewsSearchBar`.

## 📋 Contracted — Pending Backend Implementation

All the following have confirmed contracts (shape agreed upon). Safe to build UI against mock data matching the contract shape.

**Auth:**
- `POST /api/v1/auth/verify-otp`

**Admin:**
- `GET /api/v1/admin/users` (unified list with role filter)
- `GET /api/v1/admin/users/stats`
- `GET /api/v1/admin/brand-owners/:brandOwnerId/stats`
- `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue`
- `GET /api/v1/admin/customers` + all sub-routes (7 endpoints)
- `GET /api/v1/admin/orders/stats`
- `GET /api/v1/admin/orders/issues` (aggregated, with status/type filter)
- `PATCH /api/v1/orders/:orderId/issues/:issueId/status`
- `PATCH /api/v1/admin/settings/payment-methods`
- `PATCH /api/v1/admin/settings/notifications`

**Vendor:**
- `GET /api/v1/vendor/products/stats`
- `POST/PUT/DELETE /api/v1/brands/:brandId/sections`
- `GET /api/v1/brands/:brandId/reviews` (with rating + productId filter)
- `GET /api/v1/admin/orders/issues` (vendor-scoped, per Section 3.6 — role-scope mechanism TBD with backend)
- `PATCH /api/v1/orders/:orderId/issues/:issueId/status` (shared with admin)

## ⚠️ Partial Endpoints — Search/Sort Gaps to Resolve

These endpoints exist and cover the core use case but are missing params the dashboard needs:

1. **`GET /api/v1/admin/orders`** — status filter works; search by customer name or tracking ID not implemented; sort not implemented
2. **`GET /api/v1/brands/:brandId/orders`** — pagination + status filter work; search by customer/tracking ID and sort not implemented

## Resolved Since Previous Version

Previously ❌ Missing, now ✅ Available:
- `GET /api/v1/admin/dashboard/stats` + `sales-chart`
- `GET /api/v1/admin/orders` + `GET /api/v1/admin/orders/:orderId`
- `PATCH /api/v1/admin/orders/:orderId/status`
- `GET /api/v1/admin/settings` + `PATCH /api/v1/admin/settings`
- `GET /api/v1/vendor/dashboard/stats` + `sales-chart`
- `GET /api/v1/brands/:brandId/orders/:orderId` (full response shape confirmed)
- `GET /api/v1/products?search=...` + `?categoryId=...`
- `POST /api/v1/uploads/images`

## Excluded Sections (no screens in codebase)

- ❌ **Admin Help Desk** — no screens implemented
- ❌ **Admin Banners** — no screens implemented

## Next Steps

1. **Priority 1**: Agree with backend on the 2 ❌ No Contract gaps — product stock filter and reviews text search
2. **Priority 1b**: Confirm vendor returns role-scope mechanism with backend (same `GET /api/v1/admin/orders/issues` endpoint filtered by role, or a dedicated vendor route) — this unblocks vendor `ProcessReturnsScreen`
3. **Priority 2**: Build UI screens against mock data matching 📋 Contracted response shapes
4. **Priority 3**: Add search/sort params to the 2 ⚠️ Partial list endpoints
5. **Priority 4**: Wire up cubit/repository layers as contracted endpoints become available
