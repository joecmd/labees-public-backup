# Contract: Products CRUD

Base: `/api/v1`. Auth: GET public; POST/PUT/DELETE `brand_owner | admin`.

## Create — `POST /products`
```json
{
  "name": { "en": {"name":"Classic T-Shirt"}, "ar": {"name":"تيشيرت كلاسيكي"} },
  "description": { "en": {"name":"…"}, "ar": {"name":"…"} },
  "originalPrice": 150,
  "discount": 10,
  "discountType": "percentage",
  "brandId": "…",
  "categoryId": "…",
  "images": ["https://…front.jpg"],
  "variants": [ { "size":"M","color":"Navy Blue","colorHex":"#001F5B","price":150,"stock":50,"imagePaths":["…"] } ]
}
```
Note: dashboard sends `discount: 0`, `discountType: "percentage"` (no discount UI); single price → `originalPrice`; `brandId` from `BrandService`.

## Get / Update / Delete — `GET|PUT|DELETE /products/{productId}`
PUT body: all fields optional (partial update).

### Response (GET/POST/PUT)
```json
{ "data": { "id":"…", "name":{…}, "description":{…}, "originalPrice":150, "discount":10, "discountType":"percentage", "price":135, "brandId":"…", "categoryId":"…", "images":[…], "variants":[…], "createdAt":"…", "updatedAt":"…" } }
```

## Variants — `POST|PUT|DELETE /products/variants` (brand_owner | brand_member)
Create body: `{ "productId":"…", "variant": { size, color, colorHex, stock, sku } }` — existing models conform.

### Dashboard binding
- `CreateProductRequestModel` rebuilt (localized name/description, originalPrice, discount, discountType, brandId, images, variants).
- New `UpdateProductRequestModel` (`includeIfNull:false`) for PUT.
- `ProductDetailModel` rebuilt (localized name/description, pricing fields, brandId, categoryId, images, variants).
- `add_product_general_info_card.dart`: add AR name + AR description fields.
- `products_cubit.dart`: add AR controllers, build localized payload, map detail back to controllers, use update model for edits.
