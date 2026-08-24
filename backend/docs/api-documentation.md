# API Documentation

## Architecture Overview

This API follows standardized data transformation patterns using dedicated mapper classes. Each entity has two main response formats:

- **Brief Response**: Minimal data for lists and references
- **Detailed Response**: Complete data with safe relationship population

## Brand Endpoints

### Get Brand with Available Categories

Get brand details along with all available product categories for that brand.

**Endpoint:** `GET /api/v1/brands/:brandId/categories`

**Parameters:**
- `brandId` (string, required): Brand ID

**Response:**
```json
{
  "success": true,
  "data": {
    "brand": {
      "id": "brand_id",
      "name": "Brand Name",
      "description": "Brand description",
      "owner": {
        "id": "owner_id",
        "fullName": "Owner Name",
        "email": "owner@example.com",
        "role": "brand_owner"
      },
      "createdAt": "2024-01-01T00:00:00.000Z",
      "updatedAt": "2024-01-01T00:00:00.000Z"
    },
    "categories": [
      {
        "id": "category_id",
        "slug": "category-slug",
        "content": {
          "en": {
            "name": "Category Name",
            "description": "Category description"
          },
          "ar": {
            "name": "اسم الفئة",
            "description": "وصف الفئة"
          }
        },
        "productCount": 5
      }
    ]
  }
}
```

### Get Brand Products

Get products by brand with optional category filtering.

**Endpoint:** `GET /api/v1/brands/:brandId/products`

**Parameters:**
- `brandId` (string, required): Brand ID

**Query Parameters:**
- `page` (number, optional): Page number (default: 1)
- `limit` (number, optional): Items per page (default: 10, max: 100)
- `categoryId` (string, optional): Filter by category ID
- `categorySlug` (string, optional): Filter by category slug

**Note:** Cannot specify both `categoryId` and `categorySlug` at the same time.

**Examples:**
- Get all products: `/api/v1/brands/123/products`
- Get products by category ID: `/api/v1/brands/123/products?categoryId=456`
- Get products by category slug: `/api/v1/brands/123/products?categorySlug=electronics`
- With pagination: `/api/v1/brands/123/products?page=2&limit=20`

**Response:**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "product_id",
        "name": "Product Name",
        "description": "Product description",
        "originalPrice": 100,
        "discount": 10,
        "discountType": "percentage",
        "imagePaths": ["path/to/image1.jpg"],
        "variants": [],
        "category": {
          "id": "category_id",
          "slug": "category-slug",
          "content": {
            "en": {
              "name": "Category Name"
            },
            "ar": {
              "name": "اسم الفئة"
            }
          }
        },
        "brand": {
          "id": "brand_id",
          "name": "Brand Name",
          "description": "Brand description"
        },
        "createdAt": "2024-01-01T00:00:00.000Z",
        "updatedAt": "2024-01-01T00:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 25,
      "totalPages": 3
    }
  }
}
```

### Get All Brands (Brief Response)

**Endpoint:** `GET /api/v1/brands`

**Response:**
```json
{
  "success": true,
  "data": {
    "brands": [
      {
        "id": "brand_id",
        "name": "Brand Name",
        "description": "Brand description",
        "owner": "owner_id",
        "createdAt": "2024-01-01T00:00:00.000Z",
        "updatedAt": "2024-01-01T00:00:00.000Z"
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

## Response Types Overview

### Brief Responses
Used for list endpoints and references. Include minimal data for better performance:
- `/api/v1/brands` - Brand list with owner ID only
- `/api/v1/categories` - Category list with basic info
- `/api/v1/products` - Product list with essential data

### Detailed Responses
Used for single entity endpoints with safe relationship population:
- `/api/v1/brands/:id/categories` - Brand with detailed owner info (no sensitive data)
- `/api/v1/brands/:id/products` - Products with populated category and brand data
- `/api/v1/categories/:id` - Category with children and localized content

## Security Features

✅ **No Sensitive Data**: Passwords and internal fields are never exposed
✅ **Safe Population**: Relationships are populated without sensitive information
✅ **Consistent Filtering**: All responses use standardized data transformation
✅ **Type Safety**: Strong TypeScript typing for all response formats

## Usage Examples

### 1. Get Brand Categories

```bash
curl -X GET "http://localhost:3000/api/v1/brands/65f123456789abcdef123456/categories" \
  -H "Authorization: Bearer your_jwt_token"
```

### 2. Get All Brand Products

```bash
curl -X GET "http://localhost:3000/api/v1/brands/65f123456789abcdef123456/products" \
  -H "Authorization: Bearer your_jwt_token"
```

### 3. Get Brand Products by Category

```bash
curl -X GET "http://localhost:3000/api/v1/brands/65f123456789abcdef123456/products?categorySlug=electronics" \
  -H "Authorization: Bearer your_jwt_token"
```

### 4. Get Brand Products with Pagination

```bash
curl -X GET "http://localhost:3000/api/v1/brands/65f123456789abcdef123456/products?page=2&limit=5" \
  -H "Authorization: Bearer your_jwt_token"
```