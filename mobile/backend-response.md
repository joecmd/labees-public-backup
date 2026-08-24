# API Alignment — Client Response
**Date:** 2026-05-12
**In response to:** `api-alignment-report.md`

---

Thanks for the thorough report — really appreciated. Below is our response to each item, along with who should action it and why.

---

## Legend

| Symbol | Meaning |
|--------|---------|
| ✅ | Agreed / No action needed |
| 🔧 | Needs a fix — action owner noted |
| 🤝 | Architectural agreement reached |

---

## 1. Notifications

### 1.2 / 1.3 / 1.5 — `PUT` vs `PATCH` — ✅ Agreed

`PATCH` is semantically more correct for partial updates. We'll update the spec on our side to reflect this. No changes needed from you.

---

## 2. Favorites

### 2.2 `POST /users/favorites/products` — 🔧 Please fix on your side

| | Spec | Codebase |
|-|------|----------|
| **Path** | `/users/favorites/products/{productId}` | `/users/favorites/products` |
| **productId location** | URL path param | JSON request body |

The spec and the client have `productId` in the URL path, which is the standard REST convention for this pattern — and it's already consistent with how `DELETE /users/favorites/products/{productId}` works on both sides. Moving it to the body breaks that symmetry. Please restore the path param.

---

### 2.5 `POST /users/follows/brands` — 🔧 Please fix on your side

Same situation as above. `brandId` belongs in the URL path to stay consistent with `DELETE /users/follows/brands/{brandId}`.

---

## 3. Product Reviews

### 3.2 `POST /products/{productId}/reviews` — 🔧 Please fix on your side

| Field | Spec | Codebase | Status |
|-------|------|----------|--------|
| `rating` | ✅ Required | ✅ Required | ✅ |
| `title` | ✅ Required | ❌ Not present | ❌ Missing |
| `comment` | ✅ Required | ⚠️ Optional | ⚠️ |

The `title` field is already in the mobile UI with a required validator, and it's part of the web implementation as well. Removing it client-side would mean a UX change in two places. Please add `title` as a required field and make `comment` required on create.

---

### 3.3 `PATCH /products/{productId}/reviews/{reviewId}` — 🔧 Please fix on your side (body only)

| Field | Spec | Codebase | Status |
|-------|------|----------|--------|
| `rating` | Optional | Optional | ✅ |
| `title` | Optional | ❌ Not present | ❌ Missing |
| `comment` | Optional | Optional | ✅ |

Same as above — `title` needs to be accepted in the update body as well. The method change from `PUT` to `PATCH` is fine and we'll update the spec.

---

## 4. Order Issues

### 5.1 `POST /uploads/images` — 🔧 Please fix on your side + one addition needed

| | Spec | Codebase | Status |
|-|------|----------|--------|
| **Field name** | `file` | `image` | ❌ Mismatch |
| **Response: `imageUrl`** | ✅ | ✅ | ✅ |
| **Response: `fileId`** | ❌ Not in spec | ✅ Needed now | 🆕 New requirement |

Two things here:

1. Please rename the multipart field back to `file` — the client already sends it as `file` per the spec.
2. Since we're adopting `fileIds` in the issue report bodies (see below), the upload response needs to return **both** `fileId` and `imageUrl`. We still need the URL to render the image preview in the app. Please update the response to:

```json
{
  "success": true,
  "data": {
    "fileId": "<ObjectId>",
    "imageUrl": "https://..."
  }
}
```

---

### 5.3 – 5.7 Order Issue Sub-paths — 🤝 Architectural Agreement

We'll go with the `orderItemIndex` + `fileIds` model. Note that this requires UX changes on our end — the current screens collect free-text item names and brand info, so we'll need to replace those with an item picker populated from the order's item list. We'll handle that on our side.

We'd like to keep **the 4 separate sub-paths** rather than the generic `POST /orders/:orderId/issues` endpoint.

**Agreed request bodies going forward:**

#### `POST /orders/{orderId}/issues/missing-item`
```json
{
  "orderItemIndex": 0,
  "notes": "Optional notes",
  "fileIds": ["<ObjectId>"]
}
```

#### `POST /orders/{orderId}/issues/wrong-item`
```json
{
  "orderItemIndex": 1,
  "resolution": "exchange",
  "fileIds": ["<ObjectId>", "<ObjectId>"]
}
```

#### `POST /orders/{orderId}/issues/damaged-item`
```json
{
  "orderItemIndex": 0,
  "fileIds": ["<ObjectId>"],
  "notes": "Optional notes"
}
```

#### `POST /orders/{orderId}/issues/late-order`
```json
{
  "notes": "Optional notes"
}
```

> Note: `type` is no longer needed in any body since each sub-path already identifies the issue type.

---

## Summary

| # | Endpoint | Action | Owner |
|---|----------|--------|-------|
| 1 | `PATCH /notifications/...` (3 routes) | Update spec to say `PATCH` | **Us** |
| 2 | `POST /users/favorites/products/{productId}` | Restore `productId` to URL path | **Backend** |
| 3 | `POST /users/follows/brands/{brandId}` | Restore `brandId` to URL path | **Backend** |
| 4 | `POST /products/{productId}/reviews` | Add `title` (required), make `comment` required | **Backend** |
| 5 | `PATCH /products/{productId}/reviews/{reviewId}` | Add `title` (optional); method change ✅ | **Backend** |
| 6 | `POST /uploads/images` | Rename field to `file`; return `fileId` + `imageUrl` | **Backend** |
| 7 | Order issue sub-paths (4 routes) | Keep separate sub-paths; adopt `orderItemIndex` + `fileIds` bodies | **Backend** |
