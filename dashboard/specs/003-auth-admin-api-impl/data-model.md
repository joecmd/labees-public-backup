# Data Model: Auth (Login) and Admin API Integration

**Branch**: `003-auth-admin-api-impl` | **Date**: 2026-06-13

All models are `@JsonSerializable`. Generated concrete class names follow `[Feature][Entity]Model`.
Enums (all below) are declared in `lib/core/helpers/constants.dart` with `@JsonValue` on every variant.

---

## Enum Changes Required in `constants.dart`

### `UserRole` (UPDATE)

```dart
enum UserRole {
  @JsonValue('admin')      admin,
  @JsonValue('super_admin') superAdmin,    // NEW
  @JsonValue('brand_owner') brandOwner,
  @JsonValue('customer')   customer,       // RENAMED from member
}
```

### `OrderStatus` (UPDATE + ADD)

```dart
enum OrderStatus {
  @JsonValue('pending')                pending(20),
  @JsonValue('preparing')              preparing(40),
  @JsonValue('cancellation_requested') cancellationRequested(30),  // NEW
  @JsonValue('out_for_delivery')       outForDelivery(70),         // FIXED (was 'out for delivery')
  @JsonValue('delivered')              delivered(100),
  @JsonValue('cancelled')              cancelled(0);

  final int percentage;
  const OrderStatus(this.percentage);
}
```

### `DashboardPeriod` (NEW)

```dart
enum DashboardPeriod {
  @JsonValue('daily')   daily,
  @JsonValue('weekly')  weekly,
  @JsonValue('monthly') monthly,
}
```

### `IssueType` (NEW)

```dart
enum IssueType {
  @JsonValue('missing_item')  missingItem,
  @JsonValue('wrong_item')    wrongItem,
  @JsonValue('damaged_item')  damagedItem,
  @JsonValue('late_order')    lateOrder,
}
```

### `IssueStatus` (NEW)

```dart
enum IssueStatus {
  @JsonValue('submitted')    submitted,
  @JsonValue('under_review') underReview,
  @JsonValue('resolved')     resolved,
  @JsonValue('rejected')     rejected,
}
```

---

## 1. Auth Feature

### `LoginRequestModel`
_Request body for `POST /api/v1/auth/login`_

| Field      | Type     | JSON key   | Notes |
|------------|----------|------------|-------|
| `email`    | `String` | `email`    |       |
| `password` | `String` | `password` |       |

### `LoginUserModel`
_Nested `user` object in login success response_

| Field         | Type         | JSON key      | Notes |
|---------------|--------------|---------------|-------|
| `id`          | `String`     | `id`          |       |
| `fullName`    | `String`     | `fullName`    |       |
| `email`       | `String`     | `email`       |       |
| `gender`      | `Gender?`    | `gender`      | enum; nullable if API omits |
| `phoneNumber` | `String?`    | `phoneNumber` |       |
| `dob`         | `DateTime?`  | `dob`         | ISO-8601 |
| `role`        | `UserRole?`  | `role`        | nullable fallback if API omits (see Research §1) |
| `createdAt`   | `DateTime?`  | `createdAt`   |       |

### `LoginResponseModel`
_Top-level `data` object in login success response_

| Field  | Type             | JSON key | Notes |
|--------|------------------|----------|-------|
| `user` | `LoginUserModel` | `user`   |       |
| `token`| `String`         | `token`  |       |

---

## 2. Admin Dashboard Feature

### `AdminDashboardStatsModel`
_Response data for `GET /api/v1/admin/dashboard/stats`_

| Field            | Type                         | JSON key          | Notes |
|------------------|------------------------------|-------------------|-------|
| `period`         | `DashboardPeriod`            | `period`          |       |
| `totalUsers`     | `int`                        | `totalUsers`      |       |
| `totalOrders`    | `int`                        | `totalOrders`     |       |
| `totalRevenue`   | `double`                     | `totalRevenue`    |       |
| `activeVendors`  | `int`                        | `activeVendors`   |       |
| `statusBreakdown`| `List<OrderStatusCountModel>`| `statusBreakdown` |       |

### `OrderStatusCountModel`

| Field    | Type          | JSON key | Notes |
|----------|---------------|----------|-------|
| `status` | `OrderStatus` | `status` |       |
| `count`  | `int`         | `count`  |       |

### `SalesChartResponseModel`
_Response data for `GET /api/v1/admin/dashboard/sales-chart`_

| Field    | Type                    | JSON key | Notes |
|----------|-------------------------|----------|-------|
| `period` | `DashboardPeriod`       | `period` |       |
| `data`   | `List<SalesChartPoint>` | `data`   |       |

### `SalesChartPoint`

| Field        | Type     | JSON key     | Notes |
|--------------|----------|--------------|-------|
| `date`       | `String` | `date`       | `yyyy-MM-dd`; keep as String for chart labels |
| `sales`      | `double` | `sales`      | admin chart uses `sales` key |
| `orderCount` | `int`    | `orderCount` |       |

---

## 3. Users Management Feature

### `AdminUserModel`
_One item from `GET /api/v1/admin/users`_

| Field         | Type        | JSON key      | Notes |
|---------------|-------------|---------------|-------|
| `id`          | `String`    | `id`          |       |
| `fullName`    | `String`    | `fullName`    |       |
| `email`       | `String`    | `email`       |       |
| `gender`      | `Gender?`   | `gender`      |       |
| `phoneNumber` | `String?`   | `phoneNumber` |       |
| `role`        | `UserRole`  | `role`        |       |
| `createdAt`   | `DateTime`  | `createdAt`   |       |
| `updatedAt`   | `DateTime?` | `updatedAt`   |       |

### `UsersListResponseModel`

| Field        | Type                    | JSON key     | Notes |
|--------------|-------------------------|--------------|-------|
| `users`      | `List<AdminUserModel>`  | `users`      |       |
| `pagination` | `PaginationModel`       | `pagination` |       |

### `UserStatsModel`
_Response data for `GET /api/v1/admin/users/stats`_

| Field               | Type   | JSON key            | Notes |
|---------------------|--------|---------------------|-------|
| `period`            | `DashboardPeriod` | `period`  |       |
| `totalCustomers`    | `int`  | `totalCustomers`    |       |
| `totalBrandOwners`  | `int`  | `totalBrandOwners`  |       |
| `newRegistrations`  | `int`  | `newRegistrations`  |       |

### `CreateUserRequestModel`
_Request body for `POST /api/v1/admin/brand-owners` (and future user creation endpoints)_

| Field             | Type     | JSON key            | Notes |
|-------------------|----------|---------------------|-------|
| `fullName`        | `String` | `fullName`          |       |
| `email`           | `String` | `email`             |       |
| `password`        | `String` | `password`          |       |
| `confirmPassword` | `String` | `confirmPassword`   |       |
| `phoneNumber`     | `String` | `phoneNumber`       |       |
| `gender`          | `Gender` | `gender`            |       |
| `dob`             | `String` | `dob`               | `yyyy-MM-dd` |

---

## 4. Vendor Details Feature

### `BrandOwnerDetailModel`
_Response data for `GET /api/v1/admin/brand-owners/:id`_

| Field         | Type               | JSON key      | Notes |
|---------------|--------------------|---------------|-------|
| `id`          | `String`           | `id`          |       |
| `fullName`    | `String`           | `fullName`    |       |
| `email`       | `String`           | `email`       |       |
| `gender`      | `Gender?`          | `gender`      |       |
| `phoneNumber` | `String?`          | `phoneNumber` |       |
| `dob`         | `DateTime?`        | `dob`         |       |
| `role`        | `UserRole`         | `role`        |       |
| `brand`       | `BrandSummaryModel?` | `brand`     | nullable — see Research §7 |
| `createdAt`   | `DateTime`         | `createdAt`   |       |
| `updatedAt`   | `DateTime?`        | `updatedAt`   |       |

### `BrandSummaryModel`
_Nested brand info within brand owner response_

| Field  | Type     | JSON key | Notes |
|--------|----------|----------|-------|
| `id`   | `String` | `id`     | used as `brandId` in subsequent calls |
| `name` | `String` | `name`   |       |

### `BrandOwnerListItemModel`
_One item from `GET /api/v1/admin/brand-owners`_

| Field         | Type        | JSON key      | Notes |
|---------------|-------------|---------------|-------|
| `id`          | `String`    | `id`          |       |
| `fullName`    | `String`    | `fullName`    |       |
| `email`       | `String`    | `email`       |       |
| `phoneNumber` | `String?`   | `phoneNumber` |       |
| `role`        | `UserRole`  | `role`        |       |
| `createdAt`   | `DateTime`  | `createdAt`   |       |

### `BrandOwnerStatsModel`
_Response for `GET /api/v1/admin/brand-owners/:id/stats` (MISSING)_

| Field          | Type              | JSON key        | Notes |
|----------------|-------------------|-----------------|-------|
| `brandOwnerId` | `String`          | `brandOwnerId`  |       |
| `period`       | `DashboardPeriod` | `period`        |       |
| `totalOrders`  | `int`             | `totalOrders`   |       |
| `totalRevenue` | `double`          | `totalRevenue`  |       |
| `totalProducts`| `int`             | `totalProducts` |       |
| `avgRating`    | `double`          | `avgRating`     |       |
| `returnCount`  | `int`             | `returnCount`   |       |

### `VendorRevenueChartModel`
_Response for `GET /api/v1/admin/brand-owners/:id/revenue` (MISSING)_

| Field    | Type                       | JSON key | Notes |
|----------|----------------------------|----------|-------|
| `period` | `DashboardPeriod`          | `period` |       |
| `data`   | `List<RevenueChartPoint>`  | `data`   |       |

### `RevenueChartPoint`

| Field        | Type     | JSON key     | Notes |
|--------------|----------|--------------|-------|
| `date`       | `String` | `date`       |       |
| `revenue`    | `double` | `revenue`    |       |
| `orderCount` | `int`    | `orderCount` |       |

---

## 5. Customer Details Feature

### `CustomerListItemModel`
_One item from `GET /api/v1/admin/customers`_

| Field         | Type     | JSON key      | Notes |
|---------------|----------|---------------|-------|
| `id`          | `String` | `id`          |       |
| `fullName`    | `String` | `fullName`    |       |
| `email`       | `String` | `email`       |       |
| `phoneNumber` | `String?`| `phoneNumber` |       |
| `totalOrders` | `int?`   | `totalOrders` |       |
| `totalSpent`  | `double?`| `totalSpent`  |       |
| `createdAt`   | `DateTime`| `createdAt`  |       |

### `CustomerDetailModel`
_Response for `GET /api/v1/admin/customers/:id`_

| Field         | Type       | JSON key      | Notes |
|---------------|------------|---------------|-------|
| `id`          | `String`   | `id`          |       |
| `fullName`    | `String`   | `fullName`    |       |
| `email`       | `String`   | `email`       |       |
| `phoneNumber` | `String?`  | `phoneNumber` |       |
| `gender`      | `Gender?`  | `gender`      |       |
| `dob`         | `DateTime?`| `dob`         |       |
| `avatarUrl`   | `String?`  | `avatarUrl`   |       |
| `totalOrders` | `int?`     | `totalOrders` |       |
| `totalSpent`  | `double?`  | `totalSpent`  |       |
| `createdAt`   | `DateTime` | `createdAt`   |       |

### `CustomerStatsModel`
_Response for `GET /api/v1/admin/customers/:id/stats`_

| Field           | Type     | JSON key        | Notes |
|-----------------|----------|-----------------|-------|
| `customerId`    | `String` | `customerId`    |       |
| `totalOrders`   | `int`    | `totalOrders`   |       |
| `totalSpent`    | `double` | `totalSpent`    |       |
| `avgOrderValue` | `double` | `avgOrderValue` |       |
| `totalReturns`  | `int`    | `totalReturns`  |       |

### `CustomerOrderSummaryModel`
_One item from `GET /api/v1/admin/customers/:id/orders`_

| Field        | Type          | JSON key     | Notes |
|--------------|---------------|--------------|-------|
| `id`         | `String`      | `id`         |       |
| `trackingId` | `String`      | `trackingId` |       |
| `status`     | `OrderStatus` | `status`     |       |
| `total`      | `double`      | `total`      |       |
| `brand`      | `OrderBrandModel` | `brand`  |       |
| `itemCount`  | `int`         | `itemCount`  |       |
| `createdAt`  | `DateTime`    | `createdAt`  |       |

### `CustomerActivityModel`
_One item from `GET /api/v1/admin/customers/:id/activity`_

| Field         | Type       | JSON key      | Notes |
|---------------|------------|---------------|-------|
| `id`          | `String`   | `id`          |       |
| `type`        | `String`   | `type`        | e.g. `"order_placed"`, `"review_added"` — keep as String (open-ended values) |
| `description` | `String`   | `description` |       |
| `createdAt`   | `DateTime` | `createdAt`   |       |

---

## 6. Orders Management Feature

### `OrderListItemModel`
_One item from `GET /api/v1/admin/orders`_

| Field        | Type              | JSON key     | Notes |
|--------------|-------------------|--------------|-------|
| `id`         | `String`          | `id`         |       |
| `trackingId` | `String`          | `trackingId` |       |
| `status`     | `OrderStatus`     | `status`     |       |
| `total`      | `double`          | `total`      |       |
| `brand`      | `OrderBrandModel` | `brand`      |       |
| `customer`   | `OrderCustomerModel` | `customer` |      |
| `itemCount`  | `int`             | `itemCount`  |       |
| `createdAt`  | `DateTime`        | `createdAt`  |       |

### `OrderBrandModel`

| Field  | Type     | JSON key | Notes |
|--------|----------|----------|-------|
| `id`   | `String` | `id`     |       |
| `name` | `String` | `name`   |       |

### `OrderCustomerModel`

| Field      | Type     | JSON key   | Notes |
|------------|----------|------------|-------|
| `id`       | `String` | `id`       |       |
| `fullName` | `String` | `fullName` |       |
| `email`    | `String` | `email`    |       |
| `phone`    | `String?`| `phone`    |       |

### `OrderDetailModel`
_Response for `GET /api/v1/admin/orders/:orderId`_

| Field           | Type                      | JSON key        | Notes |
|-----------------|---------------------------|-----------------|-------|
| `id`            | `String`                  | `id`            |       |
| `trackingId`    | `String`                  | `trackingId`    |       |
| `status`        | `OrderStatus`             | `status`        |       |
| `subtotal`      | `double`                  | `subtotal`      |       |
| `shippingCost`  | `double`                  | `shippingCost`  |       |
| `total`         | `double`                  | `total`         |       |
| `brand`         | `OrderBrandModel`         | `brand`         |       |
| `customer`      | `OrderCustomerModel`      | `customer`      |       |
| `shippingAddress` | `ShippingAddressModel`  | `shippingAddress` |     |
| `items`         | `List<OrderItemModel>`    | `items`         |       |
| `timeline`      | `List<OrderTimelineModel>`| `timeline`      |       |
| `createdAt`     | `DateTime`                | `createdAt`     |       |
| `updatedAt`     | `DateTime`                | `updatedAt`     |       |

### `OrderItemModel`

| Field              | Type                  | JSON key           | Notes |
|--------------------|-----------------------|--------------------|-------|
| `product`          | `OrderProductModel`   | `product`          |       |
| `variantDetails`   | `VariantDetailsModel?`| `variantDetails`   |       |
| `quantity`         | `int`                 | `quantity`         |       |
| `priceAtPurchase`  | `double`              | `priceAtPurchase`  |       |
| `lineTotal`        | `double`              | `lineTotal`        |       |

### `OrderProductModel`

| Field       | Type     | JSON key    | Notes |
|-------------|----------|-------------|-------|
| `id`        | `String` | `id`        |       |
| `name`      | `String` | `name`      |       |
| `imagePath` | `String?`| `imagePath` |       |

### `VariantDetailsModel`

| Field      | Type     | JSON key   | Notes |
|------------|----------|------------|-------|
| `size`     | `String?`| `size`     |       |
| `color`    | `String?`| `color`    |       |
| `colorHex` | `String?`| `colorHex` |       |

### `OrderTimelineModel`

| Field       | Type          | JSON key    | Notes |
|-------------|---------------|-------------|-------|
| `status`    | `OrderStatus` | `status`    |       |
| `timestamp` | `DateTime`    | `timestamp` |       |

### `ShippingAddressModel`

| Field        | Type     | JSON key     | Notes |
|--------------|----------|--------------|-------|
| `fullName`   | `String` | `fullName`   |       |
| `street`     | `String` | `street`     |       |
| `city`       | `String` | `city`       |       |
| `postalCode` | `String?`| `postalCode` |       |
| `country`    | `String` | `country`    |       |
| `phone`      | `String?`| `phone`      |       |

### `UpdateOrderStatusRequestModel`

| Field    | Type          | JSON key | Notes |
|----------|---------------|----------|-------|
| `status` | `OrderStatus` | `status` |       |

---

## 7. Returns Management Feature

### `IssueListItemModel`
_One item from `GET /api/v1/admin/orders/issues`_

| Field        | Type              | JSON key     | Notes |
|--------------|-------------------|--------------|-------|
| `id`         | `String`          | `id`         |       |
| `ticketNumber` | `String`        | `ticketNumber` |     |
| `type`       | `IssueType`       | `type`       |       |
| `status`     | `IssueStatus`     | `status`     |       |
| `orderId`    | `String`          | `orderId`    |       |
| `trackingId` | `String`          | `trackingId` |       |
| `customer`   | `IssueCustomerModel` | `customer` |     |
| `createdAt`  | `DateTime`        | `createdAt`  |       |

### `IssueCustomerModel`

| Field      | Type     | JSON key   | Notes |
|------------|----------|------------|-------|
| `id`       | `String` | `id`       |       |
| `fullName` | `String` | `fullName` |       |

### `IssueDetailModel`
_Response for `GET /api/v1/orders/:orderId/issues/:issueId`_

| Field           | Type             | JSON key        | Notes |
|-----------------|------------------|-----------------|-------|
| `id`            | `String`         | `id`            |       |
| `ticketNumber`  | `String`         | `ticketNumber`  |       |
| `type`          | `IssueType`      | `type`          |       |
| `status`        | `IssueStatus`    | `status`        |       |
| `orderItem`     | `IssueOrderItemModel` | `orderItem` |    |
| `notes`         | `String?`        | `notes`         |       |
| `attachmentUrls`| `List<String>`   | `attachmentUrls`|       |
| `adminNote`     | `String?`        | `adminNote`     |       |
| `createdAt`     | `DateTime`       | `createdAt`     |       |
| `updatedAt`     | `DateTime`       | `updatedAt`     |       |

### `IssueOrderItemModel`

| Field           | Type                  | JSON key        | Notes |
|-----------------|-----------------------|-----------------|-------|
| `name`          | `String`              | `name`          |       |
| `imagePath`     | `String?`             | `imagePath`     |       |
| `variantDetails`| `VariantDetailsModel?`| `variantDetails`|       |

### `UpdateIssueStatusRequestModel`

| Field       | Type          | JSON key    | Notes |
|-------------|---------------|-------------|-------|
| `status`    | `IssueStatus` | `status`    |       |
| `adminNote` | `String?`     | `adminNote` | optional |

---

## 8. Settings Feature

### `AdminSettingsModel`
_Response for `GET /api/v1/admin/settings`_

| Field                   | Type     | JSON key                | Notes |
|-------------------------|----------|-------------------------|-------|
| `shippingFee`           | `double` | `shippingFee`           |       |
| `freeShippingThreshold` | `double` | `freeShippingThreshold` |       |
| `taxPercent`            | `double` | `taxPercent`            |       |
| `supportPhone`          | `String` | `supportPhone`          |       |
| `supportEmail`          | `String` | `supportEmail`          |       |
| `updatedAt`             | `DateTime?` | `updatedAt`          |       |

### `UpdateSettingsRequestModel`

Same fields as `AdminSettingsModel` but all nullable (partial update).

---

## 9. Profile Feature

### `ProfileUserModel`
_Response user object for `GET /api/v1/users/profile`_

| Field         | Type        | JSON key      | Notes |
|---------------|-------------|---------------|-------|
| `id`          | `String`    | `id`          |       |
| `fullName`    | `String`    | `fullName`    |       |
| `email`       | `String`    | `email`       |       |
| `gender`      | `Gender?`   | `gender`      |       |
| `phoneNumber` | `String?`   | `phoneNumber` |       |
| `dob`         | `DateTime?` | `dob`         |       |
| `avatarUrl`   | `String?`   | `avatarUrl`   |       |
| `createdAt`   | `DateTime?` | `createdAt`   |       |
| `updatedAt`   | `DateTime?` | `updatedAt`   |       |

### `UpdateProfileRequestModel`

| Field         | Type      | JSON key      | Notes |
|---------------|-----------|---------------|-------|
| `fullName`    | `String?` | `fullName`    |       |
| `phoneNumber` | `String?` | `phoneNumber` |       |
| `dob`         | `String?` | `dob`         | `yyyy-MM-dd` |
| `gender`      | `Gender?` | `gender`      |       |
| `avatarUrl`   | `String?` | `avatarUrl`   |       |

### `ChangePasswordRequestModel`

| Field             | Type     | JSON key          | Notes |
|-------------------|----------|-------------------|-------|
| `currentPassword` | `String` | `currentPassword` |       |
| `newPassword`     | `String` | `newPassword`     |       |

---

## 10. Shared / Common Models

### `PaginationModel`
_Reused across all paginated list responses_

| Field        | Type  | JSON key     | Notes |
|--------------|-------|--------------|-------|
| `page`       | `int` | `page`       |       |
| `limit`      | `int` | `limit`      |       |
| `total`      | `int` | `total`      |       |
| `totalPages` | `int` | `totalPages` |       |

> Place in `lib/core/network/` as a shared model (used by 5+ features).

### `UploadResponseModel`
_Response for `POST /api/v1/uploads/images`_

| Field | Type     | JSON key | Notes |
|-------|----------|----------|-------|
| `url` | `String` | `url`    | returned image URL to pass to profile update |

---

## File Locations

```text
lib/
├── core/
│   ├── helpers/constants.dart        # enum additions/fixes
│   └── network/
│       ├── api_error_model.dart      # dual-key fromJson update
│       └── models/
│           └── pagination_model.dart # shared PaginationModel
│
├── features/
│   ├── auth/data/models/
│   │   ├── login_request_model.dart
│   │   └── login_response_model.dart    # LoginUserModel + LoginResponseModel
│   │
│   ├── admin/data/models/
│   │   ├── admin_dashboard_stats_model.dart
│   │   └── sales_chart_model.dart
│   │
│   ├── users/data/models/
│   │   ├── admin_user_model.dart
│   │   ├── users_list_response_model.dart
│   │   ├── user_stats_model.dart
│   │   └── create_user_request_model.dart
│   │
│   ├── users/data/models/ (vendor detail sub-models)
│   │   ├── brand_owner_detail_model.dart
│   │   ├── brand_owner_list_item_model.dart
│   │   └── brand_owner_stats_model.dart
│   │
│   ├── orders/data/models/
│   │   ├── order_list_item_model.dart
│   │   ├── order_detail_model.dart
│   │   ├── order_item_model.dart
│   │   ├── order_timeline_model.dart
│   │   ├── shipping_address_model.dart
│   │   └── update_order_status_request_model.dart
│   │
│   ├── returns/data/models/
│   │   ├── issue_list_item_model.dart
│   │   ├── issue_detail_model.dart
│   │   └── update_issue_status_request_model.dart
│   │
│   ├── settings/data/models/
│   │   ├── admin_settings_model.dart
│   │   └── update_settings_request_model.dart
│   │
│   └── profile/data/models/
│       ├── profile_user_model.dart
│       ├── update_profile_request_model.dart
│       └── change_password_request_model.dart
```
