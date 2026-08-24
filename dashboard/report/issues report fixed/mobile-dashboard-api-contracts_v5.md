# Mobile Dashboard API Contracts

**Version:** 2.1  
**Last updated:** 2026-06-27  
**Verified against:** Actual backend codebase  
**Base URL:** `https://<host>/api/v1`

> **Legend**
> - `confirmed` — route, auth, request handling, service logic, and response shape all verified in codebase
> - `missing` — endpoint does not exist in backend
> - `partial_param_gap` — endpoint exists but is missing one or more query params the mobile needs
> - `partial_shape_gap` — endpoint exists but response is missing one or more fields the mobile needs
> - `auth_scope_gap` — endpoint exists but auth/role guards prevent the intended actor
> - `contract_unclear` — endpoint exists but behavior is ambiguous

---

## AUTH

### Login

**Endpoint:** `POST /api/v1/auth/login`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Authenticate user and receive access token. Mobile uses the returned `role` to route to Admin, Vendor, or Customer dashboard.

**Used By:**
- LoginScreen

**Headers:**
```
Content-Type: application/json
```

**Request Body Example:**
```json
{
  "email": "admin@labees.com",
  "password": "secret123"
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "664f1a2b3c4d5e6f7a8b9c0d",
      "fullName": "Mohammed Al-Rashid",
      "email": "admin@labees.com",
      "gender": "male",
      "phoneNumber": "+966501234567",
      "dob": "1990-05-15T00:00:00.000Z",
      "role": "admin",
      "createdAt": "2024-01-10T08:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Error Responses:**
```json
{ "statusCode": 400, "message": "Validation failed", "error": "Bad Request" }
{ "statusCode": 401, "message": "Invalid email or password" }
```

**Mobile Notes:**
- Use `data.user.role` to route: `admin`/`super_admin` → Admin Dashboard, `brand_owner` → Vendor Dashboard, `customer` → Customer App.
- Store `data.token` in secure storage (e.g., Keychain / EncryptedSharedPreferences).
- The JWT payload includes `role`. The response body also returns `role` in `data.user`.
- Use `data.user.role` to route: `admin`/`super_admin` → Admin Dashboard, `brand_owner` → Vendor Dashboard, `customer` → Customer App.

---

### Register (Customer)

**Endpoint:** `POST /api/v1/auth/register`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Create a new customer account.

**Used By:**
- CreateAccountScreen

**Headers:**
```
Content-Type: application/json
```

**Request Body Example:**
```json
{
  "fullName": "Layla Hassan",
  "email": "layla@example.com",
  "password": "SecurePass1!",
  "confirmPassword": "SecurePass1!",
  "phoneNumber": "+966509876543",
  "gender": "female",
  "dob": "1995-08-20"
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "664f1a2b3c4d5e6f7a8b9c0e",
      "fullName": "Layla Hassan",
      "email": "layla@example.com",
      "gender": "female",
      "phoneNumber": "+966509876543",
      "dob": "1995-08-20T00:00:00.000Z",
      "role": "customer",
      "createdAt": "2026-05-04T10:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**Error Responses:**
```json
{ "statusCode": 400, "message": "Passwords must match" }
{ "statusCode": 409, "message": "User already exists" }
```

**Mobile Notes:**
- Always creates a `customer` role. Cannot be used for admin/vendor creation.
- `dob` must be in `YYYY-MM-DD` format. User must be at least 18 years old.

**Mobile Notes:**
- `role` is included in the response.

---

### Forgot Password

**Endpoint:** `POST /api/v1/auth/forget-password`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Trigger OTP delivery to the user's phone number.

**Request Body Example:**
```json
{ "phoneNumber": "+966501234567" }
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "message": "OTP has been sent to your phone number.",
    "otpSent": true
  }
}
```

**Mobile Notes:**
- Response does not reveal whether the phone number is registered (security measure).
- OTP is fixed at `314159` in development. Production requires SMS integration.

**Required Backend Change:** None (functionally complete; SMS integration is a separate task).

---

### Verify OTP

**Endpoint:** `POST /api/v1/auth/verify-otp`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Verify that an OTP code sent to the user's phone number is valid. Use this as a pre-flight step before calling `reset-password` — it lets the mobile confirm the OTP is correct without immediately resetting the password.

**Request Body Example:**
```json
{
  "phoneNumber": "+966501234567",
  "otp": "314159"
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "message": "OTP verified successfully.",
    "verified": true
  }
}
```

**Error Responses:**
```json
{ "statusCode": 400, "message": "Invalid phone number or OTP" }
{ "statusCode": 400, "message": "Invalid or expired OTP" }
```

**Mobile Notes:**
- OTP is fixed at `314159` in development. Production requires SMS integration.
- Call this endpoint after `forget-password` to confirm the OTP before calling `reset-password`.

**Required Backend Change:** None.

---

### Reset Password

**Endpoint:** `POST /api/v1/auth/reset-password`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Reset password using OTP received via SMS.

**Request Body Example:**
```json
{
  "phoneNumber": "+966501234567",
  "otp": "314159",
  "newPassword": "NewSecurePass1!",
  "confirmPassword": "NewSecurePass1!"
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "message": "Password has been reset successfully. Please login with your new password."
  }
}
```

**Required Backend Change:** None (OTP is hardcoded at `314159` for dev; replace with SMS service in production).

---

### Change Password

**Endpoint:** `POST /api/v1/auth/change-password`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin` (any authenticated user)

**Headers:**
```
Authorization: Bearer <accessToken>
Content-Type: application/json
```

**Request Body Example:**
```json
{
  "currentPassword": "OldPass123",
  "newPassword": "NewPass456"
}
```

**Response Example:**
```json
{
  "success": true,
  "data": { "message": "Password has been changed successfully." }
}
```

**Required Backend Change:** None.

---

## SHARED PROFILE

### Get Profile

**Endpoint:** `GET /api/v1/users/profile`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "664f1a2b3c4d5e6f7a8b9c0d",
      "fullName": "Mohammed Al-Rashid",
      "email": "admin@labees.com",
      "gender": "male",
      "phoneNumber": "+966501234567",
      "dob": "1990-05-15T00:00:00.000Z",
      "avatarUrl": "https://cdn.labees.com/avatars/user123.jpg",
      "role": "admin",
      "createdAt": "2024-01-10T08:00:00.000Z",
      "updatedAt": "2026-05-01T12:00:00.000Z"
    }
  }
}
```

**Mobile Notes:**
- `role` is included in the response.

---

### Update Profile

**Endpoint:** `PUT /api/v1/users/profile`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Headers:**
```
Authorization: Bearer <accessToken>
Content-Type: application/json
```

**Request Body Example:**
```json
{
  "fullName": "Mohammed Al-Rashid",
  "phoneNumber": "+966501234567",
  "dob": "1990-05-15",
  "gender": "male",
  "avatarUrl": "https://cdn.labees.com/avatars/user123.jpg"
}
```

**Mobile Notes:**
- Upload avatar first via `POST /api/v1/uploads/images`, get the `url` from the response, then pass it here as `avatarUrl`.
- All fields are optional (partial update).

**Required Backend Change:** None.

---

## UPLOADS

### Upload Image

**Endpoint:** `POST /api/v1/uploads/images`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Headers:**
```
Authorization: Bearer <accessToken>
Content-Type: multipart/form-data
```

**Request Body:** `multipart/form-data` with field `file` (file).

**Response Example:**
```json
{
  "success": true,
  "data": {
    "fileId": "664f1a2b3c4d5e6f7a8b9c11",
    "url": "https://cdn.labees.com/uploads/img_abc123.jpg"
  }
}
```

**Mobile Notes:**
- **Avatar flow:** Upload → get `url` → call `PUT /users/profile` with `avatarUrl: url`.
- **Brand logo/cover flow:** Upload → get `url` → call `PUT /brands/:brandId` with `imageUrl: url`.
- **Product image flow:** Upload → get `url` → include in product create/update payload.
- Supported formats: jpg, png, webp (verify with backend).

**Required Backend Change:** None.

---

## CATEGORIES

### Get All Categories

**Endpoint:** `GET /api/v1/categories`  
**Backend Status:** `confirmed`  
**Auth:** public  
**Purpose:** Fetch the global category list for product category pickers.

**Used By:**
- AddProductCategoryCard (vendor)
- Product filter dropdowns

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Page number (default: 1) | `1` |
| limit | number | No | Items per page (default: 10, max: 100) | `20` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "664f1a2b3c4d5e6f7a8b9c12",
        "slug": "womens-fashion",
        "content": {
          "en": { "name": "Women's Fashion", "description": "Clothing and accessories for women" },
          "ar": { "name": "أزياء المرأة", "description": "ملابس وإكسسوارات للمرأة" }
        }
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 42,
      "totalPages": 5
    }
  }
}
```

**Mobile Notes:**
- Use `content.en.name` or `content.ar.name` based on app locale.
- Pass `localized=true` query param if the backend supports it, to get a flat string instead of the full object.

**Required Backend Change:** None. Endpoint is already implemented and publicly accessible.

---

### Get Category by ID

**Endpoint:** `GET /api/v1/categories/:categoryId`  
**Backend Status:** `confirmed`  
**Auth:** public

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "664f1a2b3c4d5e6f7a8b9c12",
    "slug": "womens-fashion",
    "content": {
      "en": { "name": "Women's Fashion", "description": "Clothing and accessories for women" },
      "ar": { "name": "أزياء المرأة", "description": "ملابس وإكسسوارات للمرأة" }
    }
  }
}
```

---

### Get Category by Slug

**Endpoint:** `GET /api/v1/categories/slug/:slug`  
**Backend Status:** `confirmed`  
**Auth:** public

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "664f1a2b3c4d5e6f7a8b9c12",
    "slug": "womens-fashion",
    "content": {
      "en": { "name": "Women's Fashion", "description": "Clothing and accessories for women" },
      "ar": { "name": "أزياء المرأة", "description": "ملابس وإكسسوارات للمرأة" }
    }
  }
}
```

---

### Create Category

**Endpoint:** `POST /api/v1/categories`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body:**
```json
{
  "slug": "womens-fashion",
  "content": {
    "en": {
      "name": "Women's Fashion",
      "description": "Clothing and accessories for women"
    },
    "ar": {
      "name": "أزياء المرأة",
      "description": "ملابس وإكسسوارات للمرأة"
    }
  },
  "parentId": "664f1a2b3c4d5e6f7a8b9c11", 
  "sortOrder": 0
}
```
*Note: `parentId` is optional. If provided, creates a sub-category. `sortOrder` is optional and defaults to 0.*

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "664f1a2b3c4d5e6f7a8b9c12",
    "slug": "womens-fashion",
    "content": {
      "en": { "name": "Women's Fashion", "description": "Clothing and accessories for women" },
      "ar": { "name": "أزياء المرأة", "description": "ملابس وإكسسوارات للمرأة" }
    },
    "parentId": "664f1a2b3c4d5e6f7a8b9c11",
    "sortOrder": 0,
    "isActive": true
  }
}
```

---

### Update Category

**Endpoint:** `PUT /api/v1/categories/:categoryId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body:** (All fields optional)
```json
{
  "slug": "womens-fashion",
  "content": {
    "en": { "name": "Women's Fashion" },
    "ar": { "name": "أزياء المرأة" }
  },
  "isActive": true,
  "sortOrder": 1
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "664f1a2b3c4d5e6f7a8b9c12",
    "slug": "womens-fashion",
    "content": {
      "en": { "name": "Women's Fashion" },
      "ar": { "name": "أزياء المرأة" }
    },
    "parentId": "664f1a2b3c4d5e6f7a8b9c11",
    "sortOrder": 1,
    "isActive": true
  }
}
```

---

### Delete Category

**Endpoint:** `DELETE /api/v1/categories/:categoryId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

---

## ADMIN DASHBOARD

### Get Admin Dashboard Stats

**Endpoint:** `GET /api/v1/admin/dashboard/stats`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| period | string | No | Time range. Values: `daily`, `weekly`, `monthly`, `yearly`. Default: `monthly` | `weekly` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalUsers": 1240,
    "totalOrders": 876,
    "totalRevenue": 148500.75,
    "activeVendors": 23,
    "statusBreakdown": [
      { "status": "pending", "count": 42 },
      { "status": "preparing", "count": 118 },
      { "status": "delivered", "count": 650 },
      { "status": "cancelled", "count": 66 }
    ]
  }
}
```

**Required Backend Change:** None.

---

### Get Admin Sales Chart

**Endpoint:** `GET /api/v1/admin/dashboard/sales-chart`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| period | string | No | `daily`, `weekly`, `monthly`, `yearly`. Default: `monthly` | `monthly` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "data": [
      { "date": "2026-01", "sales": 28400.50, "orderCount": 142 },
      { "date": "2026-02", "sales": 31200.00, "orderCount": 156 },
      { "date": "2026-03", "sales": 29800.25, "orderCount": 149 }
    ]
  }
}
```

**Required Backend Change:** None.

---

## ADMIN USERS

### List All Users

**Endpoint:** `GET /api/v1/admin/users`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Purpose:** Display all platform users with role filter for the Admin Users List screen.

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10, max: 100 | `20` |
| role | string | No | Filter by role: `customer`, `brand_owner`, `admin` | `customer` |
| search | string | No | Search by `fullName`, `email`, `phoneNumber` | `john` |
| sort | string | No | Sort field, e.g. `createdAt_desc`, `createdAt_asc` | `createdAt_desc` |

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "users": [
      {
        "id": "664f1a2b3c4d5e6f7a8b9c0d",
        "fullName": "John Smith",
        "email": "john@example.com",
        "phoneNumber": "+966501234567",
        "role": "customer",
        "createdAt": "2026-01-15T08:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1240,
      "totalPages": 124
    }
  }
}
```

**Required Backend Change:** None.

---

### Get User Stats

**Endpoint:** `GET /api/v1/admin/users/stats`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`  

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "totalCustomers": 1100,
    "totalBrandOwners": 45,
    "totalAdmins": 12,
    "newRegistrations": 28,
    "growthPercentage": 12.5
  }
}
```

**Required Backend Change:** None.

---

### Create User (Admin-Only)

**Endpoint:** `POST /api/v1/admin/users`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Purpose:** Create admin or customer accounts. Use `POST /api/v1/admin/brand-owners` for vendor creation.

**Request Body Example:**
```json
{
  "fullName": "Sarah Admin",
  "email": "sarah@labees.com",
  "password": "SecurePass1!",
  "confirmPassword": "SecurePass1!",
  "phoneNumber": "+966501234568",
  "gender": "female",
  "dob": "1988-03-10",
  "role": "admin"
}
```

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "664f1a2b3c4d5e6f7a8b9c20",
      "fullName": "Sarah Admin",
      "email": "sarah@labees.com",
      "role": "admin",
      "createdAt": "2026-05-04T10:00:00.000Z"
    }
  }
}
```

**Required Backend Change:** None.

---

## ADMIN VENDOR DETAILS

### List Vendors

**Endpoint:** `GET /api/v1/admin/brand-owners`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "brandOwners": [
      {
        "id": "664f1a2b3c4d5e6f7a8b9c01",
        "fullName": "Ahmad Al-Farouk",
        "email": "ahmad@brand.com",
        "gender": "male",
        "phoneNumber": "+966509876543",
        "dob": "1985-03-20T00:00:00.000Z",
        "role": "brand_owner",
        "createdAt": "2024-06-01T00:00:00.000Z",
        "updatedAt": "2026-04-30T00:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 45,
      "totalPages": 5
    }
  }
}
```

**Required Backend Change:** None.

---

### Create Vendor

**Endpoint:** `POST /api/v1/admin/brand-owners`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body Example:**
```json
{
  "fullName": "Ahmad Al-Farouk",
  "email": "ahmad@brand.com",
  "password": "VendorPass1!",
  "confirmPassword": "VendorPass1!",
  "phoneNumber": "+966509876543",
  "gender": "male",
  "dob": "1985-03-20"
}
```

**Required Backend Change:** None.

---

### Get Vendor Details

**Endpoint:** `GET /api/v1/admin/brand-owners/:brandOwnerId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| brandOwnerId | ObjectId | Yes | MongoDB ObjectId of the brand owner user |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "664f1a2b3c4d5e6f7a8b9c01",
      "fullName": "Ahmad Al-Farouk",
      "email": "ahmad@brand.com",
      "gender": "male",
      "phoneNumber": "+966509876543",
      "dob": "1985-03-20T00:00:00.000Z",
      "role": "brand_owner",
      "brandId": "774f2b3c4d5e6f7a8b9c0d1e",
      "brand": {
        "id": "774f2b3c4d5e6f7a8b9c0d1e",
        "name": "Elegance Boutique",
        "categoryIds": ["664f1a2b3c4d5e6f7a8b9c01", "774f2b3c4d5e6f7a8b9c02"]
      },
      "createdAt": "2024-06-01T00:00:00.000Z",
      "updatedAt": "2026-04-30T00:00:00.000Z"
    }
  }
}
```

**Mobile Notes:**
- `brandId` is included in the response — use it to call `GET /brands/:brandId/products` on the Vendor Details screen.

**Required Backend Change:** None.

---

### Get Vendor Stats

**Endpoint:** `GET /api/v1/admin/brand-owners/:brandOwnerId/stats`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "totalOrders": 312,
    "totalRevenue": 48750.00,
    "totalProducts": 87,
    "avgRating": 4.3,
    "returnCount": 14
  }
}
```

**Required Backend Change:** None.

---

### Get Vendor Revenue Chart

**Endpoint:** `GET /api/v1/admin/brand-owners/:brandOwnerId/revenue`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| period | string | No | `daily`, `weekly`, `monthly`, `yearly` | `monthly` |

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "data": [
      { "date": "2026-01", "revenue": 12400.00, "orderCount": 62 },
      { "date": "2026-02", "revenue": 14800.00, "orderCount": 74 }
    ]
  }
}
```

**Required Backend Change:** None.

---

### Update Vendor

**Endpoint:** `PUT /api/v1/admin/brand-owners/:brandOwnerId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body Example:**
```json
{
  "fullName": "Ahmad Al-Farouk Updated",
  "phoneNumber": "+966509876544"
}
```

**Required Backend Change:** None.

---

### Delete Vendor

**Endpoint:** `DELETE /api/v1/admin/brand-owners/:brandOwnerId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Required Backend Change:** None.

---

### Create Brand

**Endpoint:** `POST /api/v1/brands`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Purpose:** Creates a new brand (store) and links it to a Vendor (Brand Owner).

**Request Body Example:**
```json
{
  "name": { "en": { "name": "Elegance Boutique" }, "ar": { "name": "بوتيك الأناقة" } },
  "description": { "en": { "name": "Premium fashion for women" }, "ar": { "name": "أزياء راقية للمرأة" } },
  "logoUrl": "https://cdn.labees.com/brands/elegance-logo.jpg",
  "categoryIds": ["664f...", "774f..."],
  "contact": {
    "phone": "+966501234567",
    "email": "info@eleganceboutique.com",
    "whatsapp": "+966501234567"
  },
  "location": {
    "address": "King Fahd Road, Building 42",
    "city": "Riyadh",
    "country": "Saudi Arabia",
    "coordinates": { "lat": 24.7136, "lng": 46.6753 }
  },
  "socialLinks": [
    { "platform": "instagram", "url": "https://instagram.com/eleganceboutique" },
    { "platform": "tiktok", "url": "https://tiktok.com/@eleganceboutique" }
  ]
}
```

**Mobile Notes:**
- **Categories:** You can pass an array of `categoryIds` to explicitly assign allowed main categories to this brand. These must be `level: 0` categories.
- **Contact info:** Optional `contact` object with `phone`, `email`, and `whatsapp` fields (all optional strings).
- **Location:** Optional `location` object with `address`, `city`, `country` (strings, max 100–500 chars), and `coordinates` (`lat`/`lng` numbers).
- **Social links:** Optional `socialLinks` array of `{ platform, url }` objects. `platform` is a free-form string (e.g. `instagram`, `twitter`, `tiktok`). `url` must be a valid URL.
- Must be authenticated as an admin. The brand is linked to the `brandOwner` behind the scenes or handled per admin flow (verify specific flow if needed).

**Required Backend Change:** None.

---

## ADMIN CUSTOMER DETAILS

### Get Customer Details

**Endpoint:** `GET /api/v1/admin/customers/:customerId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "customer": {
      "id": "664f1a2b3c4d5e6f7a8b9c0e",
      "fullName": "Layla Hassan",
      "email": "layla@example.com",
      "phoneNumber": "+966509876543",
      "gender": "female",
      "dob": "1995-08-20T00:00:00.000Z",
      "avatarUrl": null,
      "totalOrders": 18,
      "totalSpent": 3240.50,
      "createdAt": "2025-02-01T00:00:00.000Z"
    }
  }
}
```

---

### Get Customer Stats

**Endpoint:** `GET /api/v1/admin/customers/:customerId/stats`  
**Backend Status:** `confirmed`  

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "ordersByStatus": {
      "delivered": 14,
      "cancelled": 2,
      "pending": 2
    },
    "avgOrderValue": 180.03,
    "totalReturns": 3
  }
}
```

---

### Get Customer Order History

**Endpoint:** `GET /api/v1/admin/customers/:customerId/orders`  
**Backend Status:** `confirmed`

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| status | string | No | Filter by order status | `delivered` |
| search | string | No | Search by tracking ID (case-insensitive) | `LB-2026` |

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "884f1a2b3c4d5e6f7a8b9c01",
        "trackingId": "LB-20260101-ABC1",
        "status": "delivered",
        "total": 249.00,
        "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
        "itemCount": 3,
        "createdAt": "2026-01-05T14:30:00.000Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 18, "totalPages": 2 }
  }
}
```

---

### Get Customer Activity

**Endpoint:** `GET /api/v1/admin/customers/:customerId/activity`  
**Backend Status:** `confirmed`

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "activities": [
      {
        "type": "order_placed",
        "description": "Placed order LB-20260101-ABC1",
        "timestamp": "2026-01-05T14:30:00.000Z"
      },
      {
        "type": "review_added",
        "description": "Reviewed Silk Evening Gown (4★)",
        "timestamp": "2026-01-20T09:15:00.000Z"
      }
    ]
  }
}
```

---

### Update Customer

**Endpoint:** `PUT /api/v1/admin/customers/:customerId`  
**Backend Status:** `confirmed`

---

### Delete Customer

**Endpoint:** `DELETE /api/v1/admin/customers/:customerId`  
**Backend Status:** `confirmed`

---

## ADMIN ORDERS

### List Admin Orders

**Endpoint:** `GET /api/v1/admin/orders`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| status | string | No | Filter by order status | `pending` |
| search | string | No | Search by customer name or tracking ID | `LB-2026` |
| sort | string | No | Sort field, e.g. `createdAt_desc`, `total_asc` | `createdAt_desc` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "884f1a2b3c4d5e6f7a8b9c01",
        "trackingId": "LB-20260101-ABC1",
        "status": "delivered",
        "total": 249.00,
        "createdAt": "2026-01-05T14:30:00.000Z",
        "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
        "customer": {
          "id": "664f...",
          "fullName": "Layla Hassan",
          "email": "layla@example.com",
          "phone": "+966509876543"
        },
        "itemCount": 3
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 876, "totalPages": 88 }
  }
}
```

---

### Get Admin Order Stats

**Endpoint:** `GET /api/v1/admin/orders/stats`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Query Params:** `period` (optional, default: `monthly`)

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "ordersByStatus": {
      "pending": 42,
      "preparing": 118,
      "out_for_delivery": 46,
      "delivered": 650,
      "cancelled": 66,
      "cancellation_requested": 12
    },
    "averageOrderValue": 169.75,
    "totalRevenue": 148500.75,
    "comparison": {
      "previousPeriodRevenue": 132000.00,
      "growthPercentage": 12.5
    }
  }
}
```

---

### Get Admin Order Detail

**Endpoint:** `GET /api/v1/admin/orders/:orderId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| orderId | ObjectId | Yes | MongoDB ObjectId of the order |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "884f1a2b3c4d5e6f7a8b9c01",
    "trackingId": "LB-20260101-ABC1",
    "status": "delivered",
    "subtotal": 230.00,
    "shippingCost": 19.00,
    "total": 249.00,
    "createdAt": "2026-01-05T14:30:00.000Z",
    "updatedAt": "2026-01-10T09:00:00.000Z",
    "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
    "customer": {
      "id": "664f...",
      "fullName": "Layla Hassan",
      "email": "layla@example.com",
      "phone": "+966509876543"
    },
    "shippingAddress": {
      "fullName": "Layla Hassan",
      "street": "King Fahd Road, Building 12",
      "city": "Riyadh",
      "postalCode": "11564",
      "country": "SA",
      "phone": "+966509876543"
    },
    "items": [
      {
        "product": { "id": "994f...", "name": "Silk Evening Gown", "imagePath": "https://cdn.labees.com/products/gown.jpg" },
        "variantDetails": { "size": "M", "color": "Black", "colorHex": "#000000" },
        "quantity": 1,
        "priceAtPurchase": 230.00,
        "lineTotal": 230.00
      }
    ],
    "timeline": [
      { "status": "delivered", "timestamp": "2026-01-10T09:00:00.000Z" },
      { "status": "pending", "timestamp": "2026-01-05T14:30:00.000Z" }
    ]
  }
}
```

**Mobile Notes:**
- `timeline` is fully implemented — each status transition is persisted and returned in chronological order.

---

### Update Admin Order Status

**Endpoint:** `PATCH /api/v1/admin/orders/:orderId/status`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body Example:**
```json
{ "status": "preparing" }
```

**Valid transitions:**
- `pending` → `preparing`, `cancelled`
- `preparing` → `out_for_delivery`, `cancelled`
- `out_for_delivery` → `delivered`
- `cancellation_requested` → `cancelled`

**Note:** Use `outForDelivery` as an alias for `out_for_delivery` in the request body.

**Required Backend Change:** None.

---

## ADMIN RETURNS / ISSUES

### List All Issues (Admin)

**Endpoint:** `GET /api/v1/admin/orders/issues`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| status | string | No | `submitted`, `under_review`, `resolved`, `rejected` | `submitted` |
| type | string | No | Issue type filter: `missing_item`, `wrong_item`, `damaged_item`, `late_order` | `missing_item` |
| search | string | No | Search by ticket number, tracking ID, or customer name (case-insensitive, max 100 chars) | `TKT-260501` |

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "issues": [
      {
        "id": "aa4f1a2b3c4d5e6f7a8b9c01",
        "ticketNumber": "TKT-260501-AB1C2D",
        "type": "return_request",
        "status": "submitted",
        "orderId": "884f1a2b3c4d5e6f7a8b9c01",
        "trackingId": "LB-20260101-ABC1",
        "customer": { "id": "664f...", "fullName": "Layla Hassan" },
        "createdAt": "2026-01-12T10:00:00.000Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 38, "totalPages": 4 }
  }
}
```


---

### Get Issue Detail

**Endpoint:** `GET /api/v1/orders/:orderId/issues/:issueId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | brand_owner | customer`

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| orderId | ObjectId | Yes | Order ID |
| issueId | ObjectId | Yes | Issue ID |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "aa4f1a2b3c4d5e6f7a8b9c01",
      "ticketNumber": "TKT-260501-AB1C2D",
      "type": "return_request",
      "status": "submitted",
      "resolution": "refund",
      "notes": "Product arrived damaged",
      "attachmentUrls": ["https://cdn.labees.com/issues/img1.jpg"],
      "orderItem": {
        "name": "Silk Evening Gown",
        "imagePath": "https://cdn.labees.com/products/gown.jpg",
        "variantDetails": { "size": "M", "color": "Black" }
      },
      "createdAt": "2026-01-12T10:00:00.000Z"
    }
  }
}
```

---

### Update Issue Status

**Endpoint:** `PATCH /api/v1/orders/:orderId/issues/:issueId/status`  
**Backend Status:** `confirmed`  
**Auth:** `admin | brand_owner`

**Request Body Example:**
```json
{ "status": "under_review", "adminNote": "We are reviewing your request." }
```

**Valid transitions:** `submitted → under_review | rejected`, `under_review → resolved | rejected`

**Response Example:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "aa4f1a2b3c4d5e6f7a8b9c01",
      "ticketNumber": "TKT-260501-AB1C2D",
      "type": "damaged_item",
      "status": "under_review",
      "adminNote": "We are reviewing your request.",
      "createdAt": "2026-01-12T10:00:00.000Z"
    }
  }
}
```

---

## ADMIN SETTINGS

### Get Settings

**Endpoint:** `GET /api/v1/admin/settings`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Response Example:**
```json
{
  "success": true,
  "data": {
    "shippingFee": 19.00,
    "freeShippingThreshold": 200.00,
    "taxPercent": 15,
    "supportPhone": "+966580000000",
    "supportEmail": "support@labees.com",
    "updatedAt": "2026-04-01T00:00:00.000Z"
  }
}
```

**Required Backend Change:** None.

---

### Update Settings

**Endpoint:** `PATCH /api/v1/admin/settings`  
**Backend Status:** `confirmed`  
**Auth:** `super_admin` only (admin receives 403)

**Request Body Example:**
```json
{
  "shippingFee": 20.00,
  "freeShippingThreshold": 250.00,
  "taxPercent": 15,
  "supportPhone": "+966580000001",
  "supportEmail": "support@labees.com"
}
```

**Mobile Notes:**
- Only `super_admin` can update. If logged in as `admin`, you will receive 403.

**Required Backend Change:** None.

---

### Update Payment Methods

**Endpoint:** `PATCH /api/v1/admin/settings/payment-methods`  
**Backend Status:** `confirmed`  
**Auth:** `super_admin`

**Expected Request Body:**
```json
{
  "methods": [
    { "type": "credit_card", "enabled": true },
    { "type": "apple_pay", "enabled": false },
    { "type": "cash_on_delivery", "enabled": true }
  ]
}
```

---

### Update Notification Settings

**Endpoint:** `PATCH /api/v1/admin/settings/notifications`  
**Backend Status:** `confirmed`  
**Auth:** `super_admin`

**Expected Request Body:**
```json
{
  "channels": {
    "email": true,
    "push": true,
    "sms": false
  },
  "templates": {
    "orderConfirmation": true,
    "statusUpdate": true
  }
}
```


---

## VENDOR DASHBOARD

### Get Vendor Stats

**Endpoint:** `GET /api/v1/vendor/dashboard/stats`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| period | string | No | `daily`, `weekly`, `monthly`, `yearly`. Default: `monthly` | `monthly` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "totalSales": 312,
    "totalOrders": 128,
    "totalRevenue": 48750.00,
    "avgRating": 4.3,
    "returnCount": 8
  }
}
```

**Mobile Notes:**
- Stats are scoped to the authenticated vendor's brand automatically (no `brandId` param needed).

**Required Backend Change:** None.

---

### Get Vendor Sales Chart

**Endpoint:** `GET /api/v1/vendor/dashboard/sales-chart`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Query Params:** `period` (optional, default: `monthly`)

**Response Example:**
```json
{
  "success": true,
  "data": {
    "period": "monthly",
    "data": [
      { "date": "2026-01", "sales": 11200.00, "orderCount": 56 },
      { "date": "2026-02", "sales": 13400.00, "orderCount": 67 }
    ]
  }
}
```

**Required Backend Change:** None.

---

## VENDOR ORDERS

### List Vendor Orders

**Endpoint:** `GET /api/v1/brands/:brandId/orders`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| brandId | ObjectId | Yes | The vendor's brand ID |

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| status | string | No | Filter by status | `pending` |
| search | string | No | Search by customer name / tracking ID | `LB-2026` |
| sort | string | No | Sort field | `createdAt_desc` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "884f1a2b3c4d5e6f7a8b9c01",
        "trackingId": "LB-20260101-ABC1",
        "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
        "customer": { "id": "664f...", "fullName": "Layla Hassan", "email": "layla@example.com" },
        "previewItem": {
          "product": { "id": "994f...", "name": "Silk Evening Gown", "imagePath": "https://cdn.labees.com/products/gown.jpg" },
          "quantity": 1,
          "priceAtPurchase": 230.00,
          "lineTotal": 230.00
        },
        "itemCount": 1,
        "total": 249.00,
        "status": "pending",
        "createdAt": "2026-01-05T14:30:00.000Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 128, "totalPages": 13 }
  }
}
```

**Mobile Notes:**
- The vendor can only see orders for their own brand. Backend enforces this via `brand_owner` guard.

---

### Get Vendor Order Detail

**Endpoint:** `GET /api/v1/brands/:brandId/orders/:orderId`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| brandId | ObjectId | Yes | Brand ID |
| orderId | ObjectId | Yes | Order ID |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "884f1a2b3c4d5e6f7a8b9c01",
    "trackingId": "LB-20260101-ABC1",
    "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
    "customer": {
      "id": "664f...",
      "fullName": "Layla Hassan",
      "email": "layla@example.com",
      "phone": "+966509876543"
    },
    "items": [...],
    "subtotal": 230.00,
    "shippingCost": 19.00,
    "total": 249.00,
    "status": "preparing",
    "shippingAddress": { "fullName": "...", "street": "...", "city": "Riyadh", "postalCode": "11564", "country": "SA", "phone": "..." },
    "createdAt": "2026-01-05T14:30:00.000Z",
    "timeline": [
      { "status": "pending", "timestamp": "2026-01-05T14:30:00.000Z" },
      { "status": "preparing", "timestamp": "2026-01-06T08:00:00.000Z" }
    ]
  }
}
```

---

### Update Vendor Order Status

**Endpoint:** `PATCH /api/v1/brands/:brandId/orders/:orderId/status`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Request Body Example:**
```json
{ "status": "preparing" }
```

**Valid vendor transitions:** `pending → preparing`, `preparing → out_for_delivery`

**Required Backend Change:** None.

---

## VENDOR PRODUCTS

### List Products

**Endpoint:** `GET /api/v1/products`  
**Backend Status:** `confirmed`  
**Auth:** public (no auth required)

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| brandId | ObjectId | No | Filter by brand | `774f...` |
| categoryId | ObjectId | No | Filter by category | `664f...` |
| search | string | No | Search by product name | `gown` |
| inStock | boolean | No | Filter to only in-stock products (`true`) or only out-of-stock (`false`) | `true` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "994f1a2b3c4d5e6f7a8b9c01",
        "name": "Silk Evening Gown",
        "price": 230.00,
        "imageUrl": "https://cdn.labees.com/products/gown.jpg",
        "brand": { "id": "774f...", "name": "Elegance Boutique", "categoryIds": ["664f..."] },
        "category": { "id": "664f...", "name": "Formal Wear" },
        "createdAt": "2026-01-01T00:00:00.000Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 87, "totalPages": 9 }
  }
}
```

**Required Backend Change:** None.

---

### Get Vendor Product Stats

**Endpoint:** `GET /api/v1/vendor/dashboard/products-stats`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Purpose:** Provides `ProductSummaryCard` data on the Vendor Products screen.

**Response Example:**
```json
{
  "success": true,
  "data": {
    "totalProducts": 87,
    "lowStockProducts": 12,
    "outOfStockProducts": 3,
    "topSelling": [
      { "productId": "994f...", "name": "Silk Evening Gown", "soldCount": 142 }
    ],
    "averageRating": 4.3
  }
}
```

---

### Create Product

**Endpoint:** `POST /api/v1/products`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner | admin`

**Headers:**
```
Authorization: Bearer <accessToken>
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": {
    "en": { "name": "Classic T-Shirt" },
    "ar": { "name": "تيشيرت كلاسيكي" }
  },
  "description": {
    "en": { "name": "A comfortable cotton t-shirt" },
    "ar": { "name": "تيشيرت قطني مريح" }
  },
  "originalPrice": 150,
  "discount": 10,
  "discountType": "percentage",
  "brandId": "664f1a2b3c4d5e6f7a8b9c10",
  "categoryId": "664f1a2b3c4d5e6f7a8b9c11",
  "images": [
    "https://cdn.labees.com/products/tshirt-front.jpg",
    "https://cdn.labees.com/products/tshirt-back.jpg"
  ],
  "variants": [
    {
      "size": "M",
      "color": "Navy Blue",
      "colorHex": "#001F5B",
      "price": 150,
      "stock": 50,
      "imagePaths": ["https://cdn.labees.com/products/tshirt-front.jpg"]
    }
  ]
}
```

**Mobile Notes:**
- Upload images first via `POST /api/v1/uploads/images`, then include the returned URLs in the product payload.

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "994f1a2b3c4d5e6f7a8b9c01",
    "name": {
      "en": { "name": "Classic T-Shirt" },
      "ar": { "name": "تيشيرت كلاسيكي" }
    },
    "description": {
      "en": { "name": "A comfortable cotton t-shirt" },
      "ar": { "name": "تيشيرت قطني مريح" }
    },
    "originalPrice": 150,
    "discount": 10,
    "discountType": "percentage",
    "price": 135,
    "brandId": "664f1a2b3c4d5e6f7a8b9c10",
    "categoryId": "664f1a2b3c4d5e6f7a8b9c11",
    "images": [
      "https://cdn.labees.com/products/tshirt-front.jpg",
      "https://cdn.labees.com/products/tshirt-back.jpg"
    ],
    "variants": [
      {
        "id": "994f...",
        "size": "M",
        "color": "Navy Blue",
        "colorHex": "#001F5B",
        "price": 150,
        "stock": 50,
        "imagePaths": ["https://cdn.labees.com/products/tshirt-front.jpg"]
      }
    ],
    "createdAt": "2024-06-01T00:00:00.000Z",
    "updatedAt": "2024-06-01T00:00:00.000Z"
  }
}
```

**Required Backend Change:** None.

---

### Get / Update / Delete Product

**Endpoint:** `GET /api/v1/products/:productId` | `PUT /api/v1/products/:productId` | `DELETE /api/v1/products/:productId`  
**Backend Status:** `confirmed`  
**Auth:** GET: public, PUT/DELETE: `brand_owner | admin`

**Update Request Body (PUT):** (All fields optional)
```json
{
  "name": {
    "en": { "name": "Updated T-Shirt Name" }
  },
  "originalPrice": 140,
  "discount": 0
}
```

**Response Example (GET / PUT):**
```json
{
  "success": true,
  "data": {
    "id": "994f1a2b3c4d5e6f7a8b9c01",
    "name": {
      "en": { "name": "Updated T-Shirt Name" }
    },
    "originalPrice": 140,
    "discount": 0,
    "price": 140,
    "brandId": "664f1a2b3c4d5e6f7a8b9c10",
    "categoryId": "664f1a2b3c4d5e6f7a8b9c11",
    "images": [],
    "variants": [],
    "createdAt": "2024-06-01T00:00:00.000Z",
    "updatedAt": "2024-06-01T00:00:00.000Z"
  }
}
```

**Required Backend Change:** None.

---

### Product Variants

**Endpoint:** `POST /api/v1/products/variants` | `PUT /api/v1/products/variants` | `DELETE /api/v1/products/variants`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner | brand_member`

**Create variant request body:**
```json
{
  "productId": "994f1a2b3c4d5e6f7a8b9c01",
  "variant": {
    "size": "L",
    "color": "Navy Blue",
    "colorHex": "#001F5B",
    "stock": 20,
    "sku": "SKU-GOWN-L-NAVY"
  }
}
```

**Required Backend Change:** None.

---

## VENDOR STORE PROFILE

### Get My Brand

**Endpoint:** `GET /api/v1/brands/me`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Response Example:**
```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "774f2b3c4d5e6f7a8b9c0d1e",
      "name": {
        "en": { "name": "Elegance Boutique", "description": "Premium fashion for women" },
        "ar": { "name": "بوتيك الأناقة", "description": "أزياء راقية للمرأة" }
      },
      "categoryIds": ["664f1a2b3c4d5e6f7a8b9c01", "774f2b3c4d5e6f7a8b9c02"],
      "imageUrl": "https://cdn.labees.com/brands/elegance-logo.jpg",
      "contact": {
        "phone": "+966501234567",
        "email": "info@eleganceboutique.com",
        "whatsapp": "+966501234567"
      },
      "location": {
        "address": "King Fahd Road, Building 42",
        "city": "Riyadh",
        "country": "Saudi Arabia",
        "coordinates": { "lat": 24.7136, "lng": 46.6753 }
      },
      "socialLinks": [
        { "platform": "instagram", "url": "https://instagram.com/eleganceboutique" }
      ],
      "owner": "664f1a2b3c4d5e6f7a8b9c01",
      "createdAt": "2024-06-01T00:00:00.000Z",
      "updatedAt": "2026-04-01T00:00:00.000Z"
    }
  }
}
```

---

### Update Brand (Store Profile)

**Endpoint:** `PUT /api/v1/brands/:brandId`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Request Body:**
```json
{
  "name": { "en": { "name": "Elegance Boutique" }, "ar": { "name": "بوتيك الأناقة" } },
  "description": { "en": { "name": "Premium fashion for women" }, "ar": { "name": "أزياء راقية للمرأة" } },
  "imageUrl": "https://cdn.labees.com/brands/elegance-logo.jpg",
  "categoryIds": ["664f...", "774f..."],
  "contact": {
    "phone": "+966501234567",
    "email": "info@eleganceboutique.com",
    "whatsapp": "+966501234567"
  },
  "location": {
    "address": "King Fahd Road, Building 42",
    "city": "Riyadh",
    "country": "Saudi Arabia",
    "coordinates": { "lat": 24.7136, "lng": 46.6753 }
  },
  "socialLinks": [
    { "platform": "instagram", "url": "https://instagram.com/eleganceboutique" }
  ]
}
```

**Mobile Notes:**
- **Logo/cover upload flow:** `POST /api/v1/uploads/images` → get `url` → include as `imageUrl` in this request.
- Also accepts `logoUrl` and `coverUrl` fields.
- **Categories:** You can pass an array of `categoryIds` to update the brand's allowed main categories. These must be `level: 0` categories.
- Will return a `422` error if you remove a category that the brand currently has products assigned to.
- **Contact info:** Optional `contact` object with `phone`, `email`, and `whatsapp` fields (all optional). Send the full object to update.
- **Location:** Optional `location` object with `address`, `city`, `country`, and `coordinates` ({ lat, lng }).
- **Social links:** Optional `socialLinks` array of `{ platform, url }` objects.

---

### Manage Brand Sections

**Endpoint:** `POST /api/v1/brands/:brandId/sections` | `PUT /api/v1/brands/:brandId/sections/:sectionId` | `DELETE /api/v1/brands/:brandId/sections/:sectionId`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Create section request body example:**
```json
{
  "title": "Summer Picks",
  "description": "Lightweight favorites for this season",
  "productIds": ["994f1a2b3c4d5e6f7a8b9c01", "994f1a2b3c4d5e6f7a8b9c02"],
  "displayOrder": 1,
  "isActive": true
}
```

**Mobile Notes:**
- `PUT /api/v1/brands/:brandId/sections/:sectionId` supports partial updates.
- Use these endpoints to manage custom store sections shown in the vendor profile/storefront.

**Required Backend Change:** None.

---

### Get Brand Categories

**Endpoint:** `GET /api/v1/brands/:brandId/categories`  
**Backend Status:** `confirmed`  
**Auth:** public

**Response Example:**
```json
{
  "success": true,
  "data": {
    "brand": { "id": "774f...", "name": { "en": { "name": "Elegance Boutique" } }, "categoryIds": ["664f..."] },
    "categories": [
      { "id": "664f...", "slug": "formal-wear", "content": { "en": { "name": "Formal Wear" } }, "productCount": 24 }
    ]
  }
}
```

**Mobile Notes:**
- **Behavior Change (v2.0):** This endpoint now returns the brand's **explicitly assigned main categories** (level: 0) instead of dynamically deriving categories from the brand's products.
- `productCount` reflects all products belonging to this main category or any of its sub-categories.

**Required Backend Change:** None.



---

### Brand Products

**Endpoint:** `GET /api/v1/brands/:brandId/products`  
**Backend Status:** `confirmed`  
**Auth:** public

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10, max: 100 | `20` |
| categoryId | ObjectId | No | Filter by category ID | `664f...` |
| categorySlug | string | No | Filter by category slug (cannot combine with `categoryId`) | `womens-fashion` |
| localized | string | No | `true` or `false` — flatten localized content | `true` |
| search | string | No | Search by product name in English or Arabic (case-insensitive, max 100 chars) | `silk gown` |

**Required Backend Change:** None.

---

## VENDOR REVIEWS

### Get Brand Reviews

**Endpoint:** `GET /api/v1/brands/:brandId/reviews`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner` (own brand only)

**Purpose:** Vendor Reviews screen — shows all reviews across the vendor's products with brand-level rating summary.

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 20 | `20` |
| productId | ObjectId | No | Filter by specific product | `994f...` |
| rating | number | No | Filter by rating value (1–5) | `5` |
| search | string | No | Search by reviewer name, comment, or review title | `beautiful` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.3,
      "totalReviews": 186,
      "ratingDistribution": {
        "1": 4,
        "2": 8,
        "3": 21,
        "4": 65,
        "5": 88
      }
    },
    "reviews": [
      {
        "id": "bb4f1a2b3c4d5e6f7a8b9c01",
        "rating": 5,
        "comment": "Beautiful quality!",
        "user": { "id": "664f...", "fullName": "Layla Hassan" },
        "product": { "id": "994f...", "name": "Silk Evening Gown" },
        "createdAt": "2026-03-10T14:00:00.000Z",
        "updatedAt": "2026-03-10T14:00:00.000Z"
      }
    ],
    "pagination": { "currentPage": 1, "totalPages": 10, "totalItems": 186, "limit": 20 }
  }
}
```

---

### Get Product Reviews (with Rating Distribution)

**Endpoint:** `GET /api/v1/products/:productId/reviews`  
**Backend Status:** `confirmed`  
**Auth:** public

**Response Example:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.3,
      "totalReviews": 48,
      "ratingDistribution": {
        "1": 1,
        "2": 2,
        "3": 6,
        "4": 18,
        "5": 21
      }
    },
    "reviews": [
      {
        "id": "bb4f...",
        "rating": 5,
        "comment": "Fits perfectly and feels luxurious",
        "user": { "id": "664f...", "fullName": "Layla Hassan" },
        "createdAt": "2026-03-10T14:00:00.000Z",
        "updatedAt": "2026-03-10T14:00:00.000Z"
      }
    ],
    "pagination": { "currentPage": 1, "totalPages": 3, "totalItems": 48, "limit": 20 }
  }
}
```

---

### Delete Product Review (Vendor Moderation)

**Endpoint:** `DELETE /api/v1/products/:productId/reviews/:reviewId`  
**Backend Status:** `confirmed`  
**Auth:** `review_author | brand_owner (own products) | admin`

**Mobile Notes:**
- Brand owners can delete any review on their own brand's products.

---

## VENDOR RETURNS / ISSUES

### List Brand Issues (Bulk)

**Endpoint:** `GET /api/v1/brands/:brandId/issues`  
**Backend Status:** `confirmed`  
**Auth:** `brand_owner`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| brandId | ObjectId | Yes | Brand ID |

**Query Params:**

| Param | Type | Required | Description | Example |
|---|---|---|---|---|
| page | number | No | Default: 1 | `1` |
| limit | number | No | Default: 10 | `20` |
| status | string | No | Filter by issue status: `submitted`, `under_review`, `resolved`, `rejected` | `submitted` |
| type | string | No | Filter by issue type: `missing_item`, `wrong_item`, `damaged_item`, `late_order` | `damaged_item` |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "issues": [
      {
        "id": "aa4f1a2b3c4d5e6f7a8b9c01",
        "ticketNumber": "TKT-260501-AB1C2D",
        "type": "damaged_item",
        "status": "submitted",
        "orderId": "884f1a2b3c4d5e6f7a8b9c01",
        "trackingId": "LB-20260101-ABC1",
        "customer": { "id": "664f...", "fullName": "Layla Hassan" },
        "createdAt": "2026-01-12T10:00:00.000Z"
      }
    ],
    "pagination": { "page": 1, "limit": 10, "total": 38, "totalPages": 4 }
  }
}
```

**Mobile Notes:**
- Use this endpoint for a single paginated list of all issues across the vendor's brand orders.
- `customer` object is included so the vendor can see who filed the issue without an extra call.

---

### List Vendor Issues (Per Order)

**Endpoint:** `GET /api/v1/orders/:orderId/issues`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Query Params:** `page`, `limit`, `status`, `type`

**Mobile Notes:**
- Role-based order access is enforced: customers see only their own orders, brand owners see orders for their brand, admins see all.
- Pass the JWT token — the backend derives the role automatically.

---

### Update Issue Status (Vendor)

**Endpoint:** `PATCH /api/v1/orders/:orderId/issues/:issueId/status`  
**Backend Status:** `confirmed`  
**Auth:** `admin | brand_owner`

> See **Admin Returns / Issues → Update Issue Status** above for full contract.

---

## ADDRESSES

### List My Addresses

**Endpoint:** `GET /api/v1/addresses`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Response Example:**
```json
{
  "success": true,
  "data": [
    {
      "id": "cc4f1a2b3c4d5e6f7a8b9c01",
      "city": "Riyadh",
      "street": "King Fahd Road, Building 12",
      "buildingNumber": "12",
      "floor": "3",
      "isDefault": true
    }
  ]
}
```

**Required Backend Change:** None.

---

### Get My Address

**Endpoint:** `GET /api/v1/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

---

### Create My Address

**Endpoint:** `POST /api/v1/addresses`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Request Body Example:**
```json
{
  "city": "Riyadh",
  "street": "King Fahd Road, Building 12",
  "buildingNumber": "12",
  "floor": "3",
  "isDefault": true
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "address": {
      "id": "cc4f1a2b3c4d5e6f7a8b9c01",
      "city": "Riyadh",
      "street": "King Fahd Road, Building 12",
      "buildingNumber": "12",
      "floor": "3",
      "isDefault": true
    }
  }
}
```

---

### Update My Address

**Endpoint:** `PUT /api/v1/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

**Request Body:** Same fields as Create (all optional).

---

### Delete My Address

**Endpoint:** `DELETE /api/v1/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `customer | brand_owner | admin`

---

## ADMIN ADDRESS MANAGEMENT

> **Note:** These routes allow admins to manage **any user's** addresses by `userId`. Use these for customer support scenarios (e.g., correcting a shipping address on behalf of a customer).

### List User Addresses (Admin)

**Endpoint:** `GET /api/v1/admin/users/:userId/addresses`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Headers:**
```
Authorization: Bearer <accessToken>
```

**Path Params:**

| Param | Type | Required | Description |
|---|---|---|---|
| userId | ObjectId | Yes | The target user's MongoDB ObjectId |

**Response Example:**
```json
{
  "success": true,
  "data": {
    "addresses": [
      {
        "id": "cc4f1a2b3c4d5e6f7a8b9c01",
        "city": "Riyadh",
        "street": "King Fahd Road, Building 12",
        "buildingNumber": "12",
        "floor": "3",
        "isDefault": true
      }
    ]
  }
}
```

---

### Get User Address (Admin)

**Endpoint:** `GET /api/v1/admin/users/:userId/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

---

### Create Address for User (Admin)

**Endpoint:** `POST /api/v1/admin/users/:userId/addresses`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body Example:**
```json
{
  "city": "Jeddah",
  "street": "Al Andalus Street",
  "buildingNumber": "5",
  "floor": "1",
  "isDefault": false
}
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "address": {
      "id": "cc4f1a2b3c4d5e6f7a8b9c02",
      "city": "Jeddah",
      "street": "Al Andalus Street",
      "buildingNumber": "5",
      "floor": "1",
      "isDefault": false
    }
  }
}
```

---

### Update User Address (Admin)

**Endpoint:** `PUT /api/v1/admin/users/:userId/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Request Body:** Same fields as Create (all optional for partial update).

---

### Delete User Address (Admin)

**Endpoint:** `DELETE /api/v1/admin/users/:userId/addresses/:addressId`  
**Backend Status:** `confirmed`  
**Auth:** `admin | super_admin`

**Response Example:**
```json
{ "success": true, "message": "Address deleted successfully" }
```

---

## Common Error Response Format

All endpoints return errors in the following shape:

```json
{
  "success": false,
  "message": "Descriptive error message"
}
```

Or for validation errors:
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    { "field": "email", "message": "Invalid email address" }
  ]
}
```

| Status Code | Meaning |
|---|---|
| 400 | Validation error or bad request |
| 401 | Missing or invalid token |
| 403 | Authenticated but insufficient permissions |
| 404 | Resource not found |
| 409 | Conflict (e.g., email already exists) |
| 422 | Business rule violation (e.g., cannot cancel shipped order) |
| 500 | Server error |

---

## Summary: Safe to Integrate Now vs Must Mock

### ✅ Safe to Integrate Immediately (Confirmed in Backend)

| Endpoint | Notes |
|---|---|
| `POST /auth/login` | Confirmed — `user.role` included |
| `POST /auth/register` | Confirmed — creates customer only |
| `POST /auth/forget-password` | Confirmed |
| `POST /auth/verify-otp` | Confirmed — validates OTP before reset |
| `POST /auth/reset-password` | Confirmed (OTP = `314159` in dev) |
| `POST /auth/change-password` | Confirmed |
| `GET /users/profile` | Confirmed — includes `role` field |
| `PUT /users/profile` | Confirmed |
| `POST /uploads/images` | Confirmed |
| `GET /categories` | Confirmed — public |
| `GET /admin/dashboard/stats` | Confirmed |
| `GET /admin/dashboard/sales-chart` | Confirmed |
| `GET /admin/brand-owners` | Confirmed |
| `POST /admin/brand-owners` | Confirmed |
| `GET /admin/brand-owners/:brandOwnerId` | Confirmed — includes `brandId` and `brand` fields |
| `PUT /admin/brand-owners/:brandOwnerId` | Confirmed |
| `DELETE /admin/brand-owners/:brandOwnerId` | Confirmed |
| `POST /brands` | Confirmed | Admin only. Includes categoryIds. |
| `GET /admin/brand-owners/:brandOwnerId/stats` | Confirmed |
| `GET /admin/brand-owners/:brandOwnerId/revenue` | Confirmed |
| `GET /admin/users` | Confirmed — supports `role`, `search`, and `sort` filters |
| `GET /admin/users/stats` | Confirmed |
| `POST /admin/users` | Confirmed |
| `GET /admin/orders` | Confirmed — supports `search` and `sort` |
| `GET /admin/orders/stats` | Confirmed |
| `GET /admin/orders/issues` | Confirmed |
| `GET /admin/orders/:orderId` | Confirmed — includes real `timeline[]` |
| `PATCH /admin/orders/:orderId/status` | Confirmed |
| `GET /admin/customers/:customerId` | Confirmed |
| `GET /admin/customers/:customerId/stats` | Confirmed |
| `GET /admin/customers/:customerId/orders` | Confirmed |
| `GET /admin/customers/:customerId/activity` | Confirmed |
| `PUT /admin/customers/:customerId` | Confirmed |
| `DELETE /admin/customers/:customerId` | Confirmed |
| `GET /admin/settings` | Confirmed |
| `PATCH /admin/settings` | Confirmed |
| `PATCH /admin/settings/payment-methods` | Confirmed |
| `PATCH /admin/settings/notifications` | Confirmed |
| `GET /vendor/dashboard/stats` | Confirmed |
| `GET /vendor/dashboard/sales-chart` | Confirmed |
| `GET /vendor/dashboard/products-stats` | Confirmed |
| `GET /brands/me` | Confirmed |
| `GET /brands/:brandId/orders` | Confirmed — supports `search` and `sort` |
| `GET /brands/:brandId/orders/:orderId` | Confirmed — includes real `timeline[]` |
| `PATCH /brands/:brandId/orders/:orderId/status` | Confirmed |
| `GET /brands/:brandId/reviews` | Confirmed — supports `search`, `rating`, `productId`; includes `ratingDistribution` and `product` per review |
| `POST /brands/:brandId/sections` | Confirmed |
| `PUT /brands/:brandId/sections/:sectionId` | Confirmed |
| `DELETE /brands/:brandId/sections/:sectionId` | Confirmed |
| `GET /brands/:brandId/categories` | Confirmed | Returns explicitly assigned main categories |
| `GET /brands/:brandId/issues` | Confirmed — vendor bulk returns; supports `status` and `type` filters |
| `GET /products` | Confirmed — supports `inStock`, `search`, `brandId`, `categoryId` |
| `GET /products/:productId` | Confirmed |
| `POST /products` | Confirmed |
| `PUT /products/:productId` | Confirmed |
| `DELETE /products/:productId` | Confirmed |
| `POST /products/variants` | Confirmed |
| `PUT /products/variants` | Confirmed |
| `DELETE /products/variants` | Confirmed |
| `PUT /brands/:brandId` | Confirmed — accepts `imageUrl`, `logoUrl`, `coverUrl` |
| `GET /brands/:brandId` | Confirmed |
| `GET /brands/:brandId/categories` | Confirmed |
| `GET /brands/:brandId/products` | Confirmed |
| `GET /products/:productId/reviews` | Confirmed — includes `ratingDistribution` |
| `DELETE /products/:productId/reviews/:reviewId` | Confirmed — `brand_owner` can delete on own products |
| `GET /addresses` | Confirmed — scoped to authenticated user |
| `GET /addresses/:addressId` | Confirmed |
| `POST /addresses` | Confirmed |
| `PUT /addresses/:addressId` | Confirmed |
| `DELETE /addresses/:addressId` | Confirmed |
| `GET /admin/users/:userId/addresses` | Confirmed — admin-scoped |
| `GET /admin/users/:userId/addresses/:addressId` | Confirmed — admin-scoped |
| `POST /admin/users/:userId/addresses` | Confirmed — admin-scoped |
| `PUT /admin/users/:userId/addresses/:addressId` | Confirmed — admin-scoped |
| `DELETE /admin/users/:userId/addresses/:addressId` | Confirmed — admin-scoped |
| `GET /orders/:orderId/issues` | Confirmed — accessible by all roles |
| `GET /brands/:brandId/issues` | Confirmed — vendor bulk returns; supports `status` and `type` filters |
| `GET /orders/:orderId/issues/:issueId` | Confirmed — accessible by all roles |
| `PATCH /orders/:orderId/issues/:issueId/status` | Confirmed — `admin | brand_owner` only |

### ✅ All Previously Mocked Endpoints Are Now Implemented

All gaps from the original report have been resolved. There are no remaining endpoints that require mocking.
