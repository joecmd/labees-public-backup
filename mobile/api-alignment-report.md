# API Alignment Report
**Date:** 2026-05-08
**Branch:** `dev`
**Spec file:** `expected-apis-endpoints.md`

---

## Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Fully aligned |
| ⚠️ | Partial mismatch |
| ❌ | Not implemented as specified |

---

## 1. Notifications

### 1.1 `GET /notifications` — ✅ Aligned

No body. No issues.

---

### 1.2 `PUT /notifications/{notificationId}/read` — ⚠️ Method mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `PUT` | `PATCH` |
| **Path** | `/notifications/{notificationId}/read` | `/notifications/:notificationId/read` |
| **Body** | None | None |

**Alternative used in codebase:** `PATCH /notifications/:notificationId/read`

---

### 1.3 `PUT /notifications/read-all` — ⚠️ Method mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `PUT` | `PATCH` |
| **Path** | `/notifications/read-all` | `/notifications/read-all` |
| **Body** | None | None |

**Alternative used in codebase:** `PATCH /notifications/read-all`

---

### 1.4 `GET /notifications/settings` — ✅ Aligned

No body. No issues.

---

### 1.5 `PUT /notifications/settings` — ⚠️ Method mismatch, body aligned

| | Spec | Codebase |
|-|------|----------|
| **Method** | `PUT` | `PATCH` |
| **Path** | `/notifications/settings` | `/notifications/settings` |

**Body — aligned:**

| Field | Type | Required | Spec | Codebase |
|-------|------|----------|------|----------|
| `general` | boolean | No | ✅ | ✅ |
| `orderUpdates` | boolean | No | ✅ | ✅ |
| `newProductAlerts` | boolean | No | ✅ | ✅ |
| `deliveryUpdates` | boolean | No | ✅ | ✅ |

> **Note:** Codebase adds an extra validation not in the spec — at least one field must be provided. This is a sensible constraint.

**Alternative used in codebase:** `PATCH /notifications/settings`

---

## 2. Favorites

### 2.1 `GET /users/favorites/products` — ✅ Aligned

No body. No issues.

---

### 2.2 `POST /users/favorites/products/{productId}` — ⚠️ Path & body mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `POST` | `POST` |
| **Path** | `/users/favorites/products/{productId}` | `/users/favorites/products` |
| **productId location** | URL path param | JSON request body |

**Spec body:** None (productId is in the path).

**Codebase body:**
```json
{ "productId": "<ObjectId>" }
```

**Alternative used in codebase:** `POST /users/favorites/products` with body `{ "productId": "..." }`

---

### 2.3 `DELETE /users/favorites/products/{productId}` — ✅ Aligned

No body. No issues.

---

### 2.4 `GET /users/follows/brands` — ✅ Aligned

No body. No issues.

---

### 2.5 `POST /users/follows/brands/{brandId}` — ⚠️ Path & body mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `POST` | `POST` |
| **Path** | `/users/follows/brands/{brandId}` | `/users/follows/brands` |
| **brandId location** | URL path param | JSON request body |

**Spec body:** None (brandId is in the path).

**Codebase body:**
```json
{ "brandId": "<ObjectId>" }
```

**Alternative used in codebase:** `POST /users/follows/brands` with body `{ "brandId": "..." }`

---

### 2.6 `DELETE /users/follows/brands/{brandId}` — ✅ Aligned

No body. No issues.

---

## 3. Product Reviews

### 3.1 `GET /products/{productId}/reviews` — ✅ Aligned

No body. No issues.

---

### 3.2 `POST /products/{productId}/reviews` — ⚠️ Body mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `POST` | `POST` |
| **Path** | `/products/{productId}/reviews` | `/products/:productId/reviews` |

**Body comparison:**

| Field | Type | Required (Spec) | Required (Codebase) | Status |
|-------|------|-----------------|---------------------|--------|
| `rating` | integer (1–5) | ✅ Yes | ✅ Yes | ✅ |
| `title` | string | ✅ Yes | ❌ Not present | ❌ Missing |
| `comment` | string | ✅ Yes | ⚠️ Optional | ⚠️ |

**Spec body:**
```json
{
  "rating": 5,
  "title": "Perfect fit and great quality",
  "comment": "Excellent quality and fits perfectly!"
}
```

**Codebase body (actual):**
```json
{
  "rating": 5,
  "comment": "Excellent quality and fits perfectly!"
}
```

**Alternative used in codebase:** `title` field is absent; `comment` is optional instead of required.

---

### 3.3 `PUT /products/{productId}/reviews/{reviewId}` — ⚠️ Method & body mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `PUT` | `PATCH` |
| **Path** | `/products/{productId}/reviews/{reviewId}` | `/products/:productId/reviews/:reviewId` |

**Body comparison:**

| Field | Type | Required (Spec) | Required (Codebase) | Status |
|-------|------|-----------------|---------------------|--------|
| `rating` | integer (1–5) | No | No | ✅ |
| `title` | string | No | ❌ Not present | ❌ Missing |
| `comment` | string | No | No | ✅ |

> Codebase requires at least one of `rating` or `comment` to be present — not specified in the spec but is a sensible constraint.

**Spec body:**
```json
{
  "rating": 4,
  "title": "Good but slightly different shade",
  "comment": "Updated comment after more use."
}
```

**Codebase body (actual):**
```json
{
  "rating": 4,
  "comment": "Updated comment after more use."
}
```

**Alternative used in codebase:** `PATCH /products/:productId/reviews/:reviewId` with no `title` field.

---

### 3.4 `DELETE /products/{productId}/reviews/{reviewId}` — ✅ Aligned

No body. No issues.

---

## 4. Help Center

### 4.1 `GET /help/contact-info` — ✅ Aligned

No body. No issues.

---

## 5. Order Issues

### 5.1 `POST /uploads/images` — ⚠️ Multipart field name mismatch

| | Spec | Codebase |
|-|------|----------|
| **Method** | `POST` | `POST` |
| **Path** | `/uploads/images` | `/uploads/images` |
| **Content-Type** | `multipart/form-data` | `multipart/form-data` |
| **Field name** | `file` | `image` |
| **Max size** | 5 MB | 5 MB ✅ |
| **Allowed types** | JPG, PNG | JPG, PNG, WebP (superset) |

**Alternative used in codebase:** Field must be named `image`, not `file`. WebP is also accepted.

---

### 5.2 `GET /orders/{orderId}/issues` — ✅ Aligned

No body. No issues.

---

### 5.3 `POST /orders/{orderId}/issues/missing-item` — ❌ Not implemented as specified

**Spec path:** `POST /orders/{orderId}/issues/missing-item`
**Codebase path:** `POST /orders/:orderId/issues` (generic endpoint, `type` field in body)

**Spec body:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `missingItemName` | string | ✅ | Name of the missing item |
| `brandName` | string | ✅ | Brand of the missing item |
| `imageUrl` | string | No | URL from `/uploads/images` |
| `notes` | string | No | Additional notes |

```json
{
  "missingItemName": "Blue Denim Jacket",
  "brandName": "Urban Threads",
  "imageUrl": "https://...",
  "notes": "The box arrived sealed but the jacket was not inside."
}
```

**Codebase body (actual):**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `type` | enum | ✅ | Must be `"missing_item"` |
| `orderItemIndex` | integer | ✅ | Index of the item in the order's item list |
| `notes` | string | No | Additional notes |
| `fileIds` | ObjectId[] | No | IDs of uploaded files (max 5) |

```json
{
  "type": "missing_item",
  "orderItemIndex": 0,
  "notes": "The box arrived sealed but the jacket was not inside.",
  "fileIds": ["<ObjectId>"]
}
```

**Key structural differences:**
- Spec uses free-text `missingItemName` + `brandName`; codebase uses `orderItemIndex` (item info derived server-side from the order)
- Spec uses `imageUrl` (string URL); codebase uses `fileIds` (array of ObjectIds referencing uploaded file records)
- No dedicated sub-path — all issue types share `POST /orders/:orderId/issues`

---

### 5.4 `POST /orders/{orderId}/issues/wrong-item` — ❌ Not implemented as specified

**Spec path:** `POST /orders/{orderId}/issues/wrong-item`
**Codebase path:** `POST /orders/:orderId/issues` (generic, `type: "wrong_item"`)

**Spec body:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `brandId` | string | ✅ | Brand ID from the order |
| `photoUrls` | string[] | ✅ | Photo URLs from `/uploads/images` |
| `resolution` | string | ✅ | `exchange` or `refund` |

```json
{
  "brandId": "brand_456",
  "photoUrls": ["https://...", "https://..."],
  "resolution": "exchange"
}
```

**Codebase body (actual):**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `type` | enum | ✅ | Must be `"wrong_item"` |
| `orderItemIndex` | integer | ✅ | Index of the item in the order's item list |
| `resolution` | enum | ✅ | `"exchange"` or `"refund"` |
| `fileIds` | ObjectId[] | ✅ | IDs of uploaded files (min 1, max 5) |
| `notes` | string | No | Additional notes |

```json
{
  "type": "wrong_item",
  "orderItemIndex": 1,
  "resolution": "exchange",
  "fileIds": ["<ObjectId>", "<ObjectId>"]
}
```

**Key structural differences:**
- Spec uses `brandId`; codebase uses `orderItemIndex`
- Spec uses `photoUrls` (string array of URLs); codebase uses `fileIds` (ObjectId array)

---

### 5.5 `POST /orders/{orderId}/cancel` — ✅ Aligned

| Field | Type | Required (Spec) | Required (Codebase) | Status |
|-------|------|-----------------|---------------------|--------|
| `reason` | enum | ✅ | ✅ | ✅ |
| `comments` | string | No | No | ✅ |

Enum values match: `changed_mind`, `found_better_price`, `ordered_by_mistake`, `delivery_too_long`, `other`.

> **Note:** Spec says "predefined value or free text" for `reason`, but codebase enforces the enum — clients must use one of the 5 predefined values.

---

### 5.6 `POST /orders/{orderId}/issues/late-order` — ❌ Not implemented as specified (path), body mostly aligned

**Spec path:** `POST /orders/{orderId}/issues/late-order`
**Codebase path:** `POST /orders/:orderId/issues` (generic, `type: "late_order"`)

**Spec body:**

| Field | Type | Required |
|-------|------|----------|
| `notes` | string | No |

```json
{ "notes": "It has been 7 days past the estimated delivery date." }
```

**Codebase body (actual):**

| Field | Type | Required |
|-------|------|----------|
| `type` | enum | ✅ Must be `"late_order"` |
| `notes` | string | No |

```json
{
  "type": "late_order",
  "notes": "It has been 7 days past the estimated delivery date."
}
```

**Difference:** Only the extra required `type` field and path consolidation. The `notes` field is identical.

---

### 5.7 `POST /orders/{orderId}/issues/damaged-item` — ❌ Not implemented as specified

**Spec path:** `POST /orders/{orderId}/issues/damaged-item`
**Codebase path:** `POST /orders/:orderId/issues` (generic, `type: "damaged_item"`)

**Spec body:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `brandId` | string | ✅ | Brand of the damaged item |
| `productId` | string | ✅ | Product ID of the damaged item |
| `photoUrls` | string[] | ✅ | Photo URLs from `/uploads/images` |
| `notes` | string | No | Additional description |

```json
{
  "brandId": "brand_456",
  "productId": "prod_789",
  "photoUrls": ["https://..."],
  "notes": "The item arrived with a visible tear on the left sleeve."
}
```

**Codebase body (actual):**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `type` | enum | ✅ | Must be `"damaged_item"` |
| `orderItemIndex` | integer | ✅ | Index of the item in the order's item list |
| `fileIds` | ObjectId[] | ✅ | IDs of uploaded files (min 1, max 5) |
| `notes` | string | No | Additional description |

```json
{
  "type": "damaged_item",
  "orderItemIndex": 0,
  "fileIds": ["<ObjectId>"],
  "notes": "The item arrived with a visible tear on the left sleeve."
}
```

**Key structural differences:**
- Spec uses `brandId` + `productId`; codebase uses `orderItemIndex`
- Spec uses `photoUrls` (string array of URLs); codebase uses `fileIds` (ObjectId array)

---

## Summary Table

| # | Method | Endpoint | Route Status | Body Status |
|---|--------|----------|-------------|-------------|
| 1 | `GET` | `/notifications` | ✅ | — |
| 2 | `PUT` | `/notifications/{id}/read` | ⚠️ `PATCH` used | — |
| 3 | `PUT` | `/notifications/read-all` | ⚠️ `PATCH` used | — |
| 4 | `GET` | `/notifications/settings` | ✅ | — |
| 5 | `PUT` | `/notifications/settings` | ⚠️ `PATCH` used | ✅ |
| 6 | `GET` | `/users/favorites/products` | ✅ | — |
| 7 | `POST` | `/users/favorites/products/{productId}` | ⚠️ ID moved to body | ⚠️ `{ productId }` in body |
| 8 | `DELETE` | `/users/favorites/products/{productId}` | ✅ | — |
| 9 | `GET` | `/users/follows/brands` | ✅ | — |
| 10 | `POST` | `/users/follows/brands/{brandId}` | ⚠️ ID moved to body | ⚠️ `{ brandId }` in body |
| 11 | `DELETE` | `/users/follows/brands/{brandId}` | ✅ | — |
| 12 | `GET` | `/products/{productId}/reviews` | ✅ | — |
| 13 | `POST` | `/products/{productId}/reviews` | ✅ | ⚠️ `title` missing, `comment` optional |
| 14 | `PUT` | `/products/{productId}/reviews/{reviewId}` | ⚠️ `PATCH` used | ⚠️ `title` missing |
| 15 | `DELETE` | `/products/{productId}/reviews/{reviewId}` | ✅ | — |
| 16 | `GET` | `/help/contact-info` | ✅ | — |
| 17 | `POST` | `/uploads/images` | ✅ | ⚠️ Field `image` (not `file`) |
| 18 | `GET` | `/orders/{orderId}/issues` | ✅ | — |
| 19 | `POST` | `/orders/{orderId}/issues/missing-item` | ❌ Collapsed to `/issues` | ❌ Completely different fields |
| 20 | `POST` | `/orders/{orderId}/issues/wrong-item` | ❌ Collapsed to `/issues` | ❌ `brandId`/`photoUrls` → `orderItemIndex`/`fileIds` |
| 21 | `POST` | `/orders/{orderId}/cancel` | ✅ | ✅ |
| 22 | `POST` | `/orders/{orderId}/issues/late-order` | ❌ Collapsed to `/issues` | ⚠️ Extra `type` field required |
| 23 | `POST` | `/orders/{orderId}/issues/damaged-item` | ❌ Collapsed to `/issues` | ❌ `brandId`/`productId`/`photoUrls` → `orderItemIndex`/`fileIds` |

---

## Action Items

### Must Fix (breaking for clients following the spec)

1. **Review bodies — add `title` field** to `addProductReviewSchema` and `updateProductReviewSchema` and make `comment` required on create.

2. **Upload field name** — rename `upload.single('image')` to `upload.single('file')` in `upload.routes.ts`, or update the spec to match `image`.

3. **Add-favorite / Follow paths** — either move `productId`/`brandId` back to URL path params, or update the spec to document the body-based approach.

### Decide & Align (architectural divergence)

4. **Order issue sub-paths vs. generic endpoint** — the codebase uses a single `POST /orders/:orderId/issues` with a `type` discriminator, while the spec defines 4 separate sub-paths with per-type bodies (`missingItemName`, `brandId`, `photoUrls`, etc.). The codebase also uses `orderItemIndex` instead of `brandId`/`productId`/`missingItemName`, and `fileIds` (ObjectIds) instead of `photoUrls` (URL strings). Both the path structure and body fields need to be agreed upon and one side updated.

### Low Priority (cosmetic)

5. **HTTP method `PUT` vs `PATCH`** — notifications (3 routes) and product review update use `PATCH` in the codebase vs `PUT` in the spec. `PATCH` is semantically more correct for partial updates; update the spec to reflect this.
