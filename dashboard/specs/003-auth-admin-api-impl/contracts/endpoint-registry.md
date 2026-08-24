# Endpoint Registry: Auth and Admin API Integration

**Branch**: `003-auth-admin-api-impl` | **Date**: 2026-06-13  
**Base URL**: `/api/v1`  
**Auth header**: `Authorization: Bearer <token>` (injected by `DioClient` interceptor for all protected endpoints)

**Legend**: ✅ AVAILABLE · ⚠️ PARTIAL (missing query params) · ❌ MISSING (backend not yet implemented)

---

## 1. Authentication

### POST /auth/login ✅
`POST /api/v1/auth/login`  
**Auth**: None  
**Feature file**: `lib/features/auth/data/apis/auth_api_service.dart`

**Request**:
```json
{ "email": "string", "password": "string" }
```

**Response (200)**:
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "string", "fullName": "string", "email": "string",
      "gender": "male|female", "phoneNumber": "string",
      "dob": "ISO-8601", "role": "admin|super_admin|brand_owner|customer",
      "createdAt": "ISO-8601"
    },
    "token": "string"
  }
}
```

**Error (4xx)**:
```json
{ "success": false, "message": "Invalid email or password" }
```

**Model**: `LoginResponseModel` → decoded via `_$LoginResponseModelFromJson`  
**Note**: `role` field is assumed present in live API (see Research §1).

---

## 2. Admin Dashboard

### GET /admin/dashboard/stats ✅
`GET /api/v1/admin/dashboard/stats?period=monthly`  
**Auth**: Admin  
**Feature file**: `lib/features/admin/data/apis/admin_api_service.dart`

**Query params**: `period` — `daily|weekly|monthly` (default: `monthly`)

**Response (200)**:
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalUsers": 1250, "totalOrders": 3420, "totalRevenue": 158750.0,
    "activeVendors": 48,
    "statusBreakdown": [{ "status": "pending", "count": 120 }]
  }
}
```

**Model**: `AdminDashboardStatsModel`

---

### GET /admin/dashboard/sales-chart ✅
`GET /api/v1/admin/dashboard/sales-chart?period=weekly`  
**Auth**: Admin  
**Feature file**: `lib/features/admin/data/apis/admin_api_service.dart`

**Query params**: `period` — `daily|weekly|monthly` (default: `monthly`)

**Response (200)**:
```json
{
  "success": true,
  "data": {
    "period": "weekly",
    "data": [{ "date": "2026-04-15", "sales": 12500.0, "orderCount": 42 }]
  }
}
```

**Model**: `SalesChartResponseModel`

---

## 3. Users Management

### GET /admin/users ❌ MISSING
`GET /api/v1/admin/users?page=1&limit=10&search=&role=&sort=createdAt&order=desc`  
**Auth**: Admin  
**Feature file**: `lib/features/users/data/apis/users_api_service.dart`

**Query params**:
| Param | Values | Default |
|-------|--------|---------|
| `page` | `≥1` | `1` |
| `limit` | `1-100` | `10` |
| `search` | free text | — |
| `role` | `customer\|brand_owner\|admin\|super_admin` | — (all) |
| `sort` | `createdAt\|fullName\|email` | `createdAt` |
| `order` | `asc\|desc` | `desc` |

**Response (200)**:
```json
{
  "success": true,
  "data": {
    "users": [{ "id": "string", "fullName": "string", "email": "string",
                "role": "brand_owner", "createdAt": "ISO-8601" }],
    "pagination": { "page": 1, "limit": 10, "total": 1373, "totalPages": 138 }
  }
}
```

**Model**: `UsersListResponseModel`

---

### GET /admin/users/stats ❌ MISSING
`GET /api/v1/admin/users/stats?period=monthly`  
**Auth**: Admin

**Response (200)**:
```json
{
  "data": {
    "totalCustomers": 1200, "totalBrandOwners": 48,
    "newRegistrations": 85
  }
}
```

**Model**: `UserStatsModel`

---

### GET /admin/brand-owners ⚠️ PARTIAL
`GET /api/v1/admin/brand-owners?page=1&limit=10&search=&sort=&order=`  
**Auth**: Admin  
**Missing backend**: `search`, `sort`, `order`, `status` query params

**Response (200)**:
```json
{
  "data": {
    "brandOwners": [{ "id": "...", "fullName": "...", "email": "...",
                     "role": "brand_owner", "createdAt": "ISO-8601" }],
    "pagination": { "page": 1, "limit": 10, "total": 48, "totalPages": 5 }
  }
}
```

**Model**: `BrandOwnerListItemModel` in `List` + `PaginationModel`

---

### POST /admin/brand-owners ✅
`POST /api/v1/admin/brand-owners`  
**Auth**: Admin

**Request**:
```json
{ "fullName": "string", "email": "string", "password": "string",
  "confirmPassword": "string", "phoneNumber": "string",
  "gender": "male|female", "dob": "YYYY-MM-DD" }
```

**Response (201)**:
```json
{ "data": { "brandOwner": { "id": "...", "fullName": "...", "role": "brand_owner" } } }
```

**Model**: `CreateUserRequestModel` (request) · `BrandOwnerDetailModel` (response)

---

### GET /admin/brand-owners/:brandOwnerId ✅
`GET /api/v1/admin/brand-owners/:brandOwnerId`  
**Auth**: Admin

**Response (200)**:
```json
{
  "data": {
    "brandOwner": {
      "id": "...", "fullName": "...", "email": "...", "role": "brand_owner",
      "brand": { "id": "...", "name": "..." }
    }
  }
}
```

**Model**: `BrandOwnerDetailModel`  
**Note**: `brand` field assumed present — see Research §7.

---

### GET /admin/brand-owners/:brandOwnerId/stats ❌ MISSING
`GET /api/v1/admin/brand-owners/:brandOwnerId/stats?period=monthly`  
**Model**: `BrandOwnerStatsModel`

---

### GET /admin/brand-owners/:brandOwnerId/revenue ❌ MISSING
`GET /api/v1/admin/brand-owners/:brandOwnerId/revenue?period=monthly`  
**Model**: `VendorRevenueChartModel`

---

## 4. Customer Management

### GET /admin/customers ❌ MISSING
`GET /api/v1/admin/customers?page=1&limit=10&search=&sort=&order=`  
**Auth**: Admin · **Model**: `CustomerListItemModel` list + `PaginationModel`

### GET /admin/customers/:customerId ❌ MISSING
`GET /api/v1/admin/customers/:customerId`  
**Auth**: Admin · **Model**: `CustomerDetailModel`

### GET /admin/customers/:customerId/stats ❌ MISSING
`GET /api/v1/admin/customers/:customerId/stats`  
**Auth**: Admin · **Model**: `CustomerStatsModel`

### GET /admin/customers/:customerId/orders ❌ MISSING
`GET /api/v1/admin/customers/:customerId/orders?page=1&limit=10&status=`  
**Auth**: Admin · **Model**: `CustomerOrderSummaryModel` list + `PaginationModel`

### GET /admin/customers/:customerId/activity ❌ MISSING
`GET /api/v1/admin/customers/:customerId/activity?page=1&limit=20`  
**Auth**: Admin · **Model**: `CustomerActivityModel` list + `PaginationModel`

---

## 5. Orders Management

### GET /admin/orders ✅
`GET /api/v1/admin/orders?page=1&limit=10&status=&search=&sort=`  
**Auth**: Admin

**Response (200)**:
```json
{
  "data": {
    "orders": [{ "id": "...", "trackingId": "ORD-...", "status": "delivered",
                 "total": 375.0, "brand": { "id": "...", "name": "..." },
                 "customer": { "id": "...", "fullName": "...", "email": "..." },
                 "itemCount": 3, "createdAt": "ISO-8601" }],
    "pagination": { "page": 1, "limit": 10, "total": 3420, "totalPages": 342 }
  }
}
```

**Model**: `OrderListItemModel` list + `PaginationModel`

---

### GET /admin/orders/:orderId ✅
`GET /api/v1/admin/orders/:orderId`  
**Auth**: Admin · **Model**: `OrderDetailModel`

---

### PATCH /admin/orders/:orderId/status ✅
`PATCH /api/v1/admin/orders/:orderId/status`  
**Auth**: Admin or Super Admin

**Request**: `{ "status": "preparing" }`  
**Response (200)**: `{ "data": { "orderId": "...", "previousStatus": "pending", "newStatus": "preparing" } }`

**Valid transitions**:
| From | Allowed next states |
|------|---------------------|
| `pending` | `preparing`, `cancellation_requested`, `cancelled` |
| `preparing` | `cancellation_requested`, `out_for_delivery`, `cancelled` |
| `cancellation_requested` | `cancelled` |
| `out_for_delivery` | `delivered`, `cancelled` |
| `delivered` | _(terminal)_ |
| `cancelled` | _(terminal)_ |

**Model**: `UpdateOrderStatusRequestModel` (request)

---

### GET /admin/orders/stats ❌ MISSING
`GET /api/v1/admin/orders/stats?period=monthly`  
**Auth**: Admin

---

## 6. Returns Management

### GET /admin/orders/issues ❌ MISSING
`GET /api/v1/admin/orders/issues?page=1&limit=20&status=&type=`  
**Auth**: Admin · **Model**: `IssueListItemModel` list + `PaginationModel`

**Query params**: `status` — `submitted|under_review|resolved|rejected`; `type` — `missing_item|wrong_item|damaged_item|late_order`

---

### GET /orders/:orderId/issues/:issueId ✅
`GET /api/v1/orders/:orderId/issues/:issueId`  
**Auth**: Any authenticated user  
**Model**: `IssueDetailModel`

---

### PATCH /orders/:orderId/issues/:issueId/status ❌ MISSING
`PATCH /api/v1/orders/:orderId/issues/:issueId/status`  
**Auth**: Admin or Brand Owner

**Request**: `{ "status": "resolved", "adminNote": "Refund processed." }`

**Valid transitions**:
| From | Allowed next states |
|------|---------------------|
| `submitted` | `under_review` |
| `under_review` | `resolved`, `rejected` |

**Model**: `UpdateIssueStatusRequestModel` (request)

---

## 7. System Settings

### GET /admin/settings ✅
`GET /api/v1/admin/settings`  
**Auth**: Admin · **Model**: `AdminSettingsModel`

---

### PATCH /admin/settings ✅
`PATCH /api/v1/admin/settings`  
**Auth**: Super Admin only (backend enforces)

**Request** (all fields optional):
```json
{ "shippingFee": 30.0, "freeShippingThreshold": 250.0,
  "taxPercent": 15.0, "supportPhone": "...", "supportEmail": "..." }
```

**Model**: `UpdateSettingsRequestModel`

---

### PATCH /admin/settings/payment-methods ❌ MISSING
`PATCH /api/v1/admin/settings/payment-methods`  
**Auth**: Super Admin

### PATCH /admin/settings/notifications ❌ MISSING
`PATCH /api/v1/admin/settings/notifications`  
**Auth**: Super Admin

---

## 8. Shared Profile

### GET /users/profile ✅
`GET /api/v1/users/profile`  
**Auth**: Any authenticated user · **Model**: `ProfileUserModel`

### PUT /users/profile ✅
`PUT /api/v1/users/profile`  
**Auth**: Any authenticated user · **Model**: `UpdateProfileRequestModel` (request) · `ProfileUserModel` (response)

### POST /auth/change-password ✅
`POST /api/v1/auth/change-password`  
**Auth**: Any authenticated user · **Model**: `ChangePasswordRequestModel`

### POST /uploads/images ✅
`POST /api/v1/uploads/images`  
**Auth**: Any authenticated user  
**Content-Type**: `multipart/form-data`  
**Model**: `UploadResponseModel` (returns `{ url: "..." }`)

---

## 9. Vendor Products (Used in Admin Vendor Detail — FR-015)

### GET /brands/:brandId/products ✅
`GET /api/v1/brands/:brandId/products?page=1&limit=10`  
**Auth**: Any authenticated user (public filtering by brandId)  
**Feature file**: Shared or vendor feature — reuse if already wired

---

## Endpoint Count Summary

| Status | Count |
|--------|-------|
| ✅ AVAILABLE | 14 |
| ⚠️ PARTIAL | 1 |
| ❌ MISSING | 14 |
| **Total** | **29** |

> MISSING endpoints are wired with full Retrofit services. They surface backend errors via `ErrorRetryWidget` (Pattern 1) or dialog (Pattern 2) until the backend ships them.
