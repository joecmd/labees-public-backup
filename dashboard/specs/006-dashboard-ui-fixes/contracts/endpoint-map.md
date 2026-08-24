# Contract: FR → API Endpoint Map

Endpoints sourced from `report/used/mobile-dashboard-api-contracts v4.0.md` (binding). Base: `/api/v1`.

| FR(s) | Screen / behavior | Method & Endpoint | Notes |
|-------|-------------------|-------------------|-------|
| FR-001, FR-002 | Create Customer / Admin | `POST /admin/users` | body `role: "customer" | "admin"` |
| FR-003 | Create Vendor (+brand) | `POST /admin/brand-owners` then `POST /brands` | brand `categoryIds` from selected main categories (FR-005) |
| FR-005, FR-007 | Section options (platform main categories) | `GET /categories` | filter level 0 (main) |
| FR-006 | "Manage categories" nav | — (route to `CategoriesManagementScreen`) | no API |
| FR-008, FR-009 | Server-side search/filter | query params on list endpoints | `GET /admin/users`, `GET /admin/orders`, `GET /products`, `GET /brands/:brandId/products`, issues endpoints |
| FR-010, FR-011, FR-012 | Process Returns (admin) data/search/filter | `GET /admin/orders/issues` | supports `status`, `type` filters |
| FR-013 | Process Returns (vendor) | `GET /brands/:brandId/issues` | **correct vendor endpoint**; `status`/`type` filters |
| FR-010 | Return detail | `GET /orders/:orderId/issues/:issueId` | bind detail card |
| (returns action) | Update issue status | `PATCH /orders/:orderId/issues/:issueId/status` | shared admin/vendor |
| FR-014..FR-018 | Customer Details | `GET /admin/customers/:customerId` (+ `/stats`, `/orders`) ; save → `PUT /admin/customers/:customerId` | gender editable in save body |
| FR-017 | Order row → order details | `GET /admin/orders/:orderId` | navigation target |
| FR-019..FR-023 | Vendor Details | `GET /admin/brand-owners/:brandOwnerId` (+ `/stats`, `/revenue`) ; save → `PUT /admin/brand-owners/:brandOwnerId` (+ `PUT /brands/:brandId` if brand fields) | revenue feeds performance graph (FR-021) |
| FR-022 | Vendor product row → add/edit product | `GET /products/:productId` | navigation target |
| FR-024..FR-027 | Vendor Products screen | `GET /brands/:brandId/products` or `GET /products` | AppTable + pagination + server search; stock status → out-of-stock |
| FR-028, FR-029, FR-030 | Add/Edit Product | `POST /products` / `PUT /products/:productId`; categories via `GET /categories` | collection=main category → category=subcategory |
| FR-031, FR-032 | Reviews product list | `GET /brands/:brandId/products` (or `GET /products`) | AppTable + search |
| FR-033 | Product reviews | `GET /products/:productId/reviews` | paginated |
| FR-034, FR-035 | Store Profile sections + section products | `GET /brands/:brandId/categories` ; products via `GET /brands/:brandId/products` (by category) | sections = assigned main categories |
| FR-036 | Add section (assign main category) | `PUT /brands/:brandId` (categoryIds) | options from `GET /categories` |
| FR-037 | Product "View details" | `GET /products/:productId` | navigation target |
| FR-038, FR-039, FR-040 | Edit Store Profile | `GET /brands/me` / `PUT /brands/:brandId` ; main categories as sections | remove Assigned-categories section; sections behave like Add New User |
| FR-041 | Dashboard greeting name | `GET /users/profile` | signed-in user |
| FR-042, FR-043, FR-044 | Dashboard chart | `GET /admin/dashboard/sales-chart` / `GET /vendor/dashboard/sales-chart` | real values; relative maxY; no overshoot; static "Monthly" |
| FR-045 | Vendor Order Details actions | `PATCH /brands/:brandId/orders/:orderId/status` | mirror admin update/reject |
| FR-046, FR-047 | Login lang toggle / comment links | — | easy_localization context.setLocale; no API |
| FR-048, FR-049 | Sidebar logo / profile | `GET /users/profile` for profile data; logo is asset | colorFilter on SVG |
| FR-050 | Comment System Settings | — | UI-deferral comment-out |
| FR-051 | Comment Address section | — (uncalls `GET /addresses`) | UI-deferral comment-out |

## Service-layer impact (Retrofit, Principle X)

Add query params / methods to existing services only (no new `Dio`):
- `users_api_service`: `createUser`, `updateCustomer`, `updateBrandOwner`, search params on customers/orders lists.
- `returns_api_service`: vendor `GET /brands/:brandId/issues`; `status`/`type` + search params.
- `products_api_service`: search/filter params; ensure create/update/detail present.
- `store_api_service`: brand categories read + `PUT /brands` categoryIds.
- `reviews_api_service`: products list + product reviews (present).
- `vendor_orders_api_service`: status PATCH for update/reject.
- `categories_api_service`: `GET /categories` (main + sub) reused by users/store/products.
