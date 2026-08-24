# Contract: Categories CRUD

Base: `/api/v1`. Localized `content` envelope: `{ en: { name, description }, ar: { name, description } }`.

## List — `GET /categories` (public)
Query: `page`, `limit`. Response: `{ data: { categories: [Category], pagination } }`.

## Get by id — `GET /categories/{categoryId}` (public)

## Create — `POST /categories` (admin | super_admin)
```json
{ "slug": "womens-fashion", "content": { "en": {"name":"…","description":"…"}, "ar": {"name":"…","description":"…"} }, "parentId": "…optional", "sortOrder": 0 }
```

## Update — `PUT /categories/{categoryId}` (admin | super_admin)
All fields optional: `slug`, `content`, `isActive`, `sortOrder`.

## Delete — `DELETE /categories/{categoryId}` (admin | super_admin)

### Category object
```json
{ "id":"…", "slug":"…", "content":{…}, "parentId":"…", "sortOrder":0, "isActive":true }
```

### Dashboard binding
- `categories_api.dart`: drop `/admin/categories`; use `/categories`.
- `categories_api_service.dart`: `POST /categories`, `PUT /categories/{categoryId}`, `DELETE /categories/{categoryId}`; remove awaiting-backend TODOs.
- `CategoryModel.content: CategoryContent?`; `parent` → `parentId`.
- `CreateCategoryRequestModel` + `sortOrder`; `UpdateCategoryRequestModel` + `isActive`, `sortOrder`.
