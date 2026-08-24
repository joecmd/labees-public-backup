# Contract — Favorites & Follows (path-param IDs)

Source: `api-alignment-report-2.md` §2.

## `POST /users/favorites/products/{productId}`

- App change: `@Query('productId')` → `@Path('productId')` in [favorites_api_service.dart](../../../lib/features/favorite/data/apis/favorites_api_service.dart#L25-L28)
- Constants update: `addProductToFavorites` template becomes `'$basePath/products/:productId'` (Retrofit colon syntax)
- No request body
- 201 response: `{ "success": true, "message": "Product added to favorites." }`
- Errors: `404` (product not found), `409` (already in favorites)

## `POST /users/follows/brands/{brandId}`

- App change: `@Query('brandId')` → `@Path('brandId')` in [favorites_api_service.dart](../../../lib/features/favorite/data/apis/favorites_api_service.dart#L41-L44)
- Constants update: `followBrand` template becomes `'$brandsBasePath/:brandId'`
- No request body
- 201 response: `{ "success": true, "message": "Brand followed successfully." }`
- Errors: `404`, `409`

## Unchanged routes (verify only)

- `GET /users/favorites/products`
- `DELETE /users/favorites/products/{productId}`
- `GET /users/follows/brands`
- `DELETE /users/follows/brands/{brandId}`

## Repository / cubit impact

The repo method signatures (`addProductToFavorites(String productId)`, `followBrand(String brandId)`) are unchanged. Only the wire shape moves.
