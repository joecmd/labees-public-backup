# Labees API - Postman Collection Structure Blueprint

> **Date:** 2026-01-17
> **Collection:** Labees-Gold-Standard.postman_collection.json
> **Total Endpoints:** 58

---

## Folder Hierarchy

```
📁 Labees API - Gold Standard
├── 📁 01. Auth (5 endpoints)
│   ├── [Auth] Register              POST   /api/v1/auth/register
│   ├── [Auth] Login                 POST   /api/v1/auth/login
│   ├── [Auth] Forget Password       POST   /api/v1/auth/forget-password
│   ├── [Auth] Reset Password        POST   /api/v1/auth/reset-password
│   └── [Auth] Change Password       POST   /api/v1/auth/change-password       🔒
│
├── 📁 02. Users (2 endpoints)
│   ├── [Users] Get Profile          GET    /api/v1/users/profile              🔒
│   └── [Users] Update Profile       PUT    /api/v1/users/profile              🔒
│
├── 📁 03. Admin (5 endpoints)
│   ├── [Admin] Create Brand Owner   POST   /api/v1/admin/brand-owners         🔒👑
│   ├── [Admin] Get All Brand Owners GET    /api/v1/admin/brand-owners         🔒👑
│   ├── [Admin] Get Brand Owner      GET    /api/v1/admin/brand-owners/:id     🔒👑
│   ├── [Admin] Update Brand Owner   PUT    /api/v1/admin/brand-owners/:id     🔒👑
│   └── [Admin] Delete Brand Owner   DELETE /api/v1/admin/brand-owners/:id     🔒👑
│
├── 📁 04. Categories (6 endpoints)
│   ├── [Categories] Get All         GET    /api/v1/categories
│   ├── [Categories] Get by ID       GET    /api/v1/categories/:categoryId
│   ├── [Categories] Get by Slug     GET    /api/v1/categories/slug/:slug
│   ├── [Categories] Create          POST   /api/v1/categories                 🔒👑
│   ├── [Categories] Update          PUT    /api/v1/categories/:categoryId     🔒👑
│   └── [Categories] Delete          DELETE /api/v1/categories/:categoryId     🔒👑
│
├── 📁 05. Products (11 endpoints)
│   ├── [Products] Get All           GET    /api/v1/products
│   ├── [Products] Get by ID         GET    /api/v1/products/:productId
│   ├── [Products] Get by Category   GET    /api/v1/products/category/:categoryId
│   ├── [Products] Get by Cat Slug   GET    /api/v1/products/category/slug/:slug
│   ├── [Products] Get Variants      GET    /api/v1/products/:productId/variants
│   ├── [Products] Create            POST   /api/v1/products                   🔒🏪
│   ├── [Products] Update            PUT    /api/v1/products/:productId        🔒🏪
│   ├── [Products] Delete            DELETE /api/v1/products/:productId        🔒🏪
│   ├── [Products] Add Variant       POST   /api/v1/products/variants          🔒🏪
│   ├── [Products] Update Variant    PUT    /api/v1/products/variants          🔒🏪
│   └── [Products] Delete Variant    DELETE /api/v1/products/variants          🔒🏪
│
├── 📁 06. Brands (16 endpoints)
│   ├── 📁 Public (4)
│   │   ├── [Brands] Get All         GET    /api/v1/brands
│   │   ├── [Brands] Get by ID       GET    /api/v1/brands/:brandId
│   │   ├── [Brands] Get Categories  GET    /api/v1/brands/:brandId/categories
│   │   └── [Brands] Get Products    GET    /api/v1/brands/:brandId/products
│   ├── 📁 Management (4)
│   │   ├── [Brands] Get My Brand    GET    /api/v1/brands/me                  🔒🏪
│   │   ├── [Brands] Create          POST   /api/v1/brands                     🔒🏪
│   │   ├── [Brands] Update          PUT    /api/v1/brands/:brandId            🔒🏪
│   │   └── [Brands] Delete          DELETE /api/v1/brands/:brandId            🔒🏪
│   ├── 📁 Members (5)
│   │   ├── [Brands] Add Member      POST   /api/v1/brands/:id/members         🔒🏪
│   │   ├── [Brands] Get Members     GET    /api/v1/brands/:id/members         🔒🏪
│   │   ├── [Brands] Get Member      GET    /api/v1/brands/:id/members/:mid    🔒🏪
│   │   ├── [Brands] Update Member   PUT    /api/v1/brands/:id/members/:mid    🔒🏪
│   │   └── [Brands] Remove Member   DELETE /api/v1/brands/:id/members/:mid    🔒🏪
│   └── 📁 Orders (Brand Admin) (3)
│       ├── [Brands] List Orders     GET    /api/v1/brands/:id/orders          🔒🏪
│       ├── [Brands] Get Order       GET    /api/v1/brands/:id/orders/:oid     🔒🏪
│       └── [Brands] Update Status   PATCH  /api/v1/brands/:id/orders/:oid/status 🔒🏪
│
├── 📁 07. Files (5 endpoints)
│   ├── [Files] Upload Single        POST   /api/v1/files/upload
│   ├── [Files] Upload Multiple      POST   /api/v1/files/upload-many
│   ├── [Files] Serve File           GET    /api/v1/files/serve/:filename
│   ├── [Files] Serve from Folder    GET    /api/v1/files/serve/:folder/:filename
│   └── [Files] Delete               DELETE /api/v1/files/:fileId
│
├── 📁 08. Search (1 endpoint)
│   └── [Search] Unified Search      GET    /api/v1/search
│
├── 📁 09. Cart (5 endpoints)
│   ├── [Cart] Get Cart              GET    /api/v1/cart                       🔒
│   ├── [Cart] Add Item              POST   /api/v1/cart/items                 🔒
│   ├── [Cart] Update Item Quantity  PATCH  /api/v1/cart/items/:itemId         🔒
│   ├── [Cart] Remove Item           DELETE /api/v1/cart/items/:itemId         🔒
│   └── [Cart] Clear                 DELETE /api/v1/cart                       🔒
│
├── 📁 10. Checkout (1 endpoint)
│   └── [Checkout] Process           POST   /api/v1/checkout                   🔒
│
└── 📁 11. Orders (2 endpoints)
    ├── [Orders] List My Orders      GET    /api/v1/orders                     🔒
    └── [Orders] Get Details         GET    /api/v1/orders/:orderId            🔒
```

---

## Legend

| Icon | Meaning |
|------|---------|
| 🔒 | Authentication Required |
| 👑 | Admin Only |
| 🏪 | Brand Owner/Member Only |

---

## Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `baseUrl` | API Base URL | `http://localhost:3032` |
| `accessToken` | JWT Token (auto-set on login) | `eyJ...` |
| `adminToken` | Admin JWT Token | `eyJ...` |
| `testUserEmail` | Test user email | `john@example.com` |
| `testUserPassword` | Test user password | `Password123!` |
| `userId` | Current user ID | ObjectId |
| `brandId` | Current brand ID | ObjectId |
| `categoryId` | Current category ID | ObjectId |
| `productId` | Current product ID | ObjectId |
| `orderId` | Current order ID | ObjectId |
| `cartItemId` | Current cart item ID | ObjectId |

---

## Naming Convention

All requests follow the format: `[Module] Action`

Examples:
- `[Auth] Login`
- `[Products] Get All`
- `[Brands] Update Order Status`

---

## Dead Endpoints Removed

The following endpoints from old collections were **NOT** found in the codebase and were removed:

- None identified (codebase was the source of truth)

---

## Files

- **Gold Standard:** `postman/collections/Labees-Gold-Standard.postman_collection.json`
- **Legacy (for reference):** 
  - `postman/collections/LabeesAPI.postman_collection.json`
  - `postman/collections/Labees API Complete Collection.postman_collection.json`
