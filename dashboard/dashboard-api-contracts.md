# Dashboard API Contracts

> **Audience:** Mobile development team
> **Generated:** 2026-04-21
> **Base URL:** `/api/v1`

---

## Legend

| State     | Meaning                                                                 |
| --------- | ----------------------------------------------------------------------- |
| AVAILABLE | Endpoint exists in codebase, response shape documented from source code |
| PARTIAL   | Endpoint exists but missing query params (search, sort, filters)        |
| MISSING   | Endpoint does not exist; contract is a design spec for implementation   |

## Conventions

- All responses use the wrapper: `{ success: boolean, data?: object, message?: string }`
- Errors return: `{ success: false, error: string }` or validation errors as `HTTP 422 { success: false, error: { type: "validation_error", message: string, details: [...] } }`
- Pagination follows: `{ page: number, limit: number, total: number, totalPages: number }`
- All authenticated endpoints require `Authorization: Bearer <token>` header
- All `id` fields are MongoDB ObjectId strings (24-char hex)
- Date fields are ISO 8601 strings

---

## 1. Authentication

### Register

**Method:** `POST`
**Path:** `/api/v1/auth/register`
**State:** `AVAILABLE`
**Auth:** None

**Description:** Create a new customer account.

**Endpoint Description:** Validates registration fields, checks email uniqueness, hashes password, creates user with `customer` role, and returns a JWT token.

**Request:**

```json
{
  "fullName": "John Doe",
  "email": "john@example.com",
  "password": "secret123",
  "confirmPassword": "secret123",
  "phoneNumber": "+966512345678",
  "gender": "male",
  "dob": "1995-06-15"
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "681a2f3e4b5c6d7e8f9a0b1c",
      "fullName": "John Doe",
      "email": "john@example.com",
      "gender": "male",
      "phoneNumber": "+966512345678",
      "dob": "1995-06-15T00:00:00.000Z",
      "createdAt": "2026-04-21T10:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "User already exists"
}
```

---

### Login

**Method:** `POST`
**Path:** `/api/v1/auth/login`
**State:** `AVAILABLE`
**Auth:** None

**Description:** Authenticate with email and password to receive a JWT token.

**Endpoint Description:** Validates credentials, returns user profile and JWT token.

**Request:**

```json
{
  "email": "john@example.com",
  "password": "secret123"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "681a2f3e4b5c6d7e8f9a0b1c",
      "fullName": "John Doe",
      "email": "john@example.com",
      "gender": "male",
      "phoneNumber": "+966512345678",
      "dob": "1995-06-15T00:00:00.000Z",
      "createdAt": "2026-04-21T10:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Invalid email or password"
}
```

---

### Forget Password

**Method:** `POST`
**Path:** `/api/v1/auth/forget-password`
**State:** `AVAILABLE`
**Auth:** None

**Description:** Request a password reset OTP to be sent to the registered phone number.

**Endpoint Description:** Accepts a phone number. If the number exists, a 6-digit OTP is sent via SMS (currently uses fixed OTP `314159` in development). Always returns success to prevent phone number enumeration.

**Request:**

```json
{
  "phoneNumber": "+966512345678"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "message": "OTP has been sent to your phone number.",
    "otpSent": true
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Invalid phone number format"
}
```

---

### Verify OTP

**Method:** `POST`
**Path:** `/api/v1/auth/verify-otp`
**State:** `MISSING`
**Auth:** None

**Description:** Verify a 6-digit OTP code without resetting the password. Used for step-by-step OTP verification before showing the reset password form.

**Endpoint Description:** Accepts phone number and OTP, verifies against stored OTP. Returns a verification token valid for 10 minutes that can be used in the reset-password step.

**Request:**

```json
{
  "phoneNumber": "+966512345678",
  "otp": "314159"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "verified": true,
    "resetToken": "eyJhbGciOiJIUzI1NiIs...",
    "expiresAt": "2026-04-21T11:00:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Invalid or expired OTP"
}
```

---

### Reset Password

**Method:** `POST`
**Path:** `/api/v1/auth/reset-password`
**State:** `AVAILABLE`
**Auth:** None

**Description:** Reset password using phone number, OTP, and new password.

**Endpoint Description:** Validates the OTP (currently accepts fixed `314159` in development), then updates the user's password. This endpoint combines OTP verification and password reset in a single call.

**Request:**

```json
{
  "phoneNumber": "+966512345678",
  "otp": "314159",
  "newPassword": "newsecret456",
  "confirmPassword": "newsecret456"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "message": "Password has been reset successfully. Please login with your new password."
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Invalid or expired OTP"
}
```

---

### Change Password

**Method:** `POST`
**Path:** `/api/v1/auth/change-password`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (any role)`

**Description:** Change password for a logged-in user by providing current and new password.

**Endpoint Description:** Verifies current password, then updates to the new password. The new password must differ from the current password.

**Request:**

```json
{
  "currentPassword": "oldsecret123",
  "newPassword": "newsecret456"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "message": "Password has been changed successfully."
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Current password is incorrect"
}
```

---

## 2. Admin Panel

### 2.1 Dashboard

#### Admin Dashboard Stats

**Method:** `GET`
**Path:** `/api/v1/admin/dashboard/stats`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Retrieve aggregated platform statistics for the admin dashboard overview.

**Endpoint Description:** Returns total users, total orders, total revenue, active vendors, and order status breakdown for the specified period.

**Request:**

```
GET /api/v1/admin/dashboard/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalUsers": 1250,
    "totalOrders": 3420,
    "totalRevenue": 158750.0,
    "activeVendors": 48,
    "statusBreakdown": [
      { "status": "pending", "count": 120 },
      { "status": "preparing", "count": 85 },
      { "status": "outForDelivery", "count": 200 },
      { "status": "delivered", "count": 2800 },
      { "status": "cancelled", "count": 215 }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load dashboard stats"
}
```

---

#### Admin Sales Chart

**Method:** `GET`
**Path:** `/api/v1/admin/dashboard/sales-chart`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Retrieve sales performance chart data for the admin dashboard.

**Endpoint Description:** Returns time-bucketed sales and order count data. Buckets are hourly for `daily`, daily for `weekly`, and daily for `monthly` period. Only delivered orders are counted toward revenue.

**Request:**

```
GET /api/v1/admin/dashboard/sales-chart?period=weekly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "weekly",
    "data": [
      { "date": "2026-04-15", "sales": 12500.0, "orderCount": 42 },
      { "date": "2026-04-16", "sales": 15200.0, "orderCount": 58 },
      { "date": "2026-04-17", "sales": 9800.0, "orderCount": 35 },
      { "date": "2026-04-18", "sales": 18300.0, "orderCount": 67 },
      { "date": "2026-04-19", "sales": 22100.0, "orderCount": 81 },
      { "date": "2026-04-20", "sales": 19400.0, "orderCount": 72 },
      { "date": "2026-04-21", "sales": 11750.0, "orderCount": 44 }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load sales chart"
}
```

---

### 2.2 Users Management (Brand Owners)

#### List Brand Owners

**Method:** `GET`
**Path:** `/api/v1/admin/brand-owners`
**State:** `PARTIAL`
**Auth:** `Admin`

**Description:** Paginated list of all brand owner accounts.

**Endpoint Description:** Currently supports only pagination (`page`, `limit`). **Missing:** search by name/email/phone, sort by fields, status filter. These query parameters need implementation.

**Request:**

```
GET /api/v1/admin/brand-owners?page=1&limit=10&search=ahmed&sort=createdAt&order=desc
```

| Query Param | Type   | Required | Description                               | Current Support |
| ----------- | ------ | -------- | ----------------------------------------- | --------------- |
| `page`      | string | No       | Page number (default: 1)                  | Yes             |
| `limit`     | string | No       | Items per page, max 100 (default: 10)     | Yes             |
| `search`    | string | No       | Search by name, email, or phone           | No (needs impl) |
| `sort`      | string | No       | Sort field (e.g. `createdAt`, `fullName`) | No (needs impl) |
| `order`     | string | No       | Sort direction: `asc` or `desc`           | No (needs impl) |
| `status`    | string | No       | Filter by account status                  | No (needs impl) |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brandOwners": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b1c",
        "fullName": "Ahmed Ali",
        "email": "ahmed@brand.com",
        "gender": "male",
        "phoneNumber": "+966501234567",
        "dob": "1990-03-20T00:00:00.000Z",
        "role": "brand_owner",
        "createdAt": "2026-01-15T08:30:00.000Z",
        "updatedAt": "2026-04-10T14:22:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 48,
      "totalPages": 5
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to get brand owners"
}
```

---

#### Get Brand Owner

**Method:** `GET`
**Path:** `/api/v1/admin/brand-owners/:brandOwnerId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Retrieve a single brand owner's profile by ID.

**Endpoint Description:** Returns full profile of a brand owner user. Returns 404 if not found or not a brand owner role.

**Request:**

```
GET /api/v1/admin/brand-owners/681a2f3e4b5c6d7e8f9a0b1c
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "681a2f3e4b5c6d7e8f9a0b1c",
      "fullName": "Ahmed Ali",
      "email": "ahmed@brand.com",
      "gender": "male",
      "phoneNumber": "+966501234567",
      "dob": "1990-03-20T00:00:00.000Z",
      "role": "brand_owner",
      "createdAt": "2026-01-15T08:30:00.000Z",
      "updatedAt": "2026-04-10T14:22:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand owner not found"
}
```

---

#### Create Brand Owner

**Method:** `POST`
**Path:** `/api/v1/admin/brand-owners`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Create a new brand owner account.

**Endpoint Description:** Creates a user with the `brand_owner` role. Validates email uniqueness, password match, and minimum age (18 years).

**Request:**

```json
{
  "fullName": "Sara Mohammed",
  "email": "sara@brand.com",
  "password": "securepass123",
  "confirmPassword": "securepass123",
  "phoneNumber": "+966509876543",
  "gender": "female",
  "dob": "1992-08-10"
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "681a2f3e4b5c6d7e8f9a0b2d",
      "fullName": "Sara Mohammed",
      "email": "sara@brand.com",
      "gender": "female",
      "phoneNumber": "+966509876543",
      "dob": "1992-08-10T00:00:00.000Z",
      "role": "brand_owner",
      "createdAt": "2026-04-21T12:00:00.000Z",
      "updatedAt": "2026-04-21T12:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "User with this email already exists"
}
```

---

#### Update Brand Owner

**Method:** `PUT`
**Path:** `/api/v1/admin/brand-owners/:brandOwnerId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Update a brand owner's profile information.

**Endpoint Description:** Partial update of brand owner fields. All fields are optional.

**Request:**

```json
{
  "fullName": "Sara Ahmed",
  "phoneNumber": "+966501112233"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "681a2f3e4b5c6d7e8f9a0b2d",
      "fullName": "Sara Ahmed",
      "email": "sara@brand.com",
      "gender": "female",
      "phoneNumber": "+966501112233",
      "dob": "1992-08-10T00:00:00.000Z",
      "role": "brand_owner",
      "createdAt": "2026-04-21T12:00:00.000Z",
      "updatedAt": "2026-04-21T14:30:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand owner not found"
}
```

---

#### Delete Brand Owner

**Method:** `DELETE`
**Path:** `/api/v1/admin/brand-owners/:brandOwnerId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Permanently delete a brand owner account.

**Endpoint Description:** Removes the brand owner user document. Returns 404 if not found.

**Request:**

```
DELETE /api/v1/admin/brand-owners/681a2f3e4b5c6d7e8f9a0b1c
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Brand owner deleted successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand owner not found"
}
```

---

#### Brand Owner Stats

**Method:** `GET`
**Path:** `/api/v1/admin/brand-owners/:brandOwnerId/stats`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve performance statistics for a specific brand owner.

**Endpoint Description:** Returns order count, revenue, product count, average rating, and return count for the brand owner's brand within the specified period.

**Request:**

```
GET /api/v1/admin/brand-owners/681a2f3e4b5c6d7e8f9a0b1c/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brandOwnerId": "681a2f3e4b5c6d7e8f9a0b1c",
    "period": "monthly",
    "totalOrders": 156,
    "totalRevenue": 45200.0,
    "totalProducts": 32,
    "avgRating": 4.3,
    "returnCount": 5
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand owner not found"
}
```

---

#### Brand Owner Revenue Breakdown

**Method:** `GET`
**Path:** `/api/v1/admin/brand-owners/:brandOwnerId/revenue`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve revenue breakdown chart data for a specific brand owner.

**Endpoint Description:** Returns time-bucketed revenue and order count for the brand owner's brand, similar to the sales chart but scoped to a single brand.

**Request:**

```
GET /api/v1/admin/brand-owners/681a2f3e4b5c6d7e8f9a0b1c/revenue?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "data": [
      { "date": "2026-04-01", "revenue": 3200.0, "orderCount": 12 },
      { "date": "2026-04-02", "revenue": 4100.0, "orderCount": 15 }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand owner not found"
}
```

---

#### List Users

**Method:** `GET`
**Path:** `/api/v1/admin/users`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Unified paginated list of all users across all roles, with role-based filtering.

**Endpoint Description:** Returns paginated user records. Supports filtering by `role` (e.g., `brand_owner` for vendors), full-text search on name/email/phone, and sorting.

**Request:**

```
GET /api/v1/admin/users?page=1&limit=10&search=ahmed&role=brand_owner&sort=createdAt&order=desc
```

| Query Param | Type   | Required | Values                                                                      | Default     |
| ----------- | ------ | -------- | --------------------------------------------------------------------------- | ----------- |
| `page`      | number | No       | ≥ 1                                                                         | `1`         |
| `limit`     | number | No       | 1–100                                                                       | `10`        |
| `search`    | string | No       | Free text — matches `fullName`, `email`, `phoneNumber`                      | —           |
| `role`      | string | No       | `customer`, `brand_owner`, `brand_member`, `driver`, `admin`, `super_admin` | — (all)     |
| `sort`      | string | No       | `createdAt`, `fullName`, `email`                                            | `createdAt` |
| `order`     | string | No       | `asc`, `desc`                                                               | `desc`      |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "users": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b1c",
        "fullName": "Ahmed Al-Farsi",
        "email": "ahmed@brand.com",
        "gender": "male",
        "phoneNumber": "+966501234567",
        "role": "brand_owner",
        "createdAt": "2026-04-15T08:30:00.000Z",
        "updatedAt": "2026-04-20T11:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1373,
      "totalPages": 138
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load users"
}
```

---

#### Users Stats

**Method:** `GET`
**Path:** `/api/v1/admin/users/stats`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve aggregated user statistics across all roles.

**Endpoint Description:** Returns counts by role, new registrations in period, and growth percentages.

**Request:**

```
GET /api/v1/admin/users/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalCustomers": 1200,
    "totalBrandOwners": 48,
    "totalBrandMembers": 125,
    "newRegistrations": 85,
    "growthPercentage": 7.1,
    "breakdownByRole": [
      { "role": "customer", "count": 1200 },
      { "role": "brand_owner", "count": 48 },
      { "role": "brand_member", "count": 125 }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load user stats"
}
```

---

### 2.3 Customers Management

#### List Customers

**Method:** `GET`
**Path:** `/api/v1/admin/customers`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Paginated list of all customer accounts with search and filter support.

**Endpoint Description:** Returns customer profiles with pagination, search by name/email/phone, and sorting.

**Request:**

```
GET /api/v1/admin/customers?page=1&limit=10&search=ahmed&sort=createdAt&order=desc
```

| Query Param | Type   | Required | Description                           |
| ----------- | ------ | -------- | ------------------------------------- |
| `page`      | string | No       | Page number (default: 1)              |
| `limit`     | string | No       | Items per page, max 100 (default: 10) |
| `search`    | string | No       | Search by name, email, or phone       |
| `sort`      | string | No       | Sort field (default: `createdAt`)     |
| `order`     | string | No       | `asc` or `desc` (default: `desc`)     |
| `status`    | string | No       | Filter by account status              |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "customers": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b3e",
        "fullName": "Fatima Hassan",
        "email": "fatima@example.com",
        "phoneNumber": "+966508765432",
        "gender": "female",
        "totalOrders": 12,
        "totalSpent": 4500.0,
        "createdAt": "2026-02-10T09:15:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1200,
      "totalPages": 120
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load customers"
}
```

---

#### Get Customer

**Method:** `GET`
**Path:** `/api/v1/admin/customers/:customerId`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve a customer's full profile.

**Endpoint Description:** Returns customer details including order summary stats.

**Request:**

```
GET /api/v1/admin/customers/681a2f3e4b5c6d7e8f9a0b3e
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "customer": {
      "id": "681a2f3e4b5c6d7e8f9a0b3e",
      "fullName": "Fatima Hassan",
      "email": "fatima@example.com",
      "phoneNumber": "+966508765432",
      "gender": "female",
      "dob": "1995-11-25T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/avatars/fatima.jpg",
      "totalOrders": 12,
      "totalSpent": 4500.0,
      "createdAt": "2026-02-10T09:15:00.000Z",
      "updatedAt": "2026-04-18T16:45:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

#### Customer Stats

**Method:** `GET`
**Path:** `/api/v1/admin/customers/:customerId/stats`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve order and spending statistics for a specific customer.

**Endpoint Description:** Returns aggregated metrics for a customer's activity.

**Request:**

```
GET /api/v1/admin/customers/681a2f3e4b5c6d7e8f9a0b3e/stats
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "customerId": "681a2f3e4b5c6d7e8f9a0b3e",
    "totalOrders": 12,
    "totalSpent": 4500.0,
    "avgOrderValue": 375.0,
    "ordersByStatus": {
      "pending": 1,
      "preparing": 0,
      "out_for_delivery": 0,
      "delivered": 10,
      "cancelled": 1
    },
    "totalReturns": 1,
    "firstOrderDate": "2026-02-10T09:15:00.000Z",
    "lastOrderDate": "2026-04-18T16:45:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

#### Customer Orders

**Method:** `GET`
**Path:** `/api/v1/admin/customers/:customerId/orders`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve order history for a specific customer.

**Endpoint Description:** Paginated list of orders placed by the customer with full order summaries.

**Request:**

```
GET /api/v1/admin/customers/681a2f3e4b5c6d7e8f9a0b3e/orders?page=1&limit=10&status=delivered
```

| Query Param | Type   | Required | Description                           |
| ----------- | ------ | -------- | ------------------------------------- |
| `page`      | string | No       | Page number (default: 1)              |
| `limit`     | string | No       | Items per page, max 100 (default: 10) |
| `status`    | string | No       | Filter by order status                |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b4f",
        "trackingId": "ORD-20260418-001",
        "status": "delivered",
        "total": 375.0,
        "createdAt": "2026-04-18T16:45:00.000Z",
        "brand": {
          "id": "681a2f3e4b5c6d7e8f9a0b5a",
          "name": "Fashion House"
        },
        "itemCount": 3
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 12,
      "totalPages": 2
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

#### Customer Activity

**Method:** `GET`
**Path:** `/api/v1/admin/customers/:customerId/activity`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve recent activity log for a specific customer.

**Endpoint Description:** Returns a timeline of customer actions (orders, reviews, returns) for audit/activity display.

**Request:**

```
GET /api/v1/admin/customers/681a2f3e4b5c6d7e8f9a0b3e/activity?page=1&limit=20
```

| Query Param | Type   | Required | Description                           |
| ----------- | ------ | -------- | ------------------------------------- |
| `page`      | string | No       | Page number (default: 1)              |
| `limit`     | string | No       | Items per page, max 100 (default: 20) |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "activities": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b6b",
        "type": "order_placed",
        "description": "Placed order ORD-20260418-001",
        "metadata": {
          "orderId": "681a2f3e4b5c6d7e8f9a0b4f",
          "total": 375.0
        },
        "createdAt": "2026-04-18T16:45:00.000Z"
      },
      {
        "id": "681a2f3e4b5c6d7e8f9a0b7c",
        "type": "review_added",
        "description": "Reviewed product \"Summer Dress\"",
        "metadata": {
          "productId": "681a2f3e4b5c6d7e8f9a0b8d",
          "rating": 5
        },
        "createdAt": "2026-04-17T11:20:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 35,
      "totalPages": 2
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

#### Update Customer

**Method:** `PUT`
**Path:** `/api/v1/admin/customers/:customerId`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Update a customer's profile information.

**Endpoint Description:** Partial update of customer profile fields. All fields are optional.

**Request:**

```json
{
  "fullName": "Fatima Ahmed",
  "phoneNumber": "+966509998877"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "customer": {
      "id": "681a2f3e4b5c6d7e8f9a0b3e",
      "fullName": "Fatima Ahmed",
      "email": "fatima@example.com",
      "phoneNumber": "+966509998877",
      "gender": "female",
      "dob": "1995-11-25T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/avatars/fatima.jpg",
      "createdAt": "2026-02-10T09:15:00.000Z",
      "updatedAt": "2026-04-21T15:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

#### Delete Customer

**Method:** `DELETE`
**Path:** `/api/v1/admin/customers/:customerId`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Permanently delete a customer account.

**Endpoint Description:** Removes the customer user document. Should cascade or handle associated orders.

**Request:**

```
DELETE /api/v1/admin/customers/681a2f3e4b5c6d7e8f9a0b3e
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Customer deleted successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Customer not found"
}
```

---

### 2.4 Orders Management

#### List Orders

**Method:** `GET`
**Path:** `/api/v1/admin/orders`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Paginated list of all platform orders with optional status filter.

**Endpoint Description:** Returns orders sorted by creation date (newest first), with brand and customer info populated. Supports status filtering.

**Request:**

```
GET /api/v1/admin/orders?page=1&limit=10&status=delivered
```

| Query Param | Type   | Required | Description                                                                                    |
| ----------- | ------ | -------- | ---------------------------------------------------------------------------------------------- |
| `page`      | string | No       | Page number (default: 1)                                                                       |
| `limit`     | string | No       | Items per page, max 100 (default: 10)                                                          |
| `status`    | string | No       | `pending`, `preparing`, `cancellation_requested`, `out_for_delivery`, `delivered`, `cancelled` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b4f",
        "trackingId": "ORD-20260418-001",
        "status": "delivered",
        "total": 375.0,
        "createdAt": "2026-04-18T16:45:00.000Z",
        "brand": {
          "id": "681a2f3e4b5c6d7e8f9a0b5a",
          "name": "Fashion House"
        },
        "customer": {
          "id": "681a2f3e4b5c6d7e8f9a0b3e",
          "fullName": "Fatima Hassan",
          "email": "fatima@example.com",
          "phone": "+966508765432"
        },
        "itemCount": 3
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 3420,
      "totalPages": 342
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load orders"
}
```

---

#### Get Order Detail

**Method:** `GET`
**Path:** `/api/v1/admin/orders/:orderId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Retrieve full order details including customer info, items, shipping address, and status timeline.

**Endpoint Description:** Returns the complete order with populated brand, customer, line items with product snapshots, shipping address, and status transition timeline. This single response covers customer info, order items, payment breakdown, and delivery details — no separate calls needed.

**Request:**

```
GET /api/v1/admin/orders/681a2f3e4b5c6d7e8f9a0b4f
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "id": "681a2f3e4b5c6d7e8f9a0b4f",
    "trackingId": "ORD-20260418-001",
    "status": "delivered",
    "subtotal": 350.0,
    "shippingCost": 25.0,
    "total": 375.0,
    "createdAt": "2026-04-18T16:45:00.000Z",
    "updatedAt": "2026-04-20T10:30:00.000Z",
    "brand": {
      "id": "681a2f3e4b5c6d7e8f9a0b5a",
      "name": "Fashion House"
    },
    "customer": {
      "id": "681a2f3e4b5c6d7e8f9a0b3e",
      "fullName": "Fatima Hassan",
      "email": "fatima@example.com",
      "phone": "+966508765432"
    },
    "shippingAddress": {
      "fullName": "Fatima Hassan",
      "street": "123 King Fahd Road",
      "city": "Riyadh",
      "postalCode": "12211",
      "country": "Saudi Arabia",
      "phone": "+966508765432"
    },
    "items": [
      {
        "product": {
          "id": "681a2f3e4b5c6d7e8f9a0b8d",
          "name": "Summer Dress",
          "imagePath": "https://cdn.example.com/products/dress-001.jpg"
        },
        "variantDetails": {
          "size": "M",
          "color": "Blue",
          "colorHex": "#0000FF"
        },
        "quantity": 2,
        "priceAtPurchase": 125.0,
        "lineTotal": 250.0
      },
      {
        "product": {
          "id": "681a2f3e4b5c6d7e8f9a0b9e",
          "name": "Silk Scarf",
          "imagePath": "https://cdn.example.com/products/scarf-002.jpg"
        },
        "variantDetails": {
          "size": "ONE_SIZE",
          "color": "Red"
        },
        "quantity": 1,
        "priceAtPurchase": 100.0,
        "lineTotal": 100.0
      }
    ],
    "timeline": [
      { "status": "delivered", "timestamp": "2026-04-20T10:30:00.000Z" },
      { "status": "out_for_delivery", "timestamp": "2026-04-19T08:00:00.000Z" },
      { "status": "preparing", "timestamp": "2026-04-18T18:00:00.000Z" },
      { "status": "pending", "timestamp": "2026-04-18T16:45:00.000Z" }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Order not found"
}
```

---

#### Update Order Status

**Method:** `PATCH`
**Path:** `/api/v1/admin/orders/:orderId/status`
**State:** `AVAILABLE`
**Auth:** `Admin or Super Admin`

**Description:** Update an order's status. Validates allowed status transitions.

**Endpoint Description:** Changes order status. Only valid transitions are allowed (see state machine below). Sends a notification to the customer on success.

**Valid Transitions:**
| From | To |
|-------------------------|-----------------------------|
| `pending` | `preparing`, `cancellation_requested`, `cancelled` |
| `preparing` | `cancellation_requested`, `out_for_delivery`, `cancelled` |
| `cancellation_requested`| `cancelled` |
| `out_for_delivery` | `delivered`, `cancelled` |
| `delivered` | _(terminal)_ |
| `cancelled` | _(terminal)_ |

**Request:**

```json
{
  "status": "preparing"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Order status updated",
  "data": {
    "orderId": "681a2f3e4b5c6d7e8f9a0b4f",
    "previousStatus": "pending",
    "newStatus": "preparing"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Invalid status transition from 'delivered' to 'preparing'"
}
```

---

#### Orders Stats

**Method:** `GET`
**Path:** `/api/v1/admin/orders/stats`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve aggregated order statistics for the admin overview.

**Endpoint Description:** Returns total orders by status, average order value, revenue totals, and period-over-period comparison.

**Request:**

```
GET /api/v1/admin/orders/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalOrders": 3420,
    "ordersByStatus": {
      "pending": 120,
      "preparing": 85,
      "out_for_delivery": 200,
      "delivered": 2800,
      "cancelled": 215
    },
    "averageOrderValue": 46.42,
    "totalRevenue": 158750.0,
    "comparison": {
      "ordersGrowth": 12.5,
      "revenueGrowth": 8.3
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load order stats"
}
```

---

### 2.5 Returns & Order Issues

#### List Order Issues (Aggregated Admin View)

**Method:** `GET`
**Path:** `/api/v1/admin/orders/issues`
**State:** `MISSING`
**Auth:** `Admin`

**Description:** Retrieve a paginated, aggregated list of all order issues/returns across all orders for the admin returns management view.

**Endpoint Description:** Unlike the nested per-order issue endpoints, this provides a flat list of all issues with filtering by status, type, and date range. Includes order and customer context.

**Request:**

```
GET /api/v1/admin/orders/issues?page=1&limit=20&status=submitted&type=damaged_item
```

| Query Param | Type   | Required | Description                                                |
| ----------- | ------ | -------- | ---------------------------------------------------------- |
| `page`      | string | No       | Page number (default: 1)                                   |
| `limit`     | string | No       | Items per page, max 100 (default: 20)                      |
| `status`    | string | No       | `submitted`, `under_review`, `resolved`, `rejected`        |
| `type`      | string | No       | `missing_item`, `wrong_item`, `damaged_item`, `late_order` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "issues": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0bab",
        "ticketNumber": "TKT-0001",
        "type": "damaged_item",
        "status": "submitted",
        "orderId": "681a2f3e4b5c6d7e8f9a0b4f",
        "trackingId": "ORD-20260418-001",
        "customer": {
          "id": "681a2f3e4b5c6d7e8f9a0b3e",
          "fullName": "Fatima Hassan"
        },
        "createdAt": "2026-04-19T09:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 45,
      "totalPages": 3
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load issues"
}
```

---

#### List Issues for an Order

**Method:** `GET`
**Path:** `/api/v1/orders/:orderId/issues`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (customer who owns the order)`

**Description:** Retrieve paginated list of issues/returns for a specific order.

**Endpoint Description:** Returns brief issue entries (ticket number, type, status) for the given order.

**Request:**

```
GET /api/v1/orders/681a2f3e4b5c6d7e8f9a0b4f/issues?page=1&limit=20
```

| Query Param | Type   | Required | Description              |
| ----------- | ------ | -------- | ------------------------ |
| `page`      | string | No       | Page number (default: 1) |
| `limit`     | string | No       | Max 100 (default: 20)    |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "issues": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0bab",
        "ticketNumber": "TKT-0001",
        "type": "damaged_item",
        "status": "submitted",
        "createdAt": "2026-04-19T09:00:00.000Z"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 1,
      "totalItems": 1,
      "limit": 20
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Order not found"
}
```

---

#### Get Issue Detail

**Method:** `GET`
**Path:** `/api/v1/orders/:orderId/issues/:issueId`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (customer who owns the order)`

**Description:** Retrieve full details of a specific issue/return ticket.

**Endpoint Description:** Returns the issue with order item details, notes, attachment URLs, admin notes, and status.

**Request:**

```
GET /api/v1/orders/681a2f3e4b5c6d7e8f9a0b4f/issues/681a2f3e4b5c6d7e8f9a0bab
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "681a2f3e4b5c6d7e8f9a0bab",
      "ticketNumber": "TKT-0001",
      "type": "damaged_item",
      "status": "submitted",
      "orderItem": {
        "name": "Summer Dress",
        "imagePath": "https://cdn.example.com/products/dress-001.jpg",
        "variantDetails": {
          "size": "M",
          "color": "Blue"
        }
      },
      "notes": "Item arrived with a tear on the side seam",
      "attachmentUrls": [
        "https://cdn.example.com/issues/damage-photo-1.jpg",
        "https://cdn.example.com/issues/damage-photo-2.jpg"
      ],
      "adminNote": null,
      "createdAt": "2026-04-19T09:00:00.000Z",
      "updatedAt": "2026-04-19T09:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Issue not found"
}
```

---

#### Create Issue

**Method:** `POST`
**Path:** `/api/v1/orders/:orderId/issues`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (customer who owns the order)`

**Description:** Create a new issue/return ticket for a specific order.

**Endpoint Description:** Submits an issue with type, optional item index, resolution preference, notes, and file attachments. Item-level types (`missing_item`, `wrong_item`, `damaged_item`) require `orderItemIndex`. `wrong_item` requires `resolution`. `wrong_item` and `damaged_item` require `fileIds`.

**Request:**

```json
{
  "type": "damaged_item",
  "orderItemIndex": 0,
  "resolution": "refund",
  "notes": "Item arrived with a tear on the side seam",
  "fileIds": ["681a2f3e4b5c6d7e8f9a0c01", "681a2f3e4b5c6d7e8f9a0c02"]
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "681a2f3e4b5c6d7e8f9a0bab",
      "ticketNumber": "TKT-0001",
      "type": "damaged_item",
      "status": "submitted",
      "createdAt": "2026-04-19T09:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "orderItemIndex is required for type \"damaged_item\""
}
```

---

#### Request Order Cancellation

**Method:** `POST`
**Path:** `/api/v1/orders/:orderId/cancel`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (customer who owns the order)`

**Description:** Request cancellation of an order that is in `pending` or `preparing` status.

**Endpoint Description:** Creates a cancellation request with reason and optional comments. Only allowed for orders in `pending` or `preparing` status.

**Request:**

```json
{
  "reason": "changed_mind",
  "comments": "I found a better price elsewhere"
}
```

| Reason Values        |
| -------------------- |
| `changed_mind`       |
| `found_better_price` |
| `ordered_by_mistake` |
| `delivery_too_long`  |
| `other`              |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "orderId": "681a2f3e4b5c6d7e8f9a0b4f",
    "status": "cancellation_requested",
    "message": "Cancellation request submitted"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Order cannot be cancelled in its current status"
}
```

---

#### Update Issue Status (Admin/Vendor)

**Method:** `PATCH`
**Path:** `/api/v1/orders/:orderId/issues/:issueId/status`
**State:** `MISSING`
**Auth:** `Admin or Brand Owner`

**Description:** Update the status of an issue/return ticket (admin or vendor action).

**Endpoint Description:** Allows admin or brand owner to transition issue status. Optionally adds an admin note explaining the resolution or rejection.

**Valid Transitions:**
| From | To |
|-----------------|-----------------|
| `submitted` | `under_review` |
| `under_review` | `resolved`, `rejected` |

**Request:**

```json
{
  "status": "resolved",
  "adminNote": "Refund processed. Amount will be credited within 3-5 business days."
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "681a2f3e4b5c6d7e8f9a0bab",
      "ticketNumber": "TKT-0001",
      "type": "damaged_item",
      "status": "resolved",
      "adminNote": "Refund processed. Amount will be credited within 3-5 business days.",
      "createdAt": "2026-04-19T09:00:00.000Z",
      "updatedAt": "2026-04-21T11:30:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Invalid status transition from 'resolved' to 'under_review'"
}
```

---

### 2.6 System Settings

#### Get Settings

**Method:** `GET`
**Path:** `/api/v1/admin/settings`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Retrieve current platform settings (shipping, tax, support contact).

**Endpoint Description:** Returns the platform-level settings. Creates default settings on first access if none exist.

**Request:**

```
GET /api/v1/admin/settings
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "shippingFee": 25.0,
    "freeShippingThreshold": 200.0,
    "taxPercent": 15.0,
    "supportPhone": "+966800123456",
    "supportEmail": "support@labees.com",
    "updatedAt": "2026-04-15T10:00:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load system settings"
}
```

---

#### Update Settings

**Method:** `PATCH`
**Path:** `/api/v1/admin/settings`
**State:** `AVAILABLE`
**Auth:** `Super Admin only`

**Description:** Partially update platform settings.

**Endpoint Description:** Updates only the provided fields. Requires super_admin role. At least one field must be provided.

**Request:**

```json
{
  "shippingFee": 30.0,
  "freeShippingThreshold": 250.0
}
```

| Field                   | Type   | Required | Constraints      |
| ----------------------- | ------ | -------- | ---------------- |
| `shippingFee`           | number | No       | Min: 0           |
| `freeShippingThreshold` | number | No       | Min: 0           |
| `taxPercent`            | number | No       | Min: 0, Max: 100 |
| `supportPhone`          | string | No       | 5-30 characters  |
| `supportEmail`          | string | No       | Valid email      |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "shippingFee": 30.0,
    "freeShippingThreshold": 250.0,
    "taxPercent": 15.0,
    "supportPhone": "+966800123456",
    "supportEmail": "support@labees.com",
    "updatedAt": "2026-04-21T14:00:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Only super_admin can update settings"
}
```

---

#### Update Payment Methods

**Method:** `PATCH`
**Path:** `/api/v1/admin/settings/payment-methods`
**State:** `MISSING`
**Auth:** `Super Admin`

**Description:** Configure available payment methods for the platform.

**Endpoint Description:** Enables or disables payment methods and configures their settings.

**Request:**

```json
{
  "methods": [
    {
      "type": "credit_card",
      "enabled": true,
      "config": {
        "provider": "stripe",
        "sandboxMode": false
      }
    },
    {
      "type": "cod",
      "enabled": true,
      "config": {}
    },
    {
      "type": "apple_pay",
      "enabled": false,
      "config": {}
    }
  ]
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "methods": [
      { "type": "credit_card", "enabled": true },
      { "type": "cod", "enabled": true },
      { "type": "apple_pay", "enabled": false }
    ],
    "updatedAt": "2026-04-21T14:30:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Invalid payment method type"
}
```

---

#### Update Notification Settings

**Method:** `PATCH`
**Path:** `/api/v1/admin/settings/notifications`
**State:** `MISSING`
**Auth:** `Super Admin`

**Description:** Configure platform notification templates and delivery channels.

**Endpoint Description:** Manages notification settings for various event types (order updates, promotions, system alerts).

**Request:**

```json
{
  "channels": {
    "push": true,
    "sms": true,
    "email": false
  },
  "templates": {
    "order_confirmation": {
      "enabled": true,
      "channels": ["push", "sms"]
    },
    "order_status_update": {
      "enabled": true,
      "channels": ["push"]
    },
    "promotional": {
      "enabled": false,
      "channels": []
    }
  }
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "channels": {
      "push": true,
      "sms": true,
      "email": false
    },
    "updatedAt": "2026-04-21T15:00:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Invalid notification channel"
}
```

---

### 2.7 Edit Profile

#### Get Profile

**Method:** `GET`
**Path:** `/api/v1/users/profile`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (any role)`

**Description:** Retrieve the authenticated user's profile.

**Endpoint Description:** Returns the current user's profile information excluding the password field.

**Request:**

```
GET /api/v1/users/profile
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "681a2f3e4b5c6d7e8f9a0b1c",
      "fullName": "Admin User",
      "email": "admin@labees.com",
      "gender": "male",
      "phoneNumber": "+966501234567",
      "dob": "1985-06-15T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/avatars/admin.jpg",
      "createdAt": "2025-12-01T08:00:00.000Z",
      "updatedAt": "2026-04-20T09:30:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "User not authenticated"
}
```

---

#### Update Profile

**Method:** `PUT` or `PATCH`
**Path:** `/api/v1/users/profile`
**State:** `AVAILABLE`
**Auth:** `Authenticated user (any role)`

**Description:** Update the authenticated user's profile information.

**Endpoint Description:** Partial update of user profile. Both PUT and PATCH are supported. Email is not updatable through this endpoint.

**Request:**

```json
{
  "fullName": "Admin Updated",
  "phoneNumber": "+966509998877",
  "avatarUrl": "https://cdn.example.com/avatars/admin-new.jpg"
}
```

| Field         | Type   | Required | Description                   |
| ------------- | ------ | -------- | ----------------------------- |
| `fullName`    | string | No       | 2-100 characters              |
| `phoneNumber` | string | No       | Valid phone with country code |
| `dob`         | string | No       | YYYY-MM-DD format             |
| `gender`      | string | No       | `male` or `female`            |
| `avatarUrl`   | string | No       | Valid URL                     |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "681a2f3e4b5c6d7e8f9a0b1c",
      "fullName": "Admin Updated",
      "email": "admin@labees.com",
      "gender": "male",
      "phoneNumber": "+966509998877",
      "dob": "1985-06-15T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/avatars/admin-new.jpg",
      "createdAt": "2025-12-01T08:00:00.000Z",
      "updatedAt": "2026-04-21T16:00:00.000Z"
    }
  },
  "message": "User information updated successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "User not found"
}
```

---

## 3. Vendor Panel

### 3.1 Dashboard

#### Vendor Dashboard Stats

**Method:** `GET`
**Path:** `/api/v1/vendor/dashboard/stats`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Retrieve dashboard statistics for the authenticated vendor's brand.

**Endpoint Description:** Returns total sales, orders, revenue, average rating, and return count for the vendor's brand within the specified period. Automatically resolves the brand from the authenticated user.

**Request:**

```
GET /api/v1/vendor/dashboard/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalSales": 320,
    "totalOrders": 156,
    "totalRevenue": 45200.0,
    "avgRating": 4.3,
    "returnCount": 5
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found for this vendor"
}
```

---

#### Vendor Sales Chart

**Method:** `GET`
**Path:** `/api/v1/vendor/dashboard/sales-chart`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Retrieve sales performance chart data for the vendor's brand.

**Endpoint Description:** Returns time-bucketed sales and order count data for the vendor's brand. Only delivered orders are counted toward revenue.

**Request:**

```
GET /api/v1/vendor/dashboard/sales-chart?period=weekly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "period": "weekly",
    "data": [
      { "date": "2026-04-15", "sales": 5200.0, "orderCount": 18 },
      { "date": "2026-04-16", "sales": 7100.0, "orderCount": 24 },
      { "date": "2026-04-17", "sales": 4300.0, "orderCount": 15 },
      { "date": "2026-04-18", "sales": 8200.0, "orderCount": 28 },
      { "date": "2026-04-19", "sales": 9500.0, "orderCount": 32 },
      { "date": "2026-04-20", "sales": 6800.0, "orderCount": 22 },
      { "date": "2026-04-21", "sales": 4100.0, "orderCount": 17 }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found for this vendor"
}
```

---

### 3.2 Orders Management

#### List Brand Orders

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/orders`
**State:** `PARTIAL`
**Auth:** `Brand Owner`

**Description:** Paginated list of orders for a specific brand.

**Endpoint Description:** Returns orders for the brand with customer info. Currently supports `page`, `limit`, and `status` filter. **Missing:** search by customer name or tracking ID, sort options.

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/orders?page=1&limit=10&status=delivered
```

| Query Param | Type   | Required | Description                    | Current Support |
| ----------- | ------ | -------- | ------------------------------ | --------------- |
| `page`      | string | No       | Page number (default: 1)       | Yes             |
| `limit`     | string | No       | Max 100 (default: 10)          | Yes             |
| `status`    | string | No       | Order status filter            | Yes             |
| `search`    | string | No       | Search tracking ID or customer | No (needs impl) |
| `sort`      | string | No       | Sort field                     | No (needs impl) |
| `order`     | string | No       | `asc` or `desc`                | No (needs impl) |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b4f",
        "trackingId": "ORD-20260418-001",
        "brand": {
          "id": "681a2f3e4b5c6d7e8f9a0b5a",
          "name": "Fashion House"
        },
        "previewItem": {
          "product": {
            "id": "681a2f3e4b5c6d7e8f9a0b8d",
            "name": "Summer Dress",
            "imagePath": "https://cdn.example.com/products/dress-001.jpg"
          },
          "quantity": 2,
          "priceAtPurchase": 125.0,
          "lineTotal": 250.0
        },
        "itemCount": 3,
        "total": 375.0,
        "status": "delivered",
        "customer": {
          "id": "681a2f3e4b5c6d7e8f9a0b3e",
          "fullName": "Fatima Hassan",
          "email": "fatima@example.com"
        },
        "createdAt": "2026-04-18T16:45:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 156,
      "totalPages": 16
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

#### Get Brand Order Detail

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/orders/:orderId`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Retrieve full order details for a brand-specific order.

**Endpoint Description:** Returns the complete order with customer info, all line items with product snapshots, shipping address, and order totals. This single response covers customer info, order items, payment breakdown, and delivery details.

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/orders/681a2f3e4b5c6d7e8f9a0b4f
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "id": "681a2f3e4b5c6d7e8f9a0b4f",
    "trackingId": "ORD-20260418-001",
    "brand": {
      "id": "681a2f3e4b5c6d7e8f9a0b5a",
      "name": "Fashion House"
    },
    "items": [
      {
        "product": {
          "id": "681a2f3e4b5c6d7e8f9a0b8d",
          "name": "Summer Dress",
          "imagePath": "https://cdn.example.com/products/dress-001.jpg"
        },
        "variantDetails": {
          "size": "M",
          "color": "Blue",
          "colorHex": "#0000FF"
        },
        "quantity": 2,
        "priceAtPurchase": 125.0,
        "lineTotal": 250.0
      }
    ],
    "subtotal": 350.0,
    "shippingCost": 25.0,
    "total": 375.0,
    "status": "delivered",
    "customer": {
      "id": "681a2f3e4b5c6d7e8f9a0b3e",
      "fullName": "Fatima Hassan",
      "email": "fatima@example.com",
      "phone": "+966508765432"
    },
    "shippingAddress": {
      "fullName": "Fatima Hassan",
      "street": "123 King Fahd Road",
      "city": "Riyadh",
      "postalCode": "12211",
      "country": "Saudi Arabia",
      "phone": "+966508765432"
    },
    "createdAt": "2026-04-18T16:45:00.000Z"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Order not found"
}
```

---

#### Update Brand Order Status

**Method:** `PATCH`
**Path:** `/api/v1/brands/:brandId/orders/:orderId/status`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Update the status of a brand-specific order.

**Endpoint Description:** Transitions order status. Uses the same valid transition rules as the admin order status endpoint.

**Request:**

```json
{
  "status": "preparing"
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Order status updated",
  "data": {
    "orderId": "681a2f3e4b5c6d7e8f9a0b4f",
    "previousStatus": "pending",
    "newStatus": "preparing"
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Invalid status transition from 'delivered' to 'preparing'"
}
```

---

### 3.3 Products Management

#### List Products

**Method:** `GET`
**Path:** `/api/v1/products`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Paginated list of products with search, brand, and category filtering.

**Endpoint Description:** Returns products with localization support. Vendors can filter by their `brandId` to see only their products. Search works across product names.

**Request:**

```
GET /api/v1/products?page=1&limit=10&brandId=681a2f3e4b5c6d7e8f9a0b5a&search=dress&categoryId=681a2f3e4b5c6d7e8f9a0d01
```

| Query Param   | Type   | Required | Description                            |
| ------------- | ------ | -------- | -------------------------------------- |
| `page`        | string | No       | Page number (default: 1)               |
| `limit`       | string | No       | Max 100 (default: 10)                  |
| `brandId`     | string | No       | Filter by brand                        |
| `categoryId`  | string | No       | Filter by single category              |
| `categoryIds` | string | No       | Comma-separated category IDs           |
| `search`      | string | No       | Search by product name (max 100 chars) |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b8d",
        "name": "Summer Dress",
        "description": "Light and comfortable summer dress",
        "originalPrice": 150.0,
        "discount": 20,
        "discountType": "percentage",
        "imagePaths": [
          "https://cdn.example.com/products/dress-001.jpg",
          "https://cdn.example.com/products/dress-002.jpg"
        ],
        "variants": [
          {
            "size": "M",
            "color": "Blue",
            "price": 150.0,
            "stock": 25,
            "imagePaths": [
              "https://cdn.example.com/products/dress-001-m-blue.jpg"
            ]
          }
        ],
        "category": {
          "id": "681a2f3e4b5c6d7e8f9a0d01",
          "slug": "dresses",
          "content": "Dresses"
        },
        "brand": {
          "id": "681a2f3e4b5c6d7e8f9a0b5a",
          "name": "Fashion House"
        },
        "createdAt": "2026-03-01T10:00:00.000Z",
        "updatedAt": "2026-04-15T14:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 32,
      "totalPages": 4
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Failed to load products"
}
```

---

#### Get Product

**Method:** `GET`
**Path:** `/api/v1/products/:productId`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve a single product's full details.

**Endpoint Description:** Returns product with all variants, localized content, and full brand/category info.

**Request:**

```
GET /api/v1/products/681a2f3e4b5c6d7e8f9a0b8d
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": "Summer Dress",
      "description": "Light and comfortable summer dress",
      "originalPrice": 150.0,
      "discount": 20,
      "discountType": "percentage",
      "imagePaths": ["https://cdn.example.com/products/dress-001.jpg"],
      "variants": [
        {
          "size": "S",
          "color": "Blue",
          "price": 150.0,
          "stock": 10,
          "imagePaths": [
            "https://cdn.example.com/products/dress-001-s-blue.jpg"
          ]
        },
        {
          "size": "M",
          "color": "Blue",
          "price": 150.0,
          "stock": 25,
          "imagePaths": [
            "https://cdn.example.com/products/dress-001-m-blue.jpg"
          ]
        }
      ],
      "category": {
        "id": "681a2f3e4b5c6d7e8f9a0d01",
        "slug": "dresses",
        "content": "Dresses"
      },
      "brand": {
        "id": "681a2f3e4b5c6d7e8f9a0b5a",
        "name": "Fashion House"
      },
      "createdAt": "2026-03-01T10:00:00.000Z",
      "updatedAt": "2026-04-15T14:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Product not found"
}
```

---

#### Create Product

**Method:** `POST`
**Path:** `/api/v1/products`
**State:** `AVAILABLE`
**Auth:** `Brand Owner or Admin`

**Description:** Create a new product.

**Endpoint Description:** Creates a product with optional variants and discount. If `discount` is provided, `discountType` is required. Percentage discounts cannot exceed 100%. Fixed discounts must be less than the original price.

**Request:**

```json
{
  "name": "Summer Dress",
  "description": "Light and comfortable summer dress",
  "originalPrice": 150.0,
  "discount": 20,
  "discountType": "percentage",
  "brandId": "681a2f3e4b5c6d7e8f9a0b5a",
  "categoryId": "681a2f3e4b5c6d7e8f9a0d01",
  "images": ["https://cdn.example.com/products/dress-001.jpg"],
  "variants": [
    {
      "size": "M",
      "color": "Blue",
      "price": 150.0,
      "stock": 25,
      "imagePaths": ["https://cdn.example.com/products/dress-001-m-blue.jpg"]
    }
  ]
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": "Summer Dress",
      "description": "Light and comfortable summer dress",
      "originalPrice": 150.0,
      "discount": 20,
      "discountType": "percentage",
      "imagePaths": ["https://cdn.example.com/products/dress-001.jpg"],
      "createdAt": "2026-04-21T17:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Percentage discount cannot exceed 100%"
}
```

---

#### Update Product

**Method:** `PUT`
**Path:** `/api/v1/products/:productId`
**State:** `AVAILABLE`
**Auth:** `Brand Member or Owner`

**Description:** Update an existing product's information.

**Endpoint Description:** Partial update of product fields. All fields are optional.

**Request:**

```json
{
  "name": "Summer Dress - Updated",
  "originalPrice": 160.0
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": "Summer Dress - Updated",
      "originalPrice": 160.0,
      "updatedAt": "2026-04-21T18:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Product not found"
}
```

---

#### Delete Product

**Method:** `DELETE`
**Path:** `/api/v1/products/:productId`
**State:** `AVAILABLE`
**Auth:** `Brand Owner or Admin`

**Description:** Permanently delete a product.

**Endpoint Description:** Removes the product document.

**Request:**

```
DELETE /api/v1/products/681a2f3e4b5c6d7e8f9a0b8d
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Product deleted successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Product not found"
}
```

---

#### Get Product Variants

**Method:** `GET`
**Path:** `/api/v1/products/:productId/variants`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve all variants for a specific product.

**Endpoint Description:** Returns the variant sub-document array from the product. Each variant has size, color, price, stock, and image paths.

**Request:**

```
GET /api/v1/products/681a2f3e4b5c6d7e8f9a0b8d/variants
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "variants": [
      {
        "size": "M",
        "color": "Red",
        "colorHex": "#FF0000",
        "price": 150.0,
        "stock": 25,
        "imagePaths": ["https://storage.example.com/variants/red-m-dress.jpg"]
      },
      {
        "size": "L",
        "color": "Blue",
        "colorHex": "#0000FF",
        "price": 150.0,
        "stock": 10,
        "imagePaths": ["https://storage.example.com/variants/blue-l-dress.jpg"]
      }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Product not found"
}
```

---

#### Add Product Variant

**Method:** `POST`
**Path:** `/api/v1/products/variants`
**State:** `AVAILABLE`
**Auth:** `Brand Member or Owner`

**Description:** Add a new variant to a product. The `productId` is provided in the request body.

**Endpoint Description:** Pushes a new variant sub-document to the product's `variants` array. Returns the updated product summary (without variants array).

**Request:**

```json
{
  "productId": "681a2f3e4b5c6d7e8f9a0b8d",
  "variant": {
    "size": "XL",
    "color": "Green",
    "price": 160.0,
    "stock": 15,
    "imagePaths": ["https://storage.example.com/variants/green-xl-dress.jpg"]
  }
}
```

| Field                | Type     | Required | Description                        |
| -------------------- | -------- | -------- | ---------------------------------- |
| `productId`          | string   | Yes      | Product ID (24-char hex)           |
| `variant`            | object   | Yes      | Variant data                       |
| `variant.size`       | string   | Yes      | One of: `S`, `M`, `L`, `XL`, `XXL` |
| `variant.color`      | string   | Yes      | Color name (non-empty string)      |
| `variant.price`      | number   | Yes      | Non-negative price                 |
| `variant.stock`      | number   | No       | Non-negative integer (default: 0)  |
| `variant.imagePaths` | string[] | Yes      | At least 1, max 10 image URLs      |

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": {
        "en": { "name": "Summer Dress" },
        "ar": { "name": "فستان صيفي" }
      },
      "originalPrice": 150.0,
      "discount": 10,
      "discountType": "percentage",
      "imagePaths": ["https://storage.example.com/products/dress-01.jpg"],
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T15:00:00.000Z"
    }
  },
  "message": "Variant added successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Product not found"
}
```

---

#### Update Product Variant

**Method:** `PUT`
**Path:** `/api/v1/products/variants`
**State:** `AVAILABLE`
**Auth:** `Brand Member or Owner`

**Description:** Update an existing variant by positional index. The `productId` is provided in the request body.

**Endpoint Description:** Updates the variant at the specified index in the product's variants array. All variant fields are optional on update. Returns the updated product summary (without variants array).

**Request:**

```json
{
  "productId": "681a2f3e4b5c6d7e8f9a0b8d",
  "variantIndex": 0,
  "variant": {
    "price": 140.0,
    "stock": 30
  }
}
```

| Field                | Type     | Required | Description                         |
| -------------------- | -------- | -------- | ----------------------------------- |
| `productId`          | string   | Yes      | Product ID (24-char hex)            |
| `variantIndex`       | number   | Yes      | Non-negative integer index          |
| `variant`            | object   | Yes      | At least one field must be provided |
| `variant.size`       | string   | No       | One of: `S`, `M`, `L`, `XL`, `XXL`  |
| `variant.color`      | string   | No       | Color name                          |
| `variant.price`      | number   | No       | Non-negative price                  |
| `variant.stock`      | number   | No       | Non-negative integer                |
| `variant.imagePaths` | string[] | No       | At least 1, max 10 image URLs       |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": {
        "en": { "name": "Summer Dress" },
        "ar": { "name": "فستان صيفي" }
      },
      "originalPrice": 150.0,
      "discount": 10,
      "discountType": "percentage",
      "imagePaths": ["https://storage.example.com/products/dress-01.jpg"],
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T16:00:00.000Z"
    }
  },
  "message": "Variant updated successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Variant index out of range"
}
```

---

#### Delete Product Variant

**Method:** `DELETE`
**Path:** `/api/v1/products/variants`
**State:** `AVAILABLE`
**Auth:** `Brand Member or Owner`

**Description:** Delete a variant by positional index. The `productId` is provided in the request body.

**Endpoint Description:** Removes the variant at the specified index from the product's variants array. Returns the updated product summary (without variants array).

**Request:**

```json
{
  "productId": "681a2f3e4b5c6d7e8f9a0b8d",
  "variantIndex": 2
}
```

| Field          | Type   | Required | Description                |
| -------------- | ------ | -------- | -------------------------- |
| `productId`    | string | Yes      | Product ID (24-char hex)   |
| `variantIndex` | number | Yes      | Non-negative integer index |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "681a2f3e4b5c6d7e8f9a0b8d",
      "name": {
        "en": { "name": "Summer Dress" },
        "ar": { "name": "فستان صيفي" }
      },
      "originalPrice": 150.0,
      "discount": 10,
      "discountType": "percentage",
      "imagePaths": ["https://storage.example.com/products/dress-01.jpg"],
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T17:00:00.000Z"
    }
  },
  "message": "Variant deleted successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Variant index out of range"
}
```

---

#### Vendor Product Stats

**Method:** `GET`
**Path:** `/api/v1/vendor/products/stats`
**State:** `MISSING`
**Auth:** `Brand Owner`

**Description:** Retrieve product statistics for the authenticated vendor's brand.

**Endpoint Description:** Returns total products, active/inactive counts, low stock alerts, and top-selling products for the vendor's brand.

**Request:**

```
GET /api/v1/vendor/products/stats?period=monthly
```

| Query Param | Type   | Required | Values                       | Default   |
| ----------- | ------ | -------- | ---------------------------- | --------- |
| `period`    | string | No       | `daily`, `weekly`, `monthly` | `monthly` |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "totalProducts": 32,
    "activeProducts": 28,
    "inactiveProducts": 4,
    "lowStockProducts": 6,
    "outOfStockProducts": 2,
    "topSelling": [
      {
        "productId": "681a2f3e4b5c6d7e8f9a0b8d",
        "name": "Summer Dress",
        "unitsSold": 45,
        "revenue": 5625.0
      }
    ],
    "averageRating": 4.3,
    "totalReviews": 128
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found for this vendor"
}
```

---

### 3.4 Store Profile

#### Get My Brand

**Method:** `GET`
**Path:** `/api/v1/brands/me`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Retrieve the authenticated vendor's brand profile.

**Endpoint Description:** Returns the brand owned by the authenticated user with full details including owner info.

**Request:**

```
GET /api/v1/brands/me
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "681a2f3e4b5c6d7e8f9a0b5a",
      "name": {
        "en": { "name": "Fashion House" },
        "ar": { "name": "بيت الأزياء" }
      },
      "description": {
        "en": { "name": "Premium fashion brand" },
        "ar": { "name": "علامة أزياء فاخرة" }
      },
      "imageUrl": "https://cdn.example.com/brands/fashion-house.jpg",
      "owner": {
        "id": "681a2f3e4b5c6d7e8f9a0b1c",
        "fullName": "Ahmed Ali",
        "email": "ahmed@brand.com",
        "role": "brand_owner"
      },
      "createdAt": "2026-01-15T08:30:00.000Z",
      "updatedAt": "2026-04-10T14:22:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

#### Update Brand

**Method:** `PUT`
**Path:** `/api/v1/brands/:brandId`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Update the brand profile.

**Endpoint Description:** Partial update of brand name and description (localized content).

**Request:**

```json
{
  "name": {
    "en": { "name": "Fashion House Updated" },
    "ar": { "name": "بيت الأزياء المحدث" }
  },
  "description": { "en": { "name": "Premium fashion brand - updated" } }
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "681a2f3e4b5c6d7e8f9a0b5a",
      "name": {
        "en": { "name": "Fashion House Updated" },
        "ar": { "name": "بيت الأزياء المحدث" }
      },
      "description": {
        "en": { "name": "Premium fashion brand - updated" },
        "ar": { "name": "علامة أزياء فاخرة" }
      },
      "imageUrl": "https://cdn.example.com/brands/fashion-house.jpg",
      "owner": {
        "id": "681a2f3e4b5c6d7e8f9a0b1c",
        "fullName": "Ahmed Ali",
        "email": "ahmed@brand.com",
        "role": "brand_owner"
      },
      "createdAt": "2026-01-15T08:30:00.000Z",
      "updatedAt": "2026-04-21T18:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found or not owned by user"
}
```

---

#### Create Store Section

**Method:** `POST`
**Path:** `/api/v1/brands/:brandId/sections`
**State:** `MISSING`
**Auth:** `Brand Owner`

**Description:** Create a new section/category within the brand store.

**Endpoint Description:** Sections are sub-groupings within a brand (e.g., "New Arrivals", "Best Sellers", "Summer Collection"). Used to organize products on the store page.

**Request:**

```json
{
  "title": { "en": "New Arrivals", "ar": "وصل حديثاً" },
  "description": {
    "en": "Latest products added this week",
    "ar": "أحدث المنتجات المضافة هذا الأسبوع"
  },
  "productIds": ["681a2f3e4b5c6d7e8f9a0b8d", "681a2f3e4b5c6d7e8f9a0b9e"],
  "displayOrder": 1,
  "isActive": true
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "section": {
      "id": "681a2f3e4b5c6d7e8f9a0e01",
      "brandId": "681a2f3e4b5c6d7e8f9a0b5a",
      "title": { "en": "New Arrivals", "ar": "وصل حديثاً" },
      "description": {
        "en": "Latest products added this week",
        "ar": "أحدث المنتجات المضافة هذا الأسبوع"
      },
      "productIds": ["681a2f3e4b5c6d7e8f9a0b8d", "681a2f3e4b5c6d7e8f9a0b9e"],
      "displayOrder": 1,
      "isActive": true,
      "createdAt": "2026-04-21T19:00:00.000Z",
      "updatedAt": "2026-04-21T19:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

#### Update Store Section

**Method:** `PUT`
**Path:** `/api/v1/brands/:brandId/sections/:sectionId`
**State:** `MISSING`
**Auth:** `Brand Owner`

**Description:** Update an existing store section.

**Endpoint Description:** Partial update of section fields. All fields are optional.

**Request:**

```json
{
  "title": { "en": "New Arrivals - Spring", "ar": "وصل حديثاً - الربيع" },
  "displayOrder": 2,
  "isActive": true
}
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "section": {
      "id": "681a2f3e4b5c6d7e8f9a0e01",
      "brandId": "681a2f3e4b5c6d7e8f9a0b5a",
      "title": { "en": "New Arrivals - Spring", "ar": "وصل حديثاً - الربيع" },
      "displayOrder": 2,
      "isActive": true,
      "createdAt": "2026-04-21T19:00:00.000Z",
      "updatedAt": "2026-04-21T19:30:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Section not found"
}
```

---

#### Delete Store Section

**Method:** `DELETE`
**Path:** `/api/v1/brands/:brandId/sections/:sectionId`
**State:** `MISSING`
**Auth:** `Brand Owner`

**Description:** Delete a store section.

**Endpoint Description:** Removes the section. Products within the section are not deleted, only the section grouping is removed.

**Request:**

```
DELETE /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/sections/681a2f3e4b5c6d7e8f9a0e01
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Section deleted successfully"
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Section not found"
}
```

---

#### List Brand Members

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/members`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** List all team members of a brand.

**Endpoint Description:** Returns paginated list of brand members (users with `brand_member` role associated with the brand).

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/members?page=1&limit=10
```

| Query Param | Type   | Required | Description              |
| ----------- | ------ | -------- | ------------------------ |
| `page`      | string | No       | Page number (default: 1) |
| `limit`     | string | No       | Max 100 (default: 10)    |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brandMembers": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0f01",
        "fullName": "Mohammed Saleh",
        "email": "mohammed@fashionhouse.com",
        "gender": "male",
        "phoneNumber": "+966505551234",
        "dob": "1993-07-22T00:00:00.000Z",
        "role": "brand_member",
        "createdAt": "2026-02-01T10:00:00.000Z",
        "updatedAt": "2026-04-10T09:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 5,
      "totalPages": 1
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

#### Create Brand Member

**Method:** `POST`
**Path:** `/api/v1/brands/:brandId/members`
**State:** `AVAILABLE`
**Auth:** `Brand Owner`

**Description:** Add a new team member to the brand.

**Endpoint Description:** Creates a user with `brand_member` role associated with the brand. Validates email uniqueness, password match, and minimum age (18 years).

**Request:**

```json
{
  "fullName": "Noura Ahmed",
  "email": "noura@fashionhouse.com",
  "password": "securepass789",
  "confirmPassword": "securepass789",
  "phoneNumber": "+966506667890",
  "gender": "female",
  "dob": "1994-11-05"
}
```

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "brandMember": {
      "id": "681a2f3e4b5c6d7e8f9a0f02",
      "fullName": "Noura Ahmed",
      "email": "noura@fashionhouse.com",
      "gender": "female",
      "phoneNumber": "+966506667890",
      "dob": "1994-11-05T00:00:00.000Z",
      "role": "brand_member",
      "createdAt": "2026-04-21T20:00:00.000Z",
      "updatedAt": "2026-04-21T20:00:00.000Z"
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "User with this email already exists"
}
```

---

#### Get Brand Categories

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/categories`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve a brand with its categories that have products. Used by Store Profile and Vendor Details screens.

**Endpoint Description:** Returns the brand with populated owner info and a list of categories that have products under this brand, each with a `productCount`.

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/categories?localized=true
```

| Query Param | Type   | Required | Description                                              |
| ----------- | ------ | -------- | -------------------------------------------------------- |
| `localized` | string | No       | `true` to return localized string instead of full object |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "681a2f3e4b5c6d7e8f9a0b5a",
      "name": {
        "en": { "name": "Fashion House" },
        "ar": { "name": "بيت الأزياء" }
      },
      "description": {
        "en": { "name": "Premium fashion brand" },
        "ar": { "name": "علامة أزياء فاخرة" }
      },
      "imageUrl": "https://storage.example.com/brands/fashion-house.jpg",
      "owner": {
        "id": "681a2f3e4b5c6d7e8f9a0b2a",
        "fullName": "Ahmed Al-Rashid",
        "email": "ahmed@fashionhouse.com",
        "role": "brand_owner"
      },
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T10:00:00.000Z"
    },
    "categories": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0c01",
        "slug": "dresses",
        "content": {
          "en": { "name": "Dresses" },
          "ar": { "name": "فساتين" }
        },
        "productCount": 12
      },
      {
        "id": "681a2f3e4b5c6d7e8f9a0c02",
        "slug": "accessories",
        "content": {
          "en": { "name": "Accessories" },
          "ar": { "name": "إكسسوارات" }
        },
        "productCount": 5
      }
    ]
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

#### Get Brand Products

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/products`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve paginated products for a brand, optionally filtered by category. Used by Store Profile and Vendor Details screens.

**Endpoint Description:** Returns products with populated category and brand info. Supports filtering by `categoryId` or `categorySlug` (mutually exclusive).

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/products?page=1&limit=10&categoryId=681a2f3e4b5c6d7e8f9a0c01&localized=true
```

| Query Param    | Type   | Required | Description                                              |
| -------------- | ------ | -------- | -------------------------------------------------------- |
| `page`         | string | No       | Page number (default: 1)                                 |
| `limit`        | string | No       | Items per page, max 100 (default: 10)                    |
| `categoryId`   | string | No       | Filter by category ID (24-char hex)                      |
| `categorySlug` | string | No       | Filter by category slug (mutually exclusive with above)  |
| `localized`    | string | No       | `true` to return localized string instead of full object |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0b8d",
        "name": {
          "en": { "name": "Summer Dress" },
          "ar": { "name": "فستان صيفي" }
        },
        "description": {
          "en": { "name": "Light summer dress" },
          "ar": { "name": "فستان صيفي خفيف" }
        },
        "originalPrice": 150.0,
        "discount": 10,
        "discountType": "percentage",
        "imagePaths": ["https://storage.example.com/products/dress-01.jpg"],
        "variants": [
          {
            "size": "M",
            "color": "Red",
            "colorHex": "#FF0000",
            "price": 150.0,
            "stock": 25,
            "imagePaths": [
              "https://storage.example.com/variants/red-m-dress.jpg"
            ]
          }
        ],
        "category": {
          "id": "681a2f3e4b5c6d7e8f9a0c01",
          "slug": "dresses",
          "content": {
            "en": { "name": "Dresses" },
            "ar": { "name": "فساتين" }
          }
        },
        "brand": {
          "id": "681a2f3e4b5c6d7e8f9a0b5a",
          "name": {
            "en": { "name": "Fashion House" },
            "ar": { "name": "بيت الأزياء" }
          },
          "description": {
            "en": { "name": "Premium fashion brand" },
            "ar": { "name": "علامة أزياء فاخرة" }
          }
        },
        "createdAt": "2026-04-21T10:00:00.000Z",
        "updatedAt": "2026-04-21T10:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 12,
      "totalPages": 2
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

### 3.5 Reviews

#### List Product Reviews

**Method:** `GET`
**Path:** `/api/v1/products/:productId/reviews`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve paginated reviews for a specific product with summary statistics.

**Endpoint Description:** Returns reviews with user info, rating, comment, and an aggregate summary (average rating, total reviews).

**Request:**

```
GET /api/v1/products/681a2f3e4b5c6d7e8f9a0b8d/reviews?page=1&limit=20
```

| Query Param | Type   | Required | Description              |
| ----------- | ------ | -------- | ------------------------ |
| `page`      | string | No       | Page number (default: 1) |
| `limit`     | string | No       | Max 100 (default: 20)    |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.3,
      "totalReviews": 28
    },
    "reviews": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0g01",
        "user": {
          "id": "681a2f3e4b5c6d7e8f9a0b3e",
          "fullName": "Fatima Hassan"
        },
        "rating": 5,
        "comment": "Excellent quality! Love the fabric.",
        "createdAt": "2026-04-15T10:30:00.000Z",
        "updatedAt": "2026-04-15T10:30:00.000Z"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 2,
      "totalItems": 28,
      "limit": 20
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Product not found"
}
```

---

#### Add Product Review

**Method:** `POST`
**Path:** `/api/v1/products/:productId/reviews`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Add a review for a product. Only users who have purchased and received the product can review it.

**Endpoint Description:** Validates that the user has a delivered order containing this product. Each user can only review a product once.

**Request:**

```json
{
  "rating": 4,
  "comment": "Great quality, fits perfectly!"
}
```

| Field     | Type   | Required | Description      |
| --------- | ------ | -------- | ---------------- |
| `rating`  | number | Yes      | Integer 1–5      |
| `comment` | string | No       | 1–500 characters |

**Response — Success (201):**

```json
{
  "success": true,
  "message": "Review added successfully."
}
```

**Response — Error (403):**

```json
{
  "success": false,
  "message": "You can only review products you have purchased and received."
}
```

**Response — Error (409):**

```json
{
  "success": false,
  "message": "You have already reviewed this product."
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Product not found"
}
```

---

#### Update Product Review

**Method:** `PATCH`
**Path:** `/api/v1/products/:productId/reviews/:reviewId`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Update an existing review. Only the review author can update it.

**Endpoint Description:** At least one of `rating` or `comment` must be provided. Returns the updated review with populated user info.

**Request:**

```json
{
  "rating": 5,
  "comment": "Updated: Even better than I thought!"
}
```

| Field     | Type   | Required | Description                           |
| --------- | ------ | -------- | ------------------------------------- |
| `rating`  | number | No       | Integer 1–5 (at least one field)      |
| `comment` | string | No       | 1–500 characters (at least one field) |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "review": {
      "id": "681a2f3e4b5c6d7e8f9a0g01",
      "user": {
        "id": "681a2f3e4b5c6d7e8f9a0b3e",
        "fullName": "Fatima Hassan"
      },
      "rating": 5,
      "comment": "Updated: Even better than I thought!",
      "createdAt": "2026-04-15T10:30:00.000Z",
      "updatedAt": "2026-04-21T18:00:00.000Z"
    }
  }
}
```

**Response — Error (403):**

```json
{
  "success": false,
  "message": "You can only update your own review."
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Review not found."
}
```

---

#### Delete Product Review

**Method:** `DELETE`
**Path:** `/api/v1/products/:productId/reviews/:reviewId`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Delete an existing review. Only the review author can delete it.

**Request:**

```
DELETE /api/v1/products/681a2f3e4b5c6d7e8f9a0b8d/reviews/681a2f3e4b5c6d7e8f9a0g01
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Review deleted successfully."
}
```

**Response — Error (403):**

```json
{
  "success": false,
  "message": "You can only delete your own review."
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Review not found."
}
```

---

#### Brand Reviews (Aggregated)

**Method:** `GET`
**Path:** `/api/v1/brands/:brandId/reviews`
**State:** `MISSING`
**Auth:** `Brand Owner`

**Description:** Retrieve aggregated reviews across all products in a brand.

**Endpoint Description:** Returns all reviews for the brand's products with product-level context. Useful for vendor review management.

**Request:**

```
GET /api/v1/brands/681a2f3e4b5c6d7e8f9a0b5a/reviews?page=1&limit=20&rating=5
```

| Query Param | Type   | Required | Description                |
| ----------- | ------ | -------- | -------------------------- |
| `page`      | string | No       | Page number (default: 1)   |
| `limit`     | string | No       | Max 100 (default: 20)      |
| `rating`    | string | No       | Filter by rating (1-5)     |
| `productId` | string | No       | Filter by specific product |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.3,
      "totalReviews": 128,
      "ratingDistribution": {
        "5": 72,
        "4": 35,
        "3": 12,
        "2": 6,
        "1": 3
      }
    },
    "reviews": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0g01",
        "product": {
          "id": "681a2f3e4b5c6d7e8f9a0b8d",
          "name": "Summer Dress"
        },
        "user": {
          "id": "681a2f3e4b5c6d7e8f9a0b3e",
          "fullName": "Fatima Hassan"
        },
        "rating": 5,
        "comment": "Excellent quality! Love the fabric.",
        "createdAt": "2026-04-15T10:30:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 128,
      "totalPages": 7
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Brand not found"
}
```

---

### 3.6 Returns & Issues

The vendor uses the same order issue endpoints documented in [Section 2.5 Returns & Order Issues](#25-returns--order-issues). The following are the relevant endpoints for vendor context:

| Endpoint                                               | State     | Notes                                         |
| ------------------------------------------------------ | --------- | --------------------------------------------- |
| `GET /api/v1/orders/:orderId/issues`                   | AVAILABLE | List issues for a vendor's order              |
| `GET /api/v1/orders/:orderId/issues/:issueId`          | AVAILABLE | Get issue detail                              |
| `POST /api/v1/orders/:orderId/issues`                  | AVAILABLE | Customer-facing (not typically vendor action) |
| `PATCH /api/v1/orders/:orderId/issues/:issueId/status` | MISSING   | Vendor resolves/rejects issues                |

The **Update Issue Status** endpoint is the key vendor-facing action for managing returns. See [Update Issue Status (Admin/Vendor)](#update-issue-status-adminvendor) in Section 2.5 for the full contract.

---

### 3.7 Edit Profile

Vendor profile editing uses the same shared user endpoints documented in [Section 2.7 Edit Profile](#27-edit-profile):

| Endpoint                    | State     |
| --------------------------- | --------- |
| `GET /api/v1/users/profile` | AVAILABLE |
| `PUT /api/v1/users/profile` | AVAILABLE |

---

## 4. Shared Resources

Endpoints used across multiple screens (Admin, Vendor, and customer-facing). These are independent resources referenced by various sections.

### 4.1 Uploads

#### Upload Image

**Method:** `POST`
**Path:** `/api/v1/uploads/images`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Upload a single image file. Used by Edit Profile, Add/Edit Product, and Store Profile screens.

**Endpoint Description:** Accepts `multipart/form-data` with a single `file` field. File must be JPEG, PNG, or WebP and under 5 MB. Returns the file ID and URL.

**Request:**

`Content-Type: multipart/form-data`

| Field  | Type | Required | Description                   |
| ------ | ---- | -------- | ----------------------------- |
| `file` | File | Yes      | JPEG, PNG, or WebP (max 5 MB) |

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "fileId": "681a2f3e4b5c6d7e8f9a0f10",
    "url": "https://storage.example.com/issues/1681234567890-image.jpg"
  }
}
```

**Response — Error (400):**

```json
{
  "success": false,
  "message": "No file uploaded."
}
```

**Response — Error (413):**

```json
{
  "success": false,
  "message": "File size exceeds the 5 MB limit."
}
```

**Response — Error (415):**

```json
{
  "success": false,
  "message": "Unsupported file type. Allowed types: image/jpeg, image/png, image/webp."
}
```

---

### 4.2 Addresses

#### List Addresses

**Method:** `GET`
**Path:** `/api/v1/addresses`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Retrieve all addresses for the authenticated user. Used by Edit Profile screens.

**Endpoint Description:** Returns addresses sorted by `isDefault` descending, then `createdAt` descending.

**Request:**

```
GET /api/v1/addresses
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": [
    {
      "id": "681a2f3e4b5c6d7e8f9a0a01",
      "city": "Riyadh",
      "street": "King Fahd Road",
      "buildingNumber": "42",
      "floor": "3",
      "isDefault": true
    },
    {
      "id": "681a2f3e4b5c6d7e8f9a0a02",
      "city": "Jeddah",
      "street": "Tahlia Street",
      "buildingNumber": "15",
      "floor": "1",
      "isDefault": false
    }
  ]
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Unknown error"
}
```

---

#### Get Address

**Method:** `GET`
**Path:** `/api/v1/addresses/:addressId`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Retrieve a single address by ID.

**Request:**

```
GET /api/v1/addresses/681a2f3e4b5c6d7e8f9a0a01
```

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "681a2f3e4b5c6d7e8f9a0a01",
      "city": "Riyadh",
      "street": "King Fahd Road",
      "buildingNumber": "42",
      "floor": "3",
      "isDefault": true
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "error": "Address not found"
}
```

---

#### Create Address

**Method:** `POST`
**Path:** `/api/v1/addresses`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Create a new address for the authenticated user. If `isDefault` is `true`, all other addresses are set to non-default.

**Request:**

```json
{
  "city": "Riyadh",
  "street": "King Fahd Road",
  "buildingNumber": "42",
  "floor": "3",
  "isDefault": true
}
```

| Field            | Type    | Required | Description      |
| ---------------- | ------- | -------- | ---------------- |
| `city`           | string  | Yes      | 2–100 characters |
| `street`         | string  | Yes      | 2–200 characters |
| `buildingNumber` | string  | Yes      | 1–20 characters  |
| `floor`          | string  | Yes      | 1–10 characters  |
| `isDefault`      | boolean | No       | Default: `false` |

**Response — Success (201):**

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "681a2f3e4b5c6d7e8f9a0a03",
      "city": "Riyadh",
      "street": "King Fahd Road",
      "buildingNumber": "42",
      "floor": "3",
      "isDefault": true
    }
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "error": "Unknown error"
}
```

---

#### Update Address

**Method:** `PUT`
**Path:** `/api/v1/addresses/:addressId`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Update an existing address. If `isDefault` is set to `true`, all other addresses are unset as default.

**Request:**

```json
{
  "city": "Riyadh",
  "street": "Olaya Street",
  "buildingNumber": "100",
  "floor": "5",
  "isDefault": true
}
```

| Field            | Type    | Required | Description      |
| ---------------- | ------- | -------- | ---------------- |
| `city`           | string  | No       | 2–100 characters |
| `street`         | string  | No       | 2–200 characters |
| `buildingNumber` | string  | No       | 1–20 characters  |
| `floor`          | string  | No       | 1–10 characters  |
| `isDefault`      | boolean | No       | —                |

**Response — Success (200):**

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "681a2f3e4b5c6d7e8f9a0a01",
      "city": "Riyadh",
      "street": "Olaya Street",
      "buildingNumber": "100",
      "floor": "5",
      "isDefault": true
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "error": "Address not found"
}
```

---

#### Delete Address

**Method:** `DELETE`
**Path:** `/api/v1/addresses/:addressId`
**State:** `AVAILABLE`
**Auth:** `Authenticated User`

**Description:** Delete an address belonging to the authenticated user.

**Request:**

```
DELETE /api/v1/addresses/681a2f3e4b5c6d7e8f9a0a01
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Address deleted successfully"
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "error": "Address not found"
}
```

---

### 4.3 Categories

#### List Categories

**Method:** `GET`
**Path:** `/api/v1/categories`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve categories with pagination, filtering, or in a separated format. Used by Product Management category picker and product filters.

**Endpoint Description:** Two response modes: default paginated list, or `?separated=true` which returns categories split into `mainCategories` and `subCategories` without pagination.

**Request:**

```
GET /api/v1/categories?page=1&limit=10&level=0&parentId=681a2f3e4b5c6d7e8f9a0c01&localized=true&separated=false
```

| Query Param | Type   | Required | Description                                                                    |
| ----------- | ------ | -------- | ------------------------------------------------------------------------------ |
| `page`      | string | No       | Page number (default: 1)                                                       |
| `limit`     | string | No       | Items per page (default: 10)                                                   |
| `level`     | string | No       | `0` for root categories, `1` for sub-categories                                |
| `parentId`  | string | No       | Filter by parent category ID                                                   |
| `localized` | string | No       | `true` to return localized string instead of full object                       |
| `separated` | string | No       | `true` to return `{ mainCategories, subCategories }` instead of paginated list |

**Response — Success (200, default paginated mode):**

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "categories": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0c01",
        "slug": "dresses",
        "content": {
          "en": { "name": "Dresses" },
          "ar": { "name": "فساتين" }
        },
        "imageUrl": null,
        "parent": null,
        "level": 0,
        "isActive": true,
        "sortOrder": 1,
        "createdAt": "2026-04-21T10:00:00.000Z",
        "updatedAt": "2026-04-21T10:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 15,
      "totalPages": 2
    }
  }
}
```

**Response — Success (200, `?separated=true` mode):**

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "mainCategories": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0c01",
        "slug": "dresses",
        "content": {
          "en": { "name": "Dresses" },
          "ar": { "name": "فساتين" }
        },
        "imageUrl": null,
        "parent": null,
        "level": 0,
        "isActive": true,
        "sortOrder": 1,
        "createdAt": "2026-04-21T10:00:00.000Z",
        "updatedAt": "2026-04-21T10:00:00.000Z"
      }
    ],
    "subCategories": [
      {
        "id": "681a2f3e4b5c6d7e8f9a0c10",
        "slug": "casual-dresses",
        "content": {
          "en": { "name": "Casual Dresses" },
          "ar": { "name": "فساتين كاجوال" }
        },
        "imageUrl": null,
        "isActive": true,
        "sortOrder": 1,
        "parentId": "681a2f3e4b5c6d7e8f9a0c01",
        "level": 1
      }
    ]
  }
}
```

**Response — Error:**

```json
{
  "success": false,
  "message": "Failed to get categories"
}
```

---

#### Get Category by ID

**Method:** `GET`
**Path:** `/api/v1/categories/:categoryId`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve a single category by ID, including its active child categories.

**Request:**

```
GET /api/v1/categories/681a2f3e4b5c6d7e8f9a0c01?localized=true
```

| Query Param | Type   | Required | Description                                              |
| ----------- | ------ | -------- | -------------------------------------------------------- |
| `localized` | string | No       | `true` to return localized string instead of full object |

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "category": {
      "id": "681a2f3e4b5c6d7e8f9a0c01",
      "slug": "dresses",
      "content": {
        "en": { "name": "Dresses" },
        "ar": { "name": "فساتين" }
      },
      "imageUrl": null,
      "parent": null,
      "level": 0,
      "isActive": true,
      "sortOrder": 1,
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T10:00:00.000Z",
      "children": [
        {
          "id": "681a2f3e4b5c6d7e8f9a0c10",
          "slug": "casual-dresses",
          "content": {
            "en": { "name": "Casual Dresses" },
            "ar": { "name": "فساتين كاجوال" }
          },
          "imageUrl": null,
          "isActive": true,
          "sortOrder": 1,
          "parentId": "681a2f3e4b5c6d7e8f9a0c01",
          "level": 1
        }
      ]
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Category not found"
}
```

---

#### Get Category by Slug

**Method:** `GET`
**Path:** `/api/v1/categories/slug/:slug`
**State:** `AVAILABLE`
**Auth:** None (public)

**Description:** Retrieve a category by its URL slug, including its active child categories.

**Request:**

```
GET /api/v1/categories/slug/dresses?localized=true
```

| Query Param | Type   | Required | Description                                              |
| ----------- | ------ | -------- | -------------------------------------------------------- |
| `localized` | string | No       | `true` to return localized string instead of full object |

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "category": {
      "id": "681a2f3e4b5c6d7e8f9a0c01",
      "slug": "dresses",
      "content": {
        "en": { "name": "Dresses" },
        "ar": { "name": "فساتين" }
      },
      "imageUrl": null,
      "parent": null,
      "level": 0,
      "isActive": true,
      "sortOrder": 1,
      "createdAt": "2026-04-21T10:00:00.000Z",
      "updatedAt": "2026-04-21T10:00:00.000Z",
      "children": [
        {
          "id": "681a2f3e4b5c6d7e8f9a0c10",
          "slug": "casual-dresses",
          "content": {
            "en": { "name": "Casual Dresses" },
            "ar": { "name": "فساتين كاجوال" }
          },
          "imageUrl": null,
          "isActive": true,
          "sortOrder": 1,
          "parentId": "681a2f3e4b5c6d7e8f9a0c01",
          "level": 1
        }
      ]
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Category not found"
}
```

---

#### Create Category

**Method:** `POST`
**Path:** `/api/v1/categories`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Create a new category. Only 2 levels of depth are allowed (root + sub-category).

**Request:**

```json
{
  "slug": "casual-dresses",
  "content": {
    "en": { "name": "Casual Dresses" },
    "ar": { "name": "فساتين كاجوال" }
  },
  "parentId": "681a2f3e4b5c6d7e8f9a0c01",
  "sortOrder": 2
}
```

| Field       | Type   | Required | Description                       |
| ----------- | ------ | -------- | --------------------------------- |
| `slug`      | string | Yes      | Unique URL slug                   |
| `content`   | object | Yes      | `{ en: { name }, ar: { name } }`  |
| `parentId`  | string | No       | Parent category ID (for sub-cats) |
| `sortOrder` | number | No       | Sort order (default: 0)           |

**Response — Success (201):**

```json
{
  "success": true,
  "message": "Category created",
  "data": {
    "category": {
      "id": "681a2f3e4b5c6d7e8f9a0c20",
      "slug": "casual-dresses",
      "content": {
        "en": { "name": "Casual Dresses" },
        "ar": { "name": "فساتين كاجوال" }
      },
      "imageUrl": null,
      "parent": "681a2f3e4b5c6d7e8f9a0c01",
      "level": 1,
      "isActive": true,
      "sortOrder": 2,
      "createdAt": "2026-04-21T12:00:00.000Z",
      "updatedAt": "2026-04-21T12:00:00.000Z"
    }
  }
}
```

**Response — Error (409):**

```json
{
  "success": false,
  "message": "Category with this slug already exists"
}
```

---

#### Update Category

**Method:** `PUT`
**Path:** `/api/v1/categories/:categoryId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Update an existing category. All fields are optional.

**Request:**

```json
{
  "slug": "evening-dresses",
  "content": {
    "en": { "name": "Evening Dresses" },
    "ar": { "name": "فساتين سهرة" }
  },
  "isActive": true,
  "sortOrder": 3
}
```

| Field       | Type    | Required | Description                      |
| ----------- | ------- | -------- | -------------------------------- |
| `slug`      | string  | No       | Unique URL slug                  |
| `content`   | object  | No       | `{ en: { name }, ar: { name } }` |
| `parentId`  | string  | No       | Parent category ID or `null`     |
| `isActive`  | boolean | No       | Active status                    |
| `sortOrder` | number  | No       | Sort order                       |

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Category updated",
  "data": {
    "category": {
      "id": "681a2f3e4b5c6d7e8f9a0c20",
      "slug": "evening-dresses",
      "content": {
        "en": { "name": "Evening Dresses" },
        "ar": { "name": "فساتين سهرة" }
      },
      "imageUrl": null,
      "parent": "681a2f3e4b5c6d7e8f9a0c01",
      "level": 1,
      "isActive": true,
      "sortOrder": 3,
      "createdAt": "2026-04-21T12:00:00.000Z",
      "updatedAt": "2026-04-21T14:00:00.000Z"
    }
  }
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Category not found"
}
```

---

#### Delete Category

**Method:** `DELETE`
**Path:** `/api/v1/categories/:categoryId`
**State:** `AVAILABLE`
**Auth:** `Admin`

**Description:** Delete a category. Cannot delete a category that has child categories.

**Request:**

```
DELETE /api/v1/categories/681a2f3e4b5c6d7e8f9a0c20
```

**Response — Success (200):**

```json
{
  "success": true,
  "message": "Category deleted"
}
```

**Response — Error (400):**

```json
{
  "success": false,
  "message": "Cannot delete category with children. Please delete children first."
}
```

**Response — Error (404):**

```json
{
  "success": false,
  "message": "Category not found"
}
```

---

## 5. Summary

### Endpoint Count by State

| State     | Count  | Description                                  |
| --------- | ------ | -------------------------------------------- |
| AVAILABLE | 57     | Fully implemented and functional             |
| PARTIAL   | 2      | Exists but missing search/sort/filter params |
| MISSING   | 22     | Needs design and implementation              |
| **Total** | **81** |                                              |

### Endpoints by Section

| Section                            | AVAILABLE | PARTIAL | MISSING | Total  |
| ---------------------------------- | --------- | ------- | ------- | ------ |
| **Authentication**                 | 5         | 0       | 1       | 6      |
| **Admin — Dashboard**              | 2         | 0       | 0       | 2      |
| **Admin — Brand Owners**           | 4         | 1       | 2       | 7      |
| **Admin — Users**                  | 0         | 0       | 2       | 2      |
| **Admin — Customers**              | 0         | 0       | 7       | 7      |
| **Admin — Orders**                 | 3         | 0       | 1       | 4      |
| **Admin — Returns & Issues**       | 4         | 0       | 2       | 6      |
| **Admin — Settings**               | 2         | 0       | 2       | 4      |
| **Edit Profile (shared)**          | 2         | 0       | 0       | 2      |
| **Vendor — Dashboard**             | 2         | 0       | 0       | 2      |
| **Vendor — Orders**                | 2         | 1       | 0       | 3      |
| **Vendor — Products**              | 9         | 0       | 1       | 10     |
| **Vendor — Store Profile**         | 6         | 0       | 3       | 9      |
| **Vendor — Reviews**               | 4         | 0       | 1       | 5      |
| **Vendor — Returns (shared refs)** | —         | —       | 1\*     | —      |
| **Shared — Uploads**               | 1         | 0       | 0       | 1      |
| **Shared — Addresses**             | 5         | 0       | 0       | 5      |
| **Shared — Categories**            | 6         | 0       | 0       | 6      |
| **Total**                          | **57**    | **2**   | **22**  | **81** |

> _Vendor Returns shares the same MISSING Update Issue Status endpoint with Admin Returns._

### Complete Endpoint Reference

| #   | Method | Path                                               | State     | Section                |
| --- | ------ | -------------------------------------------------- | --------- | ---------------------- |
| 1   | POST   | `/api/v1/auth/register`                            | AVAILABLE | Auth                   |
| 2   | POST   | `/api/v1/auth/login`                               | AVAILABLE | Auth                   |
| 3   | POST   | `/api/v1/auth/forget-password`                     | AVAILABLE | Auth                   |
| 4   | POST   | `/api/v1/auth/verify-otp`                          | MISSING   | Auth                   |
| 5   | POST   | `/api/v1/auth/reset-password`                      | AVAILABLE | Auth                   |
| 6   | POST   | `/api/v1/auth/change-password`                     | AVAILABLE | Auth                   |
| 7   | GET    | `/api/v1/admin/dashboard/stats`                    | AVAILABLE | Admin — Dashboard      |
| 8   | GET    | `/api/v1/admin/dashboard/sales-chart`              | AVAILABLE | Admin — Dashboard      |
| 9   | POST   | `/api/v1/admin/brand-owners`                       | AVAILABLE | Admin — Brand Owners   |
| 10  | GET    | `/api/v1/admin/brand-owners`                       | PARTIAL   | Admin — Brand Owners   |
| 11  | GET    | `/api/v1/admin/brand-owners/:brandOwnerId`         | AVAILABLE | Admin — Brand Owners   |
| 12  | PUT    | `/api/v1/admin/brand-owners/:brandOwnerId`         | AVAILABLE | Admin — Brand Owners   |
| 13  | DELETE | `/api/v1/admin/brand-owners/:brandOwnerId`         | AVAILABLE | Admin — Brand Owners   |
| 14  | GET    | `/api/v1/admin/brand-owners/:brandOwnerId/stats`   | MISSING   | Admin — Brand Owners   |
| 15  | GET    | `/api/v1/admin/brand-owners/:brandOwnerId/revenue` | MISSING   | Admin — Brand Owners   |
| 16  | GET    | `/api/v1/admin/users`                              | MISSING   | Admin — Users          |
| 17  | GET    | `/api/v1/admin/users/stats`                        | MISSING   | Admin — Users          |
| 18  | GET    | `/api/v1/admin/customers`                          | MISSING   | Admin — Customers      |
| 19  | GET    | `/api/v1/admin/customers/:customerId`              | MISSING   | Admin — Customers      |
| 20  | GET    | `/api/v1/admin/customers/:customerId/stats`        | MISSING   | Admin — Customers      |
| 21  | GET    | `/api/v1/admin/customers/:customerId/orders`       | MISSING   | Admin — Customers      |
| 22  | GET    | `/api/v1/admin/customers/:customerId/activity`     | MISSING   | Admin — Customers      |
| 23  | PUT    | `/api/v1/admin/customers/:customerId`              | MISSING   | Admin — Customers      |
| 24  | DELETE | `/api/v1/admin/customers/:customerId`              | MISSING   | Admin — Customers      |
| 25  | GET    | `/api/v1/admin/orders`                             | AVAILABLE | Admin — Orders         |
| 26  | GET    | `/api/v1/admin/orders/:orderId`                    | AVAILABLE | Admin — Orders         |
| 27  | PATCH  | `/api/v1/admin/orders/:orderId/status`             | AVAILABLE | Admin — Orders         |
| 28  | GET    | `/api/v1/admin/orders/stats`                       | MISSING   | Admin — Orders         |
| 29  | GET    | `/api/v1/admin/orders/issues`                      | MISSING   | Admin — Returns        |
| 30  | GET    | `/api/v1/orders/:orderId/issues`                   | AVAILABLE | Returns (shared)       |
| 31  | GET    | `/api/v1/orders/:orderId/issues/:issueId`          | AVAILABLE | Returns (shared)       |
| 32  | POST   | `/api/v1/orders/:orderId/issues`                   | AVAILABLE | Returns (shared)       |
| 33  | POST   | `/api/v1/orders/:orderId/cancel`                   | AVAILABLE | Returns (shared)       |
| 34  | PATCH  | `/api/v1/orders/:orderId/issues/:issueId/status`   | MISSING   | Returns (shared)       |
| 35  | GET    | `/api/v1/admin/settings`                           | AVAILABLE | Admin — Settings       |
| 36  | PATCH  | `/api/v1/admin/settings`                           | AVAILABLE | Admin — Settings       |
| 37  | PATCH  | `/api/v1/admin/settings/payment-methods`           | MISSING   | Admin — Settings       |
| 38  | PATCH  | `/api/v1/admin/settings/notifications`             | MISSING   | Admin — Settings       |
| 39  | GET    | `/api/v1/users/profile`                            | AVAILABLE | Profile (shared)       |
| 40  | PUT    | `/api/v1/users/profile`                            | AVAILABLE | Profile (shared)       |
| 41  | GET    | `/api/v1/vendor/dashboard/stats`                   | AVAILABLE | Vendor — Dashboard     |
| 42  | GET    | `/api/v1/vendor/dashboard/sales-chart`             | AVAILABLE | Vendor — Dashboard     |
| 43  | GET    | `/api/v1/brands/:brandId/orders`                   | PARTIAL   | Vendor — Orders        |
| 44  | GET    | `/api/v1/brands/:brandId/orders/:orderId`          | AVAILABLE | Vendor — Orders        |
| 45  | PATCH  | `/api/v1/brands/:brandId/orders/:orderId/status`   | AVAILABLE | Vendor — Orders        |
| 46  | GET    | `/api/v1/products`                                 | AVAILABLE | Vendor — Products      |
| 47  | GET    | `/api/v1/products/:productId`                      | AVAILABLE | Vendor — Products      |
| 48  | POST   | `/api/v1/products`                                 | AVAILABLE | Vendor — Products      |
| 49  | PUT    | `/api/v1/products/:productId`                      | AVAILABLE | Vendor — Products      |
| 50  | DELETE | `/api/v1/products/:productId`                      | AVAILABLE | Vendor — Products      |
| 51  | GET    | `/api/v1/products/:productId/variants`             | AVAILABLE | Vendor — Products      |
| 52  | POST   | `/api/v1/products/variants`                        | AVAILABLE | Vendor — Products      |
| 53  | PUT    | `/api/v1/products/variants`                        | AVAILABLE | Vendor — Products      |
| 54  | DELETE | `/api/v1/products/variants`                        | AVAILABLE | Vendor — Products      |
| 55  | GET    | `/api/v1/vendor/products/stats`                    | MISSING   | Vendor — Products      |
| 56  | GET    | `/api/v1/brands/me`                                | AVAILABLE | Vendor — Store Profile |
| 57  | PUT    | `/api/v1/brands/:brandId`                          | AVAILABLE | Vendor — Store Profile |
| 58  | POST   | `/api/v1/brands/:brandId/sections`                 | MISSING   | Vendor — Store Profile |
| 59  | PUT    | `/api/v1/brands/:brandId/sections/:sectionId`      | MISSING   | Vendor — Store Profile |
| 60  | DELETE | `/api/v1/brands/:brandId/sections/:sectionId`      | MISSING   | Vendor — Store Profile |
| 61  | GET    | `/api/v1/brands/:brandId/members`                  | AVAILABLE | Vendor — Store Profile |
| 62  | POST   | `/api/v1/brands/:brandId/members`                  | AVAILABLE | Vendor — Store Profile |
| 63  | GET    | `/api/v1/brands/:brandId/categories`               | AVAILABLE | Vendor — Store Profile |
| 64  | GET    | `/api/v1/brands/:brandId/products`                 | AVAILABLE | Vendor — Store Profile |
| 65  | GET    | `/api/v1/products/:productId/reviews`              | AVAILABLE | Vendor — Reviews       |
| 66  | POST   | `/api/v1/products/:productId/reviews`              | AVAILABLE | Vendor — Reviews       |
| 67  | PATCH  | `/api/v1/products/:productId/reviews/:reviewId`    | AVAILABLE | Vendor — Reviews       |
| 68  | DELETE | `/api/v1/products/:productId/reviews/:reviewId`    | AVAILABLE | Vendor — Reviews       |
| 69  | GET    | `/api/v1/brands/:brandId/reviews`                  | MISSING   | Vendor — Reviews       |
| 70  | POST   | `/api/v1/uploads/images`                           | AVAILABLE | Shared — Uploads       |
| 71  | GET    | `/api/v1/addresses`                                | AVAILABLE | Shared — Addresses     |
| 72  | GET    | `/api/v1/addresses/:addressId`                     | AVAILABLE | Shared — Addresses     |
| 73  | POST   | `/api/v1/addresses`                                | AVAILABLE | Shared — Addresses     |
| 74  | PUT    | `/api/v1/addresses/:addressId`                     | AVAILABLE | Shared — Addresses     |
| 75  | DELETE | `/api/v1/addresses/:addressId`                     | AVAILABLE | Shared — Addresses     |
| 76  | GET    | `/api/v1/categories`                               | AVAILABLE | Shared — Categories    |
| 77  | GET    | `/api/v1/categories/:categoryId`                   | AVAILABLE | Shared — Categories    |
| 78  | GET    | `/api/v1/categories/slug/:slug`                    | AVAILABLE | Shared — Categories    |
| 79  | POST   | `/api/v1/categories`                               | AVAILABLE | Shared — Categories    |
| 80  | PUT    | `/api/v1/categories/:categoryId`                   | AVAILABLE | Shared — Categories    |
| 81  | DELETE | `/api/v1/categories/:categoryId`                   | AVAILABLE | Shared — Categories    |
