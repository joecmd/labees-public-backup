# Mobile + Dashboard API Contract (Readable Handoff)

This document is generated from current backend code behavior in `src/**`.

Goal: make endpoint integration easy for Mobile and Dashboard teams by showing:

- what each endpoint does,
- auth requirement,
- request payload example,
- success response example.

---

## 1) Quick Conventions

- Base URL: `/api/v1`
- Auth header (protected endpoints): `Authorization: Bearer <token>`
- Locale: middleware sets `req.locale` (`en` or `ar`) from request language.
- IDs: Mongo ObjectId string (`24` hex chars).

### Common success envelopes

```json
{
  "success": true,
  "data": {}
}
```

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {}
}
```

```json
{
  "success": true,
  "message": "Operation completed"
}
```

### Common error envelopes

```json
{
  "success": false,
  "message": "Something failed"
}
```

```json
{
  "success": false,
  "error": "Something failed"
}
```

Validation errors can also come as:

```json
{
  "success": false,
  "error": {
    "type": "validation_error",
    "message": "The request contains invalid or missing data",
    "details": [
      {
        "field": "email",
        "message": "email must be a valid email address",
        "code": "invalid_string"
      }
    ]
  },
  "meta": {
    "timestamp": "2026-04-16T12:00:00.000Z",
    "total_errors": 1,
    "request_id": "unknown"
  }
}
```

or:

```json
{
  "status": "error",
  "message": "Parameter validation failed",
  "errors": [
    {
      "field": "productId",
      "message": "Invalid ObjectId format",
      "code": "invalid_string"
    }
  ]
}
```

---

## 2) Auth Endpoints

### POST `/api/v1/auth/register`

- Description: Register new customer account.
- Auth: Public.

Request example:

```json
{
  "fullName": "Ahmed Ali",
  "email": "ahmed@example.com",
  "password": "secret123",
  "confirmPassword": "secret123",
  "phoneNumber": "+201001112233",
  "gender": "male",
  "dob": "1995-05-20"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "67f1b8a89a0d27d1f8db0001",
      "fullName": "Ahmed Ali",
      "email": "ahmed@example.com",
      "gender": "male",
      "phoneNumber": "+201001112233",
      "dob": "1995-05-20T00:00:00.000Z",
      "createdAt": "2026-04-16T12:00:00.000Z"
    },
    "token": "jwt-token"
  }
}
```

### POST `/api/v1/auth/login`

- Description: Login and receive JWT.
- Auth: Public.

Request example:

```json
{
  "email": "ahmed@example.com",
  "password": "secret123"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "67f1b8a89a0d27d1f8db0001",
      "fullName": "Ahmed Ali",
      "email": "ahmed@example.com",
      "gender": "male",
      "phoneNumber": "+201001112233",
      "dob": "1995-05-20T00:00:00.000Z",
      "createdAt": "2026-04-16T12:00:00.000Z"
    },
    "token": "jwt-token"
  }
}
```

### POST `/api/v1/auth/forget-password`

- Description: Request OTP for password reset.
- Auth: Public.

Request example:

```json
{
  "phoneNumber": "+201001112233"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "message": "OTP has been sent to your phone number.",
    "otpSent": true
  }
}
```

### POST `/api/v1/auth/reset-password`

- Description: Reset password with OTP.
- Auth: Public.

Request example:

```json
{
  "phoneNumber": "+201001112233",
  "otp": "314159",
  "newPassword": "newSecret123",
  "confirmPassword": "newSecret123"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "message": "Password has been reset successfully. Please login with your new password."
  }
}
```

### POST `/api/v1/auth/change-password`

- Description: Change current logged-in user password.
- Auth: Bearer.

Request example:

```json
{
  "currentPassword": "secret123",
  "newPassword": "newSecret123"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "message": "Password has been changed successfully."
  }
}
```

---

## 3) User Profile + Social Endpoints

### GET `/api/v1/users/profile`

- Description: Get current user profile.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "67f1b8a89a0d27d1f8db0001",
      "fullName": "Ahmed Ali",
      "email": "ahmed@example.com",
      "gender": "male",
      "phoneNumber": "+201001112233",
      "dob": "1995-05-20T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/u/avatar.jpg",
      "createdAt": "2026-04-16T12:00:00.000Z",
      "updatedAt": "2026-04-16T12:30:00.000Z"
    }
  }
}
```

### PUT `/api/v1/users/profile`

### PATCH `/api/v1/users/profile`

- Description: Update profile fields.
- Auth: Bearer.

Request example:

```json
{
  "fullName": "Ahmed Mohamed Ali",
  "avatarUrl": "https://cdn.example.com/u/new-avatar.jpg"
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "User information updated successfully",
  "data": {
    "user": {
      "id": "67f1b8a89a0d27d1f8db0001",
      "fullName": "Ahmed Mohamed Ali",
      "email": "ahmed@example.com",
      "gender": "male",
      "phoneNumber": "+201001112233",
      "dob": "1995-05-20T00:00:00.000Z",
      "avatarUrl": "https://cdn.example.com/u/new-avatar.jpg",
      "createdAt": "2026-04-16T12:00:00.000Z",
      "updatedAt": "2026-04-16T13:00:00.000Z"
    }
  }
}
```

### GET `/api/v1/users/favorites/products?page=1&limit=20`

- Description: List favorite products.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "67f1b9f79a0d27d1f8db0101",
        "name": "Basic T-Shirt",
        "originalPrice": 220,
        "discount": 20,
        "discountType": "percentage",
        "currency": "EGP",
        "imagePaths": ["https://cdn.example.com/p/1.jpg"],
        "brand": {
          "id": "67f1ba6b9a0d27d1f8db0201",
          "name": "Labees Brand",
          "logoUrl": "https://cdn.example.com/b/logo.jpg"
        }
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

### POST `/api/v1/users/favorites/products`

- Description: Add product to favorites.
- Auth: Bearer.

Request example:

```json
{
  "productId": "67f1b9f79a0d27d1f8db0101"
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Product added to favorites."
}
```

### DELETE `/api/v1/users/favorites/products/:productId`

- Description: Remove product from favorites.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Product removed from favorites."
}
```

### GET `/api/v1/users/follows/brands?page=1&limit=20`

- Description: List followed brands.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brands": [
      {
        "id": "67f1ba6b9a0d27d1f8db0201",
        "name": "Labees Brand",
        "logoUrl": "https://cdn.example.com/b/logo.jpg",
        "coverImageUrl": "https://cdn.example.com/b/logo.jpg",
        "isFollowing": true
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

### POST `/api/v1/users/follows/brands`

- Description: Follow brand.
- Auth: Bearer.

Request example:

```json
{
  "brandId": "67f1ba6b9a0d27d1f8db0201"
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Brand followed successfully."
}
```

### DELETE `/api/v1/users/follows/brands/:brandId`

- Description: Unfollow brand.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Brand unfollowed successfully."
}
```

---

## 4) Categories Endpoints

### GET `/api/v1/categories?page=1&limit=10&localized=true`

- Description: List categories (paginated). If `separated=true`, returns main/sub groups without pagination.
- Auth: Public.

Success (`200`, default):

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "categories": [
      {
        "id": "67f1bc619a0d27d1f8db0301",
        "slug": "men-fashion",
        "content": "Men Fashion",
        "imageUrl": null,
        "parent": null,
        "level": 0,
        "isActive": true,
        "sortOrder": 0,
        "createdAt": "2026-04-16T10:00:00.000Z",
        "updatedAt": "2026-04-16T10:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "totalPages": 1
    }
  }
}
```

Success (`200`, separated):

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "mainCategories": [],
    "subCategories": []
  }
}
```

### GET `/api/v1/categories/:categoryId`

- Description: Get category details by id.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "message": "Operation completed",
  "data": {
    "category": {
      "id": "67f1bc619a0d27d1f8db0301",
      "slug": "men-fashion",
      "content": {
        "en": { "name": "Men Fashion", "description": "..." },
        "ar": { "name": "ملابس رجالي", "description": "..." }
      },
      "imageUrl": null,
      "parent": null,
      "level": 0,
      "isActive": true,
      "sortOrder": 0,
      "createdAt": "2026-04-16T10:00:00.000Z",
      "updatedAt": "2026-04-16T10:00:00.000Z",
      "children": []
    }
  }
}
```

### GET `/api/v1/categories/slug/:slug`

- Description: Get category details by slug.
- Auth: Public.
- Success shape: same as `GET /categories/:categoryId`.

### POST `/api/v1/categories`

- Description: Create category.
- Auth: Bearer + Admin only.

Request example:

```json
{
  "slug": "men-fashion",
  "content": {
    "en": { "name": "Men Fashion", "description": "English desc" },
    "ar": { "name": "ملابس رجالي", "description": "وصف عربي" }
  },
  "sortOrder": 0
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Category created successfully",
  "data": {
    "category": {
      "id": "67f1bc619a0d27d1f8db0301",
      "slug": "men-fashion"
    }
  }
}
```

### PUT `/api/v1/categories/:categoryId`

- Description: Update category.
- Auth: Bearer + Admin only.

Request example:

```json
{
  "isActive": true,
  "sortOrder": 2
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "Category updated successfully",
  "data": {
    "category": {
      "id": "67f1bc619a0d27d1f8db0301",
      "slug": "men-fashion"
    }
  }
}
```

### DELETE `/api/v1/categories/:categoryId`

- Description: Delete category.
- Auth: Bearer + Admin only.

Success (`200`):

```json
{
  "success": true,
  "message": "Category deleted successfully"
}
```

---

## 5) Products + Reviews Endpoints

### GET `/api/v1/products?page=1&limit=10&search=shirt`

- Description: List products with optional filters.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "67f1b9f79a0d27d1f8db0101",
        "name": "Basic T-Shirt",
        "description": "Comfort cotton",
        "originalPrice": 220,
        "discount": 20,
        "discountType": "percentage",
        "imagePaths": ["https://cdn.example.com/p/1.jpg"],
        "variants": [],
        "category": {
          "id": "67f1bc619a0d27d1f8db0301",
          "slug": "men-fashion",
          "content": "Men Fashion"
        },
        "brand": {
          "id": "67f1ba6b9a0d27d1f8db0201",
          "name": "Labees Brand"
        },
        "createdAt": "2026-04-16T11:00:00.000Z",
        "updatedAt": "2026-04-16T11:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "totalPages": 1
    }
  }
}
```

### GET `/api/v1/products/:productId`

- Description: Get single product details.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101",
      "name": "Basic T-Shirt"
    }
  }
}
```

### GET `/api/v1/products/category/:categoryId?page=1&limit=10&includeSubCategories=true`

### GET `/api/v1/products/category/slug/:categorySlug?page=1&limit=10&includeSubCategories=true`

- Description: List products for one category.
- Auth: Public.
- Success shape: same as `GET /products`.

### GET `/api/v1/products/:productId/variants`

- Description: Get product variants list.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "variants": [
      {
        "size": "M",
        "color": "Black",
        "colorHex": "#000000",
        "price": 220,
        "stock": 30,
        "imagePaths": ["https://cdn.example.com/p/v1.jpg"]
      }
    ]
  }
}
```

### POST `/api/v1/products`

- Description: Create product.
- Auth: Bearer + `brand_owner` or `admin`.

Request example (current validator format):

```json
{
  "name": "Basic T-Shirt",
  "description": "Comfort cotton",
  "originalPrice": 220,
  "discount": 20,
  "discountType": "percentage",
  "brandId": "67f1ba6b9a0d27d1f8db0201",
  "categoryId": "67f1bc619a0d27d1f8db0301",
  "images": ["https://cdn.example.com/p/1.jpg"]
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101",
      "name": "Basic T-Shirt"
    }
  }
}
```

### PUT `/api/v1/products/:productId`

- Description: Update product.
- Auth: Bearer + `brand_member` or `brand_owner`.

Request example:

```json
{
  "description": "Updated description"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101"
    }
  }
}
```

### DELETE `/api/v1/products/:productId`

- Description: Delete product.
- Auth: Bearer + `brand_owner` or `admin`.

Success (`200`):

```json
{
  "success": true,
  "message": "Product deleted successfully"
}
```

### POST `/api/v1/products/variants`

- Description: Add variant to product.
- Auth: Bearer + `brand_member` or `brand_owner`.

Request example:

```json
{
  "productId": "67f1b9f79a0d27d1f8db0101",
  "variant": {
    "size": "L",
    "color": "Blue",
    "colorHex": "#0000FF",
    "price": 250,
    "stock": 10,
    "imagePaths": ["https://cdn.example.com/p/v2.jpg"]
  }
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Variant added successfully",
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101"
    }
  }
}
```

### PUT `/api/v1/products/variants`

- Description: Update one variant by index.
- Auth: Bearer + `brand_member` or `brand_owner`.

Request example:

```json
{
  "productId": "67f1b9f79a0d27d1f8db0101",
  "variantIndex": 0,
  "variant": {
    "stock": 50
  }
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "Variant updated successfully",
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101"
    }
  }
}
```

### DELETE `/api/v1/products/variants`

- Description: Delete one variant by index.
- Auth: Bearer + `brand_member` or `brand_owner`.

Request example:

```json
{
  "productId": "67f1b9f79a0d27d1f8db0101",
  "variantIndex": 0
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "Variant deleted successfully",
  "data": {
    "product": {
      "id": "67f1b9f79a0d27d1f8db0101"
    }
  }
}
```

### GET `/api/v1/products/:productId/reviews?page=1&limit=20`

- Description: List product reviews + summary.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.5,
      "totalReviews": 12
    },
    "reviews": [
      {
        "id": "67f1be4e9a0d27d1f8db0401",
        "user": {
          "id": "67f1b8a89a0d27d1f8db0001",
          "fullName": "Ahmed Ali"
        },
        "rating": 5,
        "comment": "Great quality",
        "createdAt": "2026-04-16T12:00:00.000Z",
        "updatedAt": "2026-04-16T12:00:00.000Z"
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

### POST `/api/v1/products/:productId/reviews`

- Description: Add review (only after delivered order containing product).
- Auth: Bearer.

Request example:

```json
{
  "rating": 5,
  "comment": "Great quality"
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Review added successfully."
}
```

### PATCH `/api/v1/products/:productId/reviews/:reviewId`

- Description: Update own review.
- Auth: Bearer.

Request example:

```json
{
  "comment": "Updated review text"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "review": {
      "id": "67f1be4e9a0d27d1f8db0401",
      "rating": 5,
      "comment": "Updated review text"
    }
  }
}
```

### DELETE `/api/v1/products/:productId/reviews/:reviewId`

- Description: Delete own review.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Review deleted successfully."
}
```

---

## 6) Brands Endpoints

### GET `/api/v1/brands?page=1&limit=10&search=labees`

- Description: List brands.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brands": [
      {
        "id": "67f1ba6b9a0d27d1f8db0201",
        "name": "Labees Brand",
        "description": "Fashion brand",
        "imageUrl": "https://cdn.example.com/b/logo.jpg",
        "owner": "67f1b8a89a0d27d1f8db0001",
        "createdAt": "2026-04-16T10:30:00.000Z",
        "updatedAt": "2026-04-16T10:30:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "totalPages": 1
    }
  }
}
```

### GET `/api/v1/brands/:brandId`

- Description: Get brand by id.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "67f1ba6b9a0d27d1f8db0201",
      "name": "Labees Brand"
    }
  }
}
```

### GET `/api/v1/brands/:brandId/categories`

- Description: Get one brand + categories that contain its products.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "67f1ba6b9a0d27d1f8db0201",
      "name": "Labees Brand"
    },
    "categories": [
      {
        "id": "67f1bc619a0d27d1f8db0301",
        "slug": "men-fashion",
        "content": "Men Fashion",
        "productCount": 15
      }
    ]
  }
}
```

### GET `/api/v1/brands/:brandId/products?page=1&limit=10`

- Description: List products of one brand.
- Auth: Public.
- Success shape: same product list envelope with pagination.

### GET `/api/v1/brands/me`

- Description: Get my brand (brand owner).
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "67f1ba6b9a0d27d1f8db0201",
      "name": "Labees Brand"
    }
  }
}
```

### POST `/api/v1/brands`

- Description: Create brand.
- Auth: Bearer + `brand_owner`.

Request example:

```json
{
  "name": "Labees Brand",
  "description": "Fashion brand"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "67f1ba6b9a0d27d1f8db0201",
      "name": "Labees Brand"
    }
  }
}
```

### PUT `/api/v1/brands/:brandId`

- Description: Update owned brand.
- Auth: Bearer + `brand_owner`.

Request example:

```json
{
  "description": "Updated description"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "67f1ba6b9a0d27d1f8db0201"
    }
  }
}
```

### DELETE `/api/v1/brands/:brandId`

- Description: Delete owned brand.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "message": "Brand deleted successfully"
}
```

### POST `/api/v1/brands/:brandId/members`

- Description: Create brand member user.
- Auth: Bearer + `brand_owner`.

Request example:

```json
{
  "fullName": "Brand Member",
  "email": "member@example.com",
  "password": "secret123",
  "confirmPassword": "secret123",
  "phoneNumber": "+201009998887",
  "gender": "female",
  "dob": "1998-08-08"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "brandMember": {
      "id": "67f1bfe59a0d27d1f8db0501",
      "fullName": "Brand Member",
      "email": "member@example.com",
      "role": "brand_member"
    }
  }
}
```

### GET `/api/v1/brands/:brandId/members?page=1&limit=10`

- Description: List brand members.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandMembers": [],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 0,
      "totalPages": 0
    }
  }
}
```

### GET `/api/v1/brands/:brandId/members/:memberId`

- Description: Get one member.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandMember": {
      "id": "67f1bfe59a0d27d1f8db0501",
      "fullName": "Brand Member"
    }
  }
}
```

### PUT `/api/v1/brands/:brandId/members/:memberId`

- Description: Update one member.
- Auth: Bearer + `brand_owner`.

Request example:

```json
{
  "fullName": "Updated Brand Member"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandMember": {
      "id": "67f1bfe59a0d27d1f8db0501",
      "fullName": "Updated Brand Member"
    }
  }
}
```

### DELETE `/api/v1/brands/:brandId/members/:memberId`

- Description: Delete one member.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "message": "Brand member deleted successfully"
}
```

### GET `/api/v1/brands/:brandId/orders?page=1&limit=10&status=pending`

- Description: List orders for brand dashboard.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "67f1c0d59a0d27d1f8db0601",
        "trackingId": "ORD-260416-ABC123",
        "status": "pending"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "totalPages": 1
    }
  }
}
```

### GET `/api/v1/brands/:brandId/orders/:orderId`

- Description: Get brand-side order details.
- Auth: Bearer + `brand_owner`.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "id": "67f1c0d59a0d27d1f8db0601",
    "trackingId": "ORD-260416-ABC123",
    "status": "pending"
  }
}
```

### PATCH `/api/v1/brands/:brandId/orders/:orderId/status`

- Description: Update order status.
- Auth: Bearer + `brand_owner`.

Request example:

```json
{
  "status": "preparing"
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "Order status updated",
  "data": {
    "orderId": "67f1c0d59a0d27d1f8db0601",
    "previousStatus": "pending",
    "newStatus": "preparing"
  }
}
```

---

## 7) Search Endpoint

### GET `/api/v1/search?q=shirt&limit=10&localized=true`

- Description: Unified search across products, brands, categories.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "products": [],
    "brands": [],
    "categories": [],
    "meta": {
      "query": "shirt",
      "totalResults": 0,
      "timing": 12
    }
  }
}
```

---

## 8) Cart + Checkout + Orders + Payments

### GET `/api/v1/cart`

- Description: Get cart grouped by brand.
- Auth: Bearer.

Success (`200`, non-empty):

```json
{
  "success": true,
  "data": {
    "cartId": "67f1c1ce9a0d27d1f8db0701",
    "brandGroups": [
      {
        "brand": {
          "id": "67f1ba6b9a0d27d1f8db0201",
          "name": "Labees Brand"
        },
        "items": [
          {
            "id": "67f1c1ce9a0d27d1f8db0702",
            "quantity": 2,
            "unitPrice": 220,
            "lineTotal": 440,
            "priceChanged": false,
            "inStock": true,
            "availableStock": 30
          }
        ],
        "subtotal": 440,
        "itemCount": 2
      }
    ],
    "summary": {
      "totalBrands": 1,
      "totalItems": 2,
      "grandTotal": 440,
      "priceChangesDetected": false
    }
  }
}
```

### POST `/api/v1/cart/items`

- Description: Add product to cart.
- Auth: Bearer.

Request example:

```json
{
  "productId": "67f1b9f79a0d27d1f8db0101",
  "variantIndex": 0,
  "quantity": 2
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Item added to cart",
  "data": {
    "cartId": "67f1c1ce9a0d27d1f8db0701",
    "cartSummary": {
      "totalItems": 2,
      "grandTotal": 440
    }
  }
}
```

### PATCH `/api/v1/cart/items/:itemId`

- Description: Update cart item quantity.
- Auth: Bearer.

Request example:

```json
{
  "quantity": 3
}
```

Success (`200`):

```json
{
  "success": true,
  "message": "Cart item updated",
  "data": {
    "item": {
      "id": "67f1c1ce9a0d27d1f8db0702",
      "quantity": 3
    },
    "cartSummary": {
      "totalItems": 3,
      "grandTotal": 660
    }
  }
}
```

### DELETE `/api/v1/cart/items/:itemId`

- Description: Remove one cart item.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Item removed from cart",
  "data": {
    "cartSummary": {
      "totalItems": 1,
      "grandTotal": 220
    }
  }
}
```

### DELETE `/api/v1/cart`

- Description: Clear whole cart.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Cart cleared"
}
```

### POST `/api/v1/checkout`

- Description: Checkout one brand from cart.
- Auth: Bearer.

Request example:

```json
{
  "brandId": "67f1ba6b9a0d27d1f8db0201",
  "shippingAddress": {
    "fullName": "Ahmed Ali",
    "street": "12 Nile St",
    "city": "Cairo",
    "postalCode": "11511",
    "country": "EG",
    "phone": "+201001112233"
  },
  "acceptPriceChanges": false
}
```

Success (`201`):

```json
{
  "success": true,
  "message": "Order placed successfully",
  "data": {
    "order": {
      "id": "67f1c0d59a0d27d1f8db0601",
      "trackingId": "ORD-260416-ABC123",
      "status": "pending"
    },
    "cartUpdated": {
      "remainingItems": 0,
      "remainingBrands": 0
    }
  }
}
```

### GET `/api/v1/orders?page=1&limit=10&status=pending`

- Description: List current customer orders.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "67f1c0d59a0d27d1f8db0601",
        "trackingId": "ORD-260416-ABC123",
        "status": "pending",
        "total": 440
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "totalPages": 1
    }
  }
}
```

### GET `/api/v1/orders/:orderId`

- Description: Get order details for customer.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "id": "67f1c0d59a0d27d1f8db0601",
    "trackingId": "ORD-260416-ABC123",
    "status": "pending",
    "items": []
  }
}
```

### GET `/api/v1/orders/:orderId/issues?page=1&limit=20`

- Description: List issues for one order.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "issues": [],
    "pagination": {
      "currentPage": 1,
      "totalPages": 0,
      "totalItems": 0,
      "limit": 20
    }
  }
}
```

### GET `/api/v1/orders/:orderId/issues/:issueId`

- Description: Get single issue details.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "67f1c48f9a0d27d1f8db0901",
      "ticketNumber": "TKT-260416-AB12CD",
      "type": "missing_item",
      "status": "submitted"
    }
  }
}
```

### POST `/api/v1/orders/:orderId/issues`

- Description: Create new order issue.
- Auth: Bearer.

Request example:

```json
{
  "type": "damaged_item",
  "orderItemIndex": 0,
  "notes": "Item arrived damaged",
  "fileIds": ["67f1c73a9a0d27d1f8db1201"]
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "67f1c48f9a0d27d1f8db0901",
      "ticketNumber": "TKT-260416-AB12CD",
      "type": "damaged_item",
      "status": "submitted",
      "createdAt": "2026-04-16T14:00:00.000Z"
    }
  }
}
```

### POST `/api/v1/orders/:orderId/cancel`

- Description: Request order cancellation.
- Auth: Bearer.

Request example:

```json
{
  "reason": "changed_mind",
  "comments": "Please cancel"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "order": {
      "id": "67f1c0d59a0d27d1f8db0601",
      "status": "cancellation_requested",
      "message": "Your cancellation request has been submitted and is under review."
    }
  }
}
```

### GET `/api/v1/payments?page=1&limit=20`

- Description: List customer payments.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "payments": [
      {
        "id": "67f1c5b89a0d27d1f8db1001",
        "orderId": "67f1c0d59a0d27d1f8db0601",
        "customerId": "67f1b8a89a0d27d1f8db0001",
        "amount": 440,
        "currency": "EGP",
        "method": "cash_on_delivery",
        "status": "pending",
        "provider": "cod",
        "createdAt": "2026-04-16T14:05:00.000Z",
        "updatedAt": "2026-04-16T14:05:00.000Z"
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

### GET `/api/v1/payments/:paymentId`

- Description: Get one payment by id.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "payment": {
      "id": "67f1c5b89a0d27d1f8db1001",
      "status": "pending"
    }
  }
}
```

### GET `/api/v1/payments/order/:orderId`

- Description: Get payment by order id.
- Auth: Bearer.
- Success shape: same as `GET /payments/:paymentId`.

### POST `/api/v1/payments/intent`

- Description: Create payment intent.
- Auth: Bearer.

Request example:

```json
{
  "orderId": "67f1c0d59a0d27d1f8db0601",
  "method": "card"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "payment": {
      "id": "67f1c5b89a0d27d1f8db1001",
      "status": "processing",
      "method": "card"
    },
    "clientSecret": "pi_67f1c5b89a0d27d1f8db1001_secret_mock",
    "requiresAction": true
  }
}
```

### PATCH `/api/v1/payments/:paymentId/paid`

- Description: Mark payment as paid.
- Auth: Bearer.

Request example:

```json
{
  "providerTransactionId": "txn_123456",
  "paidAt": "2026-04-16T14:30:00.000Z"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "payment": {
      "id": "67f1c5b89a0d27d1f8db1001",
      "status": "paid",
      "providerTransactionId": "txn_123456"
    }
  }
}
```

### PATCH `/api/v1/payments/:paymentId/failed`

- Description: Mark payment as failed.
- Auth: Bearer.

Request example:

```json
{
  "reason": "Card declined"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "payment": {
      "id": "67f1c5b89a0d27d1f8db1001",
      "status": "failed",
      "failureReason": "Card declined"
    }
  }
}
```

---

## 9) Help + Notifications Endpoints

### GET `/api/v1/help/contact-info`

- Description: Get support contact channels.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "email": "support@labees.com",
    "phone": "+201000000000",
    "whatsapp": "+201000000000",
    "workingHours": "Sun-Thu 9:00 AM - 6:00 PM"
  }
}
```

### GET `/api/v1/help/tickets?page=1&limit=20`

- Description: List my help tickets.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "tickets": [
      {
        "id": "67f1c6489a0d27d1f8db1101",
        "ticketNumber": "CS-20260416-0001",
        "type": "delivery_issue",
        "priority": "medium",
        "status": "open",
        "subject": "Delivery is late",
        "createdAt": "2026-04-16T12:00:00.000Z",
        "updatedAt": "2026-04-16T12:00:00.000Z"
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

### GET `/api/v1/help/tickets/:ticketId`

- Description: Get ticket details + messages.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "id": "67f1c6489a0d27d1f8db1101",
    "ticketNumber": "CS-20260416-0001",
    "subject": "Delivery is late",
    "messages": [
      {
        "id": "67f1b8a89a0d27d1f8db0001",
        "senderType": "customer",
        "message": "Delivery is late",
        "timestamp": "2026-04-16T12:00:00.000Z",
        "attachmentUrls": []
      }
    ]
  }
}
```

### POST `/api/v1/help/tickets`

- Description: Create support ticket.
- Auth: Bearer.

Request example:

```json
{
  "type": "delivery_issue",
  "subject": "Delivery issue",
  "description": "My order has not arrived yet",
  "source": "mobile"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "ticketNumber": "CS-20260416-0001"
    }
  }
}
```

### POST `/api/v1/help/tickets/:ticketId/messages`

- Description: Add message to ticket.
- Auth: Bearer.

Request example:

```json
{
  "message": "Any update please?"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "message": "Message added successfully."
  }
}
```

### GET `/api/v1/notifications`

- Description: List notification sections.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "totalUnreadCount": 2,
    "sections": [
      {
        "type": "followed_brands",
        "label": "Followed Brands",
        "unreadCount": 1,
        "notifications": []
      },
      {
        "type": "system_updates",
        "label": "System Updates",
        "unreadCount": 1,
        "notifications": []
      }
    ]
  }
}
```

### GET `/api/v1/notifications/unread-count`

- Description: Get unread notifications count.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "count": 2
  }
}
```

### PATCH `/api/v1/notifications/read-all`

- Description: Mark all notifications as read.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "All notifications marked as read."
}
```

### PATCH `/api/v1/notifications/:notificationId/read`

- Description: Mark one notification as read.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Notification marked as read."
}
```

### GET `/api/v1/notifications/settings`

- Description: Get notification settings.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "settings": {
      "general": true,
      "orderUpdates": true,
      "newProductAlerts": true,
      "deliveryUpdates": false
    }
  }
}
```

### PATCH `/api/v1/notifications/settings`

- Description: Update notification settings.
- Auth: Bearer.

Request example:

```json
{
  "orderUpdates": false,
  "deliveryUpdates": true
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "settings": {
      "general": true,
      "orderUpdates": false,
      "newProductAlerts": true,
      "deliveryUpdates": true
    }
  }
}
```

---

## 10) Banners + Addresses Endpoints

### GET `/api/v1/banners`

- Description: Get active banners for app home.
- Auth: Public.

Success (`200`):

```json
{
  "success": true,
  "data": [
    {
      "id": "67f1c7f49a0d27d1f8db1301",
      "imageUrl": "https://cdn.example.com/banner.jpg",
      "action": {
        "type": "product",
        "entityId": "67f1b9f79a0d27d1f8db0101"
      },
      "isActive": true,
      "order": 0
    }
  ]
}
```

### GET `/api/v1/addresses`

- Description: List my addresses.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": [
    {
      "id": "67f1c8a09a0d27d1f8db1401",
      "city": "Cairo",
      "street": "12 Nile St",
      "buildingNumber": "10",
      "floor": "2",
      "isDefault": true
    }
  ]
}
```

### GET `/api/v1/addresses/:addressId`

- Description: Get one address.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "67f1c8a09a0d27d1f8db1401",
      "city": "Cairo",
      "street": "12 Nile St",
      "buildingNumber": "10",
      "floor": "2",
      "isDefault": true
    }
  }
}
```

### POST `/api/v1/addresses`

- Description: Create address.
- Auth: Bearer.

Request example:

```json
{
  "city": "Cairo",
  "street": "12 Nile St",
  "buildingNumber": "10",
  "floor": "2",
  "isDefault": true
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "67f1c8a09a0d27d1f8db1401"
    }
  }
}
```

### PUT `/api/v1/addresses/:addressId`

- Description: Update address.
- Auth: Bearer.

Request example:

```json
{
  "street": "15 Nile St"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "address": {
      "id": "67f1c8a09a0d27d1f8db1401",
      "street": "15 Nile St"
    }
  }
}
```

### DELETE `/api/v1/addresses/:addressId`

- Description: Delete address.
- Auth: Bearer.

Success (`200`):

```json
{
  "success": true,
  "message": "Address deleted successfully"
}
```

---

## 11) Files + Uploads Endpoints

### POST `/api/v1/files/upload`

- Description: Upload single file.
- Auth: Currently public.
- Content type: `multipart/form-data`.
- Field: `file`.

Success (`201`):

```json
{
  "id": "67f1c73a9a0d27d1f8db1201",
  "url": "https://api.example.com/api/v1/files/serve/issues/67f1c73a9a0d27d1f8db1201.jpg"
}
```

### POST `/api/v1/files/upload-many`

- Description: Upload multiple files.
- Auth: Currently public.
- Content type: `multipart/form-data`.
- Field: `files`.

Success (`201`):

```json
{
  "files": [
    {
      "id": "67f1c73a9a0d27d1f8db1201",
      "url": "https://api.example.com/api/v1/files/serve/67f1c73a9a0d27d1f8db1201.jpg"
    }
  ]
}
```

### GET `/api/v1/files/serve/:filename`

### GET `/api/v1/files/serve/:folder/:filename`

- Description: Stream file content.
- Auth: Public.
- Response: Binary stream (`Content-Type` based on file mime type).

### DELETE `/api/v1/files/:fileId`

- Description: Delete file by id.
- Auth: Currently public.

Success (`200`):

```json
{
  "message": "File deleted successfully",
  "fileId": "67f1c73a9a0d27d1f8db1201"
}
```

### POST `/api/v1/uploads/images`

- Description: Upload image for issues/help flow.
- Auth: Bearer.
- Content type: `multipart/form-data`.
- Field: `file`.
- Allowed mime: `image/jpeg`, `image/png`, `image/webp`.
- Max size: `5 MB`.

Success (`201`):

```json
{
  "success": true,
  "data": {
    "fileId": "67f1c73a9a0d27d1f8db1201",
    "url": "https://api.example.com/api/v1/files/serve/issues/67f1c73a9a0d27d1f8db1201.jpg"
  }
}
```

---

## 12) Admin Dashboard Endpoints

All below require Bearer token with `admin` role.

### Admin Brand Owners

#### POST `/api/v1/admin/brand-owners`

- Description: Create brand owner account.

Request example:

```json
{
  "fullName": "Brand Owner",
  "email": "owner@example.com",
  "password": "secret123",
  "confirmPassword": "secret123",
  "phoneNumber": "+201000001111",
  "gender": "female",
  "dob": "1990-01-01"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "67f1ca339a0d27d1f8db1501",
      "fullName": "Brand Owner",
      "email": "owner@example.com",
      "role": "brand_owner"
    }
  }
}
```

#### GET `/api/v1/admin/brand-owners?page=1&limit=10`

- Description: List brand owners.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandOwners": [],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 0,
      "totalPages": 0
    }
  }
}
```

#### GET `/api/v1/admin/brand-owners/:brandOwnerId`

- Description: Get one brand owner.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "67f1ca339a0d27d1f8db1501",
      "fullName": "Brand Owner"
    }
  }
}
```

#### PUT `/api/v1/admin/brand-owners/:brandOwnerId`

- Description: Update brand owner.

Request example:

```json
{
  "fullName": "Updated Brand Owner"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "brandOwner": {
      "id": "67f1ca339a0d27d1f8db1501",
      "fullName": "Updated Brand Owner"
    }
  }
}
```

#### DELETE `/api/v1/admin/brand-owners/:brandOwnerId`

- Description: Delete brand owner.

Success (`200`):

```json
{
  "success": true,
  "message": "Brand owner deleted successfully"
}
```

### Admin Help Desk

#### GET `/api/v1/admin/help/tickets?page=1&limit=20`

- Description: List support tickets for operations team.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "tickets": [],
    "pagination": {
      "currentPage": 1,
      "totalPages": 0,
      "totalItems": 0,
      "limit": 20
    }
  }
}
```

#### GET `/api/v1/admin/help/tickets/:ticketId`

- Description: Get admin detailed ticket view.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "ticketNumber": "CS-20260416-0001",
      "status": "open"
    }
  }
}
```

#### PATCH `/api/v1/admin/help/tickets/:ticketId/assign`

- Description: Assign/unassign agent.

Request example:

```json
{
  "agentId": "67f1ca339a0d27d1f8db1501"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "assignedAgentId": "67f1ca339a0d27d1f8db1501"
    }
  }
}
```

#### PATCH `/api/v1/admin/help/tickets/:ticketId/priority`

- Description: Update ticket priority.

Request example:

```json
{
  "priority": "high"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "priority": "high"
    }
  }
}
```

#### PATCH `/api/v1/admin/help/tickets/:ticketId/status`

- Description: Update ticket status/resolution/escalation.

Request example:

```json
{
  "status": "resolved",
  "resolution": "resolved_successfully",
  "resolutionNotes": "Issue resolved"
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "status": "resolved"
    }
  }
}
```

#### POST `/api/v1/admin/help/tickets/:ticketId/messages`

- Description: Add admin/agent message to ticket.

Request example:

```json
{
  "message": "We are checking this now"
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "ticket": {
      "id": "67f1c6489a0d27d1f8db1101",
      "status": "in_progress"
    }
  }
}
```

### Admin Banners

#### GET `/api/v1/banners/admin?page=1&limit=10`

- Description: List all banners for dashboard.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "banners": [],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 0,
      "totalPages": 0
    }
  }
}
```

#### GET `/api/v1/banners/admin/:bannerId`

- Description: Get one banner.

Success (`200`):

```json
{
  "success": true,
  "data": {
    "banner": {
      "id": "67f1c7f49a0d27d1f8db1301",
      "entityType": "product",
      "entityId": "67f1b9f79a0d27d1f8db0101"
    }
  }
}
```

#### POST `/api/v1/banners/admin`

- Description: Create banner.

Request example:

```json
{
  "imageUrl": "https://cdn.example.com/banner.jpg",
  "entityType": "product",
  "entityId": "67f1b9f79a0d27d1f8db0101",
  "isActive": true,
  "order": 0
}
```

Success (`201`):

```json
{
  "success": true,
  "data": {
    "banner": {
      "id": "67f1c7f49a0d27d1f8db1301"
    }
  }
}
```

#### PUT `/api/v1/banners/admin/:bannerId`

- Description: Update banner.

Request example:

```json
{
  "isActive": false
}
```

Success (`200`):

```json
{
  "success": true,
  "data": {
    "banner": {
      "id": "67f1c7f49a0d27d1f8db1301",
      "isActive": false
    }
  }
}
```

#### DELETE `/api/v1/banners/admin/:bannerId`

- Description: Delete banner.

Success (`200`):

```json
{
  "success": true,
  "message": "Banner deleted successfully"
}
```

---

## 13) Health Endpoint

### GET `/api/health`

- Description: API + DB health check.
- Auth: Public.

Success (`200` when DB connected, `503` otherwise):

```json
{
  "status": "success",
  "message": "API is running",
  "timestamp": "2026-04-16T15:00:00.000Z",
  "version": "0.1.0",
  "uptime": 12345,
  "environment": "development",
  "database": {
    "status": "connected",
    "latency": "3ms"
  },
  "system": {
    "memory": {
      "used": 120,
      "total": 160
    },
    "nodejs": "v22.0.0",
    "platform": "darwin"
  },
  "latency": "5ms"
}
```

---

## 14) Important Notes for Client Teams

- Error shape is not globally unified yet (`message` vs `error`).
- Body validation errors (`422`) and params/query validation errors (`400`) use different envelope formats.
- `files/*` endpoints are currently not protected by auth middleware.
- Health route is `/api/health` (not `/api/v1/health`).
