# Labees — Expected Backend API Endpoints

> **Base URL:** `https://labees-api-staging.61e1y9k3c3q4p.eu-central-1.cs.amazonlightsail.com/api/v1`
>
> All endpoints require `Authorization: Bearer <token>` unless stated otherwise.
> All responses follow the existing project convention:
> ```json
> { "success": true, "data": { ... } }
> ```
> or on error:
> ```json
> { "success": false, "message": "...", "errors": [...] }
> ```

---

## Existing Endpoints (Reference)

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/products/{productId}` | Get product details |
| `GET` | `/orders` | List authenticated user's orders |
| `GET` | `/orders/{orderId}` | Get a single order's details |
| `GET` | `/brands` | List all brands (with pagination & filters) |
| `GET` | `/brands/{id}/products` | Get products for a brand |
| `GET` | `/brands/{id}/categories` | Get categories for a brand |
| `GET` | `/products/category/{id}` | Get products for a category |
| `GET` | `/users/profile` | Get authenticated user profile |
| `PUT` | `/users/profile` | Update user profile |
| `POST` | `/auth/change-password` | Change user password |

---

## 1. Notifications

The notification screen is divided into two sections: **Followed Brands** and **System Updates**. Each notification card has a type badge (`New` / `Read`), title, body text, and an optional CTA button.

**Display logic (applied server-side):**
- For each section, return **all unread notifications**.
- If **all notifications in a section are read**, return only the **last 3** for that section.
- This logic is applied per section independently.

### 1.1 List Notifications

```
GET /notifications
```

> No query parameters needed for the main screen — the server applies the display logic and returns both sections in a single response.

**Response:**
```json
{
  "success": true,
  "data": {
    "totalUnreadCount": 3,
    "sections": [
      {
        "type": "followed_brands",
        "label": "Followed Brands",
        "unreadCount": 2,
        "notifications": [
          {
            "id": "notif_123",
            "badge": "New",
            "title": "New Arrivals from Urban Threads",
            "body": "Explore the latest collection featuring trendy streetwear and casual wear.",
            "cta": {
              "label": "View Collection",
              "targetType": "brand",
              "targetId": "brand_456"
            },
            "imageUrl": "https://...",
            "isRead": false,
            "createdAt": "2026-02-25T10:00:00Z"
          }
        ]
      },
      {
        "type": "system_updates",
        "label": "System Updates",
        "unreadCount": 0,
        "notifications": [
          {
            "id": "notif_456",
            "badge": "Read",
            "title": "Order Shipped: #12345",
            "body": "Your order has been shipped and is expected to arrive within 3-5 business days.",
            "cta": {
              "label": "Track Order",
              "targetType": "order",
              "targetId": "order_12345"
            },
            "imageUrl": "https://...",
            "isRead": true,
            "createdAt": "2026-02-24T08:00:00Z"
          }
        ]
      }
    ]
  }
}
```

> When `unreadCount` is `0` for a section, the `notifications` array contains the last 3 read items for that section.

**`cta.targetType` possible values:** `brand`, `product`, `order`, `none`

---

### 1.2 Mark a Notification as Read

```
PUT /notifications/{notificationId}/read
```

**Response:**
```json
{ "success": true, "message": "Notification marked as read." }
```

---

### 1.3 Mark All Notifications as Read

```
PUT /notifications/read-all
```

**Response:**
```json
{ "success": true, "message": "All notifications marked as read." }
```

---

### 1.4 Get Notification Settings

```
GET /notifications/settings
```

**Response:**
```json
{
  "success": true,
  "data": {
    "settings": {
      "general": true,
      "orderUpdates": true,
      "newProductAlerts": true,
      "deliveryUpdates": true
    }
  }
}
```

---

### 1.5 Update Notification Settings

```
PUT /notifications/settings
```

**Request Body:**
```json
{
  "general": true,
  "orderUpdates": true,
  "newProductAlerts": true,
  "deliveryUpdates": true
}
```

> All fields are optional — only send the ones being changed.

**Response:**
```json
{
  "success": true,
  "data": {
    "settings": {
      "general": true,
      "orderUpdates": true,
      "newProductAlerts": true,
      "deliveryUpdates": true
    }
  }
}
```

---

## 2. Favorites

The Favorites screen shows **favorite products** and **followed brands**. Since they are intentionally separate collections, they each get their own resource path.

### 2.1 Get Favorite Products

```
GET /users/favorites/products
```

**Query Parameters:**

| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `page` | `int` | No | Page number (default: 1) |
| `limit` | `int` | No | Items per page (default: 20) |

**Response:**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "prod_123",
        "name": "Elegant Dress",
        "originalPrice": 299.99,
        "discount": 15,
        "discountType": "percentage",
        "imagePaths": ["https://..."],
        "brand": { "id": "brand_1", "name": "Fashion House", "logoUrl": "https://..." }
      }
    ],
    "pagination": { "currentPage": 1, "totalPages": 2, "totalItems": 25, "limit": 20 }
  }
}
```

---

### 2.2 Add Product to Favorites

```
POST /users/favorites/products/{productId}
```

**Response:**
```json
{ "success": true, "message": "Product added to favorites." }
```

---

### 2.3 Remove Product from Favorites

```
DELETE /users/favorites/products/{productId}
```

**Response:**
```json
{ "success": true, "message": "Product removed from favorites." }
```

---

### 2.4 Get Followed Brands

```
GET /users/follows/brands
```

**Query Parameters:**

| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `page` | `int` | No | Page number (default: 1) |
| `limit` | `int` | No | Items per page (default: 20) |

**Response:**
```json
{
  "success": true,
  "data": {
    "brands": [
      {
        "id": "brand_1",
        "name": "Fashion House",
        "logoUrl": "https://...",
        "coverImageUrl": "https://...",
        "isFollowing": true
      }
    ],
    "pagination": { "currentPage": 1, "totalPages": 1, "totalItems": 4, "limit": 20 }
  }
}
```

---

### 2.5 Follow a Brand

```
POST /users/follows/brands/{brandId}
```

**Response:**
```json
{ "success": true, "message": "Brand followed successfully." }
```

---

### 2.6 Unfollow a Brand

```
DELETE /users/follows/brands/{brandId}
```

**Response:**
```json
{ "success": true, "message": "Brand unfollowed successfully." }
```

---

## 3. Product Reviews

Reviews are tied directly to a product. Any authenticated user can submit a review.

### 3.1 Get Product Reviews

```
GET /products/{productId}/reviews
```

**Query Parameters:**

| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `page` | `int` | No | Page number (default: 1) |
| `limit` | `int` | No | Items per page (default: 10) |
| `sort` | `string` | No | `newest` (default), `highest_rating`, `lowest_rating` |

**Response:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "averageRating": 4.3,
      "totalReviews": 128,
      "ratingBreakdown": {
        "5": 70,
        "4": 30,
        "3": 15,
        "2": 8,
        "1": 5
      }
    },
    "reviews": [
      {
        "id": "review_789",
        "rating": 5,
        "title": "Perfect fit and great quality",
        "comment": "Excellent quality and fits perfectly!",
        "user": {
          "id": "user_001",
          "name": "Omar H.",
          "avatarUrl": "https://..."
        },
        "isOwnReview": false,
        "createdAt": "2026-02-20T08:30:00Z"
      }
    ],
    "pagination": { "currentPage": 1, "totalPages": 13, "totalItems": 128, "limit": 10 }
  }
}
```

---

### 3.2 Submit a Product Review

```
POST /products/{productId}/reviews
```

**Request Body:**
```json
{
  "rating": 5,
  "title": "Perfect fit and great quality",
  "comment": "Excellent quality and fits perfectly!"
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `rating` | `int` | ✅ | Rating from 1 to 5 |
| `title` | `string` | ✅ | Short review headline |
| `comment` | `string` | ✅ | Full review text |

**Response:**
```json
{
  "success": true,
  "data": {
    "review": {
      "id": "review_789",
      "rating": 5,
      "title": "Perfect fit and great quality",
      "comment": "Excellent quality and fits perfectly!",
      "createdAt": "2026-02-25T10:00:00Z"
    }
  }
}
```

---

### 3.3 Update a Review

```
PUT /products/{productId}/reviews/{reviewId}
```

**Request Body:**
```json
{
  "rating": 4,
  "title": "Good but slightly different shade",
  "comment": "Updated comment after more use."
}
```

> All fields are optional — only send the ones being changed.

**Response:**
```json
{
  "success": true,
  "data": {
    "review": {
      "id": "review_789",
      "rating": 4,
      "title": "Good but slightly different shade",
      "comment": "Updated comment after more use.",
      "updatedAt": "2026-02-25T12:00:00Z"
    }
  }
}
```

---

### 3.4 Delete a Review

```
DELETE /products/{productId}/reviews/{reviewId}
```

**Response:**
```json
{ "success": true, "message": "Review deleted successfully." }
```

---

## 4. Help Center

### What Can Be Static vs. Dynamic

| Section | Recommendation | Reason |
|---------|---------------|--------|
| Help Center menu items (FAQ, Contact Support, Order Issues) | ✅ **Static / Hardcoded** | UI structure never changes without an app release anyway |
| FAQ questions & answers | ✅ **Static (in localization files)** | Embed FAQ content in `ar.json` / `en.json`. Search and filtering can be done locally with no API needed |
| Contact info (phone, email, WhatsApp, working hours) | ⚠️ **Single API endpoint** | These details change occasionally (e.g. new phone number) and should not require a new app release |

---

### 4.1 Get Contact Support Info *(only dynamic endpoint needed)*

```
GET /help/contact-info
```

> No authentication required.

**Response:**
```json
{
  "success": true,
  "data": {
    "phone": "+20-XX-XXXX-XXXX",
    "phoneWorkingHours": "Mon–Fri, 9 AM – 6 PM",
    "email": "support@labees.com",
    "emailResponseTime": "Response within 24 hours",
    "whatsapp": "+20-XX-XXXX-XXXX",
    "whatsappAvailability": "Available now"
  }
}
```

---

## 5. Order Issues

All issue report endpoints are nested under `/orders/{orderId}/issues` to maintain relationship with the order. An image upload endpoint is also needed.

### 5.1 Upload Image (for Issue Reports)

```
POST /uploads/images
```

**Content-Type:** `multipart/form-data`

**Request Body:**

| Field | Type | Description |
|-------|------|-------------|
| `file` | `File` | The image to upload (JPG, PNG, max 5 MB) |

**Response:**
```json
{
  "success": true,
  "data": {
    "imageUrl": "https://..."
  }
}
```

> Upload images **first**, then include the returned `imageUrl` in the issue report body.

---

### 5.2 Get All Issues for an Order

```
GET /orders/{orderId}/issues
```

**Response:**
```json
{
  "success": true,
  "data": {
    "issues": [
      {
        "id": "issue_001",
        "type": "missing_item",
        "status": "under_review",
        "createdAt": "2026-02-25T10:00:00Z"
      }
    ]
  }
}
```

**`type` possible values:** `missing_item`, `wrong_item`, `damaged_item`, `late_order`, `cancellation`
**`status` possible values:** `submitted`, `under_review`, `resolved`, `rejected`

---

### 5.3 Report Missing Item

```
POST /orders/{orderId}/issues/missing-item
```

**Request Body:**
```json
{
  "missingItemName": "Blue Denim Jacket",
  "brandName": "Urban Threads",
  "imageUrl": "https://...",
  "notes": "The box arrived sealed but the jacket was not inside."
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `missingItemName` | `string` | ✅ | Name of the missing item |
| `brandName` | `string` | ✅ | Brand of the missing item |
| `imageUrl` | `string` | No | Image URL from `/uploads/images` |
| `notes` | `string` | No | Additional notes |

**Response:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "issue_001",
      "type": "missing_item",
      "status": "submitted",
      "createdAt": "2026-02-25T10:00:00Z"
    }
  }
}
```

---

### 5.4 Report Wrong Item Received

```
POST /orders/{orderId}/issues/wrong-item
```

**Request Body:**
```json
{
  "brandId": "brand_456",
  "photoUrls": ["https://...", "https://..."],
  "resolution": "exchange"
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `brandId` | `string` | ✅ | ID of the brand from the order |
| `photoUrls` | `string[]` | ✅ | Photo URLs from `/uploads/images` |
| `resolution` | `string` | ✅ | `exchange` or `refund` |

**Response:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "issue_002",
      "type": "wrong_item",
      "status": "submitted",
      "createdAt": "2026-02-25T10:00:00Z"
    }
  }
}
```

---

### 5.5 Request Order Cancellation

```
POST /orders/{orderId}/cancel
```

> A cancellation is only possible if the order has not yet shipped. The backend should validate the order status and return a clear error if cancellation is not allowed.

**Request Body:**
```json
{
  "reason": "Changed my mind",
  "comments": "I found a better option elsewhere."
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `reason` | `string` | ✅ | Cancellation reason (predefined value or free text) |
| `comments` | `string` | No | Additional user comments |

**Suggested predefined `reason` values:**
- `changed_mind`
- `found_better_price`
- `ordered_by_mistake`
- `delivery_too_long`
- `other`

**Response:**
```json
{
  "success": true,
  "data": {
    "order": {
      "id": "order_abc",
      "status": "cancellation_requested",
      "message": "Your cancellation request has been submitted."
    }
  }
}
```

---

### 5.6 Report Late Order

```
POST /orders/{orderId}/issues/late-order
```

> The backend should validate that the order's expected delivery date has passed before accepting this report.

**Request Body:**
```json
{
  "notes": "It has been 7 days past the estimated delivery date."
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `notes` | `string` | No | Optional user-provided notes |

**Response:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "issue_003",
      "type": "late_order",
      "status": "submitted",
      "createdAt": "2026-02-25T10:00:00Z"
    }
  }
}
```

---

### 5.7 Report Damaged Item

```
POST /orders/{orderId}/issues/damaged-item
```

**Request Body:**
```json
{
  "brandId": "brand_456",
  "productId": "prod_789",
  "photoUrls": ["https://..."],
  "notes": "The item arrived with a visible tear on the left sleeve."
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `brandId` | `string` | ✅ | Brand associated with the damaged item |
| `productId` | `string` | ✅ | Product ID of the damaged item |
| `photoUrls` | `string[]` | ✅ | Photo URLs from `/uploads/images` |
| `notes` | `string` | No | Additional description |

**Response:**
```json
{
  "success": true,
  "data": {
    "issue": {
      "id": "issue_004",
      "type": "damaged_item",
      "status": "submitted",
      "createdAt": "2026-02-25T10:00:00Z"
    }
  }
}
```

---

## Summary Table

| # | Method | Endpoint | Feature | Auth |
|---|--------|----------|---------|------|
| 1 | `GET` | `/notifications` | Notifications | ✅ |
| 2 | `PUT` | `/notifications/{id}/read` | Notifications | ✅ |
| 3 | `PUT` | `/notifications/read-all` | Notifications | ✅ |
| 4 | `GET` | `/notifications/settings` | Notifications | ✅ |
| 5 | `PUT` | `/notifications/settings` | Notifications | ✅ |
| 6 | `GET` | `/users/favorites/products` | Favorites | ✅ |
| 7 | `POST` | `/users/favorites/products/{productId}` | Favorites | ✅ |
| 8 | `DELETE` | `/users/favorites/products/{productId}` | Favorites | ✅ |
| 9 | `GET` | `/users/follows/brands` | Favorites | ✅ |
| 10 | `POST` | `/users/follows/brands/{brandId}` | Favorites | ✅ |
| 11 | `DELETE` | `/users/follows/brands/{brandId}` | Favorites | ✅ |
| 12 | `GET` | `/products/{productId}/reviews` | Product Reviews | ✅ |
| 13 | `POST` | `/products/{productId}/reviews` | Product Reviews | ✅ |
| 14 | `PUT` | `/products/{productId}/reviews/{reviewId}` | Product Reviews | ✅ |
| 15 | `DELETE` | `/products/{productId}/reviews/{reviewId}` | Product Reviews | ✅ |
| 16 | `GET` | `/help/contact-info` | Help Center | ❌ |
| 17 | `POST` | `/uploads/images` | Order Issues (shared) | ✅ |
| 18 | `GET` | `/orders/{orderId}/issues` | Order Issues | ✅ |
| 19 | `POST` | `/orders/{orderId}/issues/missing-item` | Order Issues | ✅ |
| 20 | `POST` | `/orders/{orderId}/issues/wrong-item` | Order Issues | ✅ |
| 21 | `POST` | `/orders/{orderId}/cancel` | Order Issues | ✅ |
| 22 | `POST` | `/orders/{orderId}/issues/late-order` | Order Issues | ✅ |
| 23 | `POST` | `/orders/{orderId}/issues/damaged-item` | Order Issues | ✅ |

---

## Notes for the Backend Team

1. **Notification `cta.targetType`** — the app needs to deep-link to the right screen. Agree on target types early: `brand`, `product`, `order`, `url`, `none`.

2. **Notification display logic** — the backend is responsible for applying the per-section rule: return all unread notifications for a section; if a section has zero unread, return the last 3 read ones. The app does not need to implement this logic client-side.

3. **Order Issues — one active issue per type per order** — decide whether a user can submit multiple "missing item" reports for the same order, or if each issue type is limited to one per order.

4. **Help Center — static content** — the following data is **hardcoded in the app** (added to `ar.json` / `en.json` localization files), requiring no backend endpoints:
   - Help Center menu structure
   - FAQ questions & answers (5 questions shown in the design)
   - Only `/help/contact-info` needs an API to allow contact number/email changes without an app release.

5. **Image uploads** — `POST /uploads/images` should be a shared utility endpoint used by any feature that needs user-uploaded images (issue reports, profile avatar, etc.).
