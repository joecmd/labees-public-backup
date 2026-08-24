# API Alignment Report — v2.0 (Backend Response)
**Date:** 2026-05-14
**In response to:** Client response of 2026-05-12
**Branch:** `dev`
**Spec file:** `expected-apis-endpoints.md`

---

Thanks for the quick turnaround on the response. We've gone through each item and agree with everything. Below is the **final agreed contract** for each affected endpoint — request shape, response shape, and status codes — so the mobile and web clients can implement against a single source of truth.

We'll roll the backend changes out together; the spec doc (`expected-apis-endpoints.md`) will be updated to match this document.

---

## Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Already aligned — no change |
| 🔧 | Backend change planned for this release |
| 📝 | Spec-only change (no code impact) |

---

## Owner Summary

| # | Endpoint | Action | Owner | Status |
|---|----------|--------|-------|--------|
| 1 | `PATCH /notifications/...` (3 routes) | Update spec from `PUT` → `PATCH` | Backend (spec only) | 📝 |
| 2 | `POST /users/favorites/products/{productId}` | Move `productId` from body → URL path | Backend | 🔧 |
| 3 | `POST /users/follows/brands/{brandId}` | Move `brandId` from body → URL path | Backend | 🔧 |
| 4 | `POST /products/{productId}/reviews` | Add `title` (required); make `comment` required | Backend | 🔧 |
| 5 | `PATCH /products/{productId}/reviews/{reviewId}` | Add `title` (optional) to body | Backend | 🔧 |
| 6 | `POST /uploads/images` | Rename field `image` → `file`; return `fileId` + `imageUrl` | Backend | 🔧 |
| 7 | Order issue sub-paths (4 routes) | Split generic endpoint into 4 sub-paths; drop `type` from body | Backend | 🔧 |

---

## 1. Notifications — 📝 Spec-only change

All three routes will be documented as `PATCH` in the spec. The codebase is already `PATCH` — no code change required.

### 1.1 `PATCH /notifications/{notificationId}/read`

**Request**

```http
PATCH /notifications/6634a1b2c3d4e5f6a7b8c9d0/read
Authorization: Bearer <token>
```

No body.

**Response — 200 OK**

```json
{
  "success": true,
  "message": "Notification marked as read."
}
```

---

### 1.2 `PATCH /notifications/read-all`

**Request**

```http
PATCH /notifications/read-all
Authorization: Bearer <token>
```

No body.

**Response — 200 OK**

```json
{
  "success": true,
  "message": "All notifications marked as read."
}
```

---

### 1.3 `PATCH /notifications/settings`

**Request**

```http
PATCH /notifications/settings
Authorization: Bearer <token>
Content-Type: application/json

{
  "general": true,
  "orderUpdates": true,
  "newProductAlerts": false,
  "deliveryUpdates": true
}
```

All fields are optional, but **at least one** must be supplied.

**Response — 200 OK**

```json
{
  "success": true,
  "data": {
    "general": true,
    "orderUpdates": true,
    "newProductAlerts": false,
    "deliveryUpdates": true
  }
}
```

---

## 2. Favorites — 🔧 Backend will fix

### 2.1 `POST /users/favorites/products/{productId}`

**Request**

```http
POST /users/favorites/products/6634a1b2c3d4e5f6a7b8c9d0
Authorization: Bearer <token>
```

No body. `productId` comes from the URL path.

**Response — 201 Created**

```json
{
  "success": true,
  "message": "Product added to favorites."
}
```

**Error responses**

| Status | When |
|--------|------|
| `404` | Product does not exist |
| `409` | Product is already in favorites |

---

### 2.2 `POST /users/follows/brands/{brandId}`

**Request**

```http
POST /users/follows/brands/6634a1b2c3d4e5f6a7b8c9d0
Authorization: Bearer <token>
```

No body. `brandId` comes from the URL path.

**Response — 201 Created**

```json
{
  "success": true,
  "message": "Brand followed successfully."
}
```

**Error responses**

| Status | When |
|--------|------|
| `404` | Brand does not exist |
| `409` | Brand is already followed |

---

## 3. Product Reviews — 🔧 Backend will fix

### 3.1 `POST /products/{productId}/reviews` — create review

**Request**

```http
POST /products/6634a1b2c3d4e5f6a7b8c9d0/reviews
Authorization: Bearer <token>
Content-Type: application/json

{
  "rating": 5,
  "title": "Perfect fit and great quality",
  "comment": "Excellent quality and fits perfectly!"
}
```

**Body schema**

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `rating` | integer | ✅ | 1–5 |
| `title` | string | ✅ | 1–120 chars |
| `comment` | string | ✅ | 1–2000 chars |

**Response — 201 Created**

```json
{
  "success": true,
  "data": {
    "id": "6634a1b2c3d4e5f6a7b8c9d0",
    "rating": 5,
    "title": "Perfect fit and great quality",
    "comment": "Excellent quality and fits perfectly!",
    "createdAt": "2026-05-14T10:23:00.000Z"
  }
}
```

---

### 3.2 `PATCH /products/{productId}/reviews/{reviewId}` — update review

**Request**

```http
PATCH /products/6634a1b2c3d4e5f6a7b8c9d0/reviews/77a5b3c4d5e6f7a8b9c0d1e2
Authorization: Bearer <token>
Content-Type: application/json

{
  "rating": 4,
  "title": "Good but slightly different shade",
  "comment": "Updated comment after more use."
}
```

**Body schema** — all optional, at least one must be present.

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `rating` | integer | optional | 1–5 |
| `title` | string | optional | 1–120 chars |
| `comment` | string | optional | 1–2000 chars |

**Response — 200 OK**

```json
{
  "success": true,
  "data": {
    "id": "77a5b3c4d5e6f7a8b9c0d1e2",
    "rating": 4,
    "title": "Good but slightly different shade",
    "comment": "Updated comment after more use.",
    "updatedAt": "2026-05-14T10:30:00.000Z"
  }
}
```

---

## 4. Uploads — 🔧 Backend will fix

### 4.1 `POST /uploads/images`

**Request**

```http
POST /uploads/images
Authorization: Bearer <token>
Content-Type: multipart/form-data; boundary=----X

------X
Content-Disposition: form-data; name="file"; filename="photo.jpg"
Content-Type: image/jpeg

<binary>
------X--
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `file` | binary | ✅ | JPG, PNG, WebP — max 5 MB |

**Response — 201 Created**

```json
{
  "success": true,
  "data": {
    "fileId": "6634a1b2c3d4e5f6a7b8c9d0",
    "imageUrl": "https://cdn.labees.com/uploads/2026/05/photo.jpg"
  }
}
```

`fileId` is the persistent reference used in subsequent issue-report bodies. `imageUrl` is for in-app preview rendering.

**Error responses**

| Status | When |
|--------|------|
| `400` | Missing `file` field, unsupported MIME type, or file > 5 MB |

---

## 5. Order Issues — 🔧 Backend will fix

Four separate sub-paths, no `type` discriminator in the body, `orderItemIndex` to identify the affected item, and `fileIds` (from `/uploads/images`) for attachments.

### 5.1 `GET /orders/{orderId}/issues` — list issues for an order

**Request**

```http
GET /orders/6634a1b2c3d4e5f6a7b8c9d0/issues
Authorization: Bearer <token>
```

**Response — 200 OK**

```json
{
  "success": true,
  "data": [
    {
      "id": "...",
      "type": "missing_item",
      "orderItemIndex": 0,
      "notes": "...",
      "fileIds": ["..."],
      "createdAt": "2026-05-14T10:00:00.000Z"
    }
  ]
}
```

---

### 5.2 `POST /orders/{orderId}/issues/missing-item`

**Request**

```http
POST /orders/6634a1b2c3d4e5f6a7b8c9d0/issues/missing-item
Authorization: Bearer <token>
Content-Type: application/json

{
  "orderItemIndex": 0,
  "notes": "The box arrived sealed but the jacket was not inside.",
  "fileIds": ["6634a1b2c3d4e5f6a7b8c9d0"]
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | integer | ✅ | Index into the order's `items[]` array |
| `notes` | string | optional | ≤ 2000 chars |
| `fileIds` | ObjectId[] | optional | 0–5 items, must be from `/uploads/images` |

**Response — 201 Created**

```json
{
  "success": true,
  "data": {
    "id": "77a5b3c4d5e6f7a8b9c0d1e2",
    "type": "missing_item",
    "orderItemIndex": 0,
    "notes": "...",
    "fileIds": ["..."]
  }
}
```

---

### 5.3 `POST /orders/{orderId}/issues/wrong-item`

**Request**

```json
{
  "orderItemIndex": 1,
  "resolution": "exchange",
  "fileIds": ["6634a1b2c3d4e5f6a7b8c9d0", "6634a1b2c3d4e5f6a7b8c9d1"]
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | integer | ✅ | Index into the order's `items[]` array |
| `resolution` | enum | ✅ | `"exchange"` \| `"refund"` |
| `fileIds` | ObjectId[] | ✅ | 1–5 items |
| `notes` | string | optional | ≤ 2000 chars |

**Response — 201 Created** — same envelope as 5.2, with `type: "wrong_item"`.

---

### 5.4 `POST /orders/{orderId}/issues/damaged-item`

**Request**

```json
{
  "orderItemIndex": 0,
  "fileIds": ["6634a1b2c3d4e5f6a7b8c9d0"],
  "notes": "The item arrived with a visible tear on the left sleeve."
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | integer | ✅ | Index into the order's `items[]` array |
| `fileIds` | ObjectId[] | ✅ | 1–5 items (photo of damage required) |
| `notes` | string | optional | ≤ 2000 chars |

**Response — 201 Created** — same envelope as 5.2, with `type: "damaged_item"`.

---

### 5.5 `POST /orders/{orderId}/issues/late-order`

**Request**

```json
{
  "notes": "It has been 7 days past the estimated delivery date."
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `notes` | string | optional | ≤ 2000 chars |

No `orderItemIndex` or `fileIds` — a late-order issue is per-order, not per-item.

**Response — 201 Created** — same envelope as 5.2, with `type: "late_order"`.

---

### 5.6 `POST /orders/{orderId}/cancel` — ✅ No change

Already aligned. Kept here for completeness.

**Request**

```json
{
  "reason": "changed_mind",
  "comments": "Optional free text."
}
```

`reason` is an enum: `changed_mind` | `found_better_price` | `ordered_by_mistake` | `delivery_too_long` | `other`.

---

## Common error envelope

All endpoints return errors in the following shape:

```json
{
  "success": false,
  "error": "Human-readable message."
}
```

The HTTP status code carries the semantic meaning (400 / 401 / 403 / 404 / 409 / 422 / 500).

---

## Rollout plan

1. Backend ships items 2–7 in a single PR against `dev`.
2. Spec (`expected-apis-endpoints.md`) is updated in the same PR to match this document.
3. Mobile and web update their clients on top of the new contract.
4. Old generic `POST /orders/:orderId/issues` will be removed in the same release — please make sure mobile/web stop calling it before the deploy window.

Let us know if anything in the agreed shapes needs to change before we cut the PR.
