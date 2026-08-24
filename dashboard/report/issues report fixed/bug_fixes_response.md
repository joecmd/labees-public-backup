# Bug Fixes Response — July 4, 2025

Hi team, all three reported issues have been investigated and fixed. Here's the breakdown:

---

## 1. Brand Creation — "User can't have more than one brand"

**Status**: ✅ Fixed

**What was wrong**: The brand creation endpoint was restricted to admin-only access. This meant the admin's own user ID was being set as the brand owner. Once the admin created one brand, any subsequent creation attempt would fail with "Brand owner can only create one brand" — because the system thought the admin was trying to create a second brand for themselves.

**What changed**: The endpoint now allows both `brand_owner` and `admin` roles to create a brand. When a brand owner creates a brand, their own user ID is correctly set as the owner.

**How it works now**:
1. Admin creates a user with the `brand_owner` role
2. The brand owner logs in and calls `POST /brands` with their auth token
3. The brand is created under their user ID — one brand per brand owner

---

## 2. Image URL — `undefined` in the URL

**Status**: ✅ Fixed

**What was wrong**: The `API_URL` environment variable was not configured on the server, so the upload endpoint was generating URLs like `undefined/api/v1/files/serve/...`.

**What changed**: 
- The server now validates that `API_URL` is set. If it's missing, the upload will return a clear error instead of a broken URL.
- `API_URL` has been configured on the server.

**How to provide the image URL when creating a brand**:
- Upload the file via `POST /api/v1/files/upload`
- The response will return a **full URL** in the `url` field:
  ```json
  {
    "id": "6a47c05f7898cb6c64a4b7e8",
    "url": "https://<server-domain>/api/v1/files/serve/general/6a47c05f7898cb6c64a4b7e8.jpg"
  }
  ```
- Use that full URL as-is when passing `logoUrl` or `coverUrl` to the brand creation endpoint. **Do not** manually prepend a base URL — the upload response already includes it.

> **Note**: The upload endpoint returns `{ id, url }`. If you're seeing `{ fileId, imageUrl }`, please double-check you're calling `POST /api/v1/files/upload` with the field name `file`.

---

## 3. Product Details — Only English name returned with `localized=false`

**Status**: ✅ Fixed

**What was wrong**: The `localized` query parameter was being ignored on the product detail endpoint. Internally, it was always treating the request as `localized=true`, which returns only a single language string.

**What changed**: The endpoint now correctly reads and respects the `localized` query parameter.

**How it works now**:

- **For editing (get both languages)**: `GET /products/{id}` or `GET /products/{id}?localized=false`
  ```json
  {
    "name": {
      "en": { "name": "Product Name" },
      "ar": { "name": "اسم المنتج" }
    },
    "description": {
      "en": { "name": "Description" },
      "ar": { "name": "الوصف" }
    }
  }
  ```

- **For display (single language)**: `GET /products/{id}?localized=true` (uses `Accept-Language` header to pick language, defaults to English)
  ```json
  {
    "name": "Product Name",
    "description": "Description"
  }
  ```

---

## 4. Brand Categories Not Affected by Product Categories

**Status**: ❌ Not a bug

This is actually working as designed. The flow is **categories-first, products-second** — here's how it works:

**Step 1 — Assign main categories to the brand**:
When creating or updating a brand, you assign the main categories (level 0) that this brand is allowed to sell in. For example, assign "Accessories" and "Clothing" to the brand.

**Step 2 — Create products under allowed categories only**:
When creating a product for the brand, the API validates that the product's category belongs to one of the brand's assigned main categories. If you try to create a product with a category that hasn't been assigned to the brand, you'll get:

```json
{
  "success": false,
  "error": "Category is not allowed for this brand. Assign the main category to the brand first."
}
```

**Step 3 — Subcategories are automatically covered**:
If you assign "Accessories" (level 0) to the brand, you can create products in any subcategory under "Accessories" (e.g., "Bags", "Watches") — the API resolves the subcategory to its parent main category and checks against the brand's allowed list.

**In short**: Categories must be assigned to the brand **before** products can be created in those categories. Products don't auto-add categories to the brand — it's the other way around.

---

Let me know if you run into anything else.
