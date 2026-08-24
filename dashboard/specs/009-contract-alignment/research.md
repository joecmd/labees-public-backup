# Phase 0 Research: Contract v5 Alignment

All "NEEDS CLARIFICATION" items were resolved during `/speckit.clarify` (4 questions). This document records the resulting technical decisions and the contract-vs-code gap analysis that drives them.

## Decision 1 — Image upload multipart field name

- **Decision**: Send the file under multipart field name `image`.
- **Rationale**: Contract v5 §UPLOADS states `POST /uploads/images` accepts `multipart/form-data` with field `image`. The working tree currently sends `file` (a regression vs. the committed `image`), which the backend rejects.
- **Change**: `lib/core/network/upload_api_service.dart` → `@Part(name: 'image')`.
- **Alternatives considered**: Keep `file` and ask backend to accept both — rejected; contract is the source of truth and the committed value was already correct.

## Decision 2 — Reuse existing localized envelope models

- **Decision**: Reuse `BrandName`/`BrandNameLocale` (`core/network/models/brand_name_model.dart`) and `CategoryContent`/`CategoryLocaleContent` (`core/network/models/category_content_model.dart`) for all `{ en: {...}, ar: {...} }` envelopes.
- **Rationale**: Both already model `{ en, ar }` with `name`+`description` locale objects — exactly the contract shape for category `content`, brand `name`/`description`, and product `name`/`description`. Product name/description use `{ <locale>: { name } }`; `BrandNameLocale` carries an optional `description` that simply stays null. Reuse satisfies Principle X (no duplicate models).
- **Alternatives considered**: New per-feature localized models — rejected (duplication; cross-feature inconsistency).

## Decision 3 — Product pricing & discount

- **Decision**: The single price input maps to `originalPrice`; send `discount: 0` and `discountType: percentage`. No discount-editing UI. `discountType` is a `DiscountType` enum in `constants.dart`.
- **Rationale**: Clarification Q3. Keeps issues-only scope; produces a contract-valid payload immediately. Constitution V mandates finite string sets be enums with `@JsonValue`.
- **Enum**: `enum DiscountType { @JsonValue('percentage') percentage, @JsonValue('fixed') fixed }`.
- **Alternatives considered**: Add full discount UI (B/C) — rejected as scope expansion beyond the reported issue.

## Decision 4 — Social link platform derivation

- **Decision**: For the single social/location URL, derive `platform` from the URL host (e.g. `instagram.com` → `instagram`, `tiktok.com` → `tiktok`, `facebook.com` → `facebook`); fall back to `other` for unknown hosts. Emit a `{ platform, url }` entry only when a non-empty URL is present.
- **Rationale**: Clarification Q4. Contract `socialLinks` entries require `{ platform, url }`; omitting `platform` risks rejection so the URL silently fails to persist. `platform` is a free-form string in the contract, so a host-derived value is valid.
- **Alternatives considered**: Constant `website` (B) — less informative; omit entirely (C) — drops user data.

## Decision 5 — Partial updates for product & brand

- **Decision**: Add dedicated update request models with `@JsonSerializable(includeIfNull: false)` so only changed fields are sent (`UpdateProductRequestModel`; existing `UpdateBrandRequestModel` already uses this and is extended).
- **Rationale**: Contract marks PUT bodies "all fields optional". Sending nulls could wipe server-side data. Mirrors the existing `UpdateBrandRequestModel`/`UpdateCategoryRequestModel` pattern.
- **Alternatives considered**: Reuse the create model for updates (current product behavior) — rejected; forces full payloads and risks overwrites.

## Decision 6 — Contact / Location / Social field mapping (best-effort)

- **Decision**: Map only the fields the UI collects into the contract objects; omit sub-fields with no input (`city`, `country`, `coordinates`, `whatsapp`). Wire the currently-static store-profile Contact & Location section to controllers.
- **Rationale**: Clarification Q2. All these objects/sub-fields are optional in the contract, so partial objects are valid; avoids a UI redesign (Principle VII).
- **Shared models**: `BrandContact {phone,email,whatsapp}`, `BrandLocation {address,city,country,coordinates{lat,lng}}`, `SocialLink {platform,url}` placed in `core/network/models/` (shared by users + store features).

## Decision 7 — Categories CRUD endpoints

- **Decision**: Point CRUD at `POST /categories`, `PUT /categories/{categoryId}`, `DELETE /categories/{categoryId}`; remove the `/admin/categories` paths and the awaiting-backend TODOs. Model `content` becomes `CategoryContent`; parent field read as `parentId`. Create adds optional `sortOrder`; update adds optional `isActive` + `sortOrder`.
- **Rationale**: Contract v5 §CATEGORIES confirms these routes (auth `admin | super_admin`) and the localized `content` shape.
- **Alternatives considered**: None — the old `/admin/categories` routes do not exist in the backend.

## Decision 8 — Product create `brandId` source

- **Decision**: Use the authenticated vendor's brand id from the existing `BrandService` (already injected into `ProductsCubit`, read at `products_cubit.dart:60`). Include `brandId` in the create payload.
- **Rationale**: The product flow is vendor-scoped (`/vendor/add-product`); the brand id is already available. No new dependency.
- **Alternatives considered**: Add an admin brand-picker — out of scope (admin product creation not in the reported issues).

## Gap Analysis Summary (code → contract)

| Area | Current | Contract v5 | Action |
|---|---|---|---|
| Upload | field `file` | field `image` | rename part |
| Category model | `content: String?`, `parent` | `content: {en,ar}{name,desc}`, `parentId` | retype + rename |
| Category CRUD | `/admin/categories` | `/categories[/{id}]` | re-point endpoints |
| Category update req | content, slug | + `isActive`, `sortOrder` | add fields |
| Product create req | flat name/price/desc/categoryId/imageUrls | localized name/desc, originalPrice, discount, discountType, brandId, images, variants | rebuild model |
| Product update | reuses create model | partial PUT | new update model |
| Product detail | `name/description: String`, `price` | localized name/desc, originalPrice/discount/discountType/price, brandId, categoryId, images, variants | rebuild model |
| Brand create req | name, description, logoUrl, categoryIds | + contact, location, socialLinks | add fields |
| Brand update req | name, desc, image/logo/cover, categoryIds | + contact, location, socialLinks | add fields |
| Brand/detail model | `name/description: String` | localized + categoryIds, contact, location, socialLinks | rebuild model |

## Constitution re-check (post-research)

No new violations introduced. The `DiscountType` enum lives in `constants.dart` (Principle V). Shared contact/location/social models live in `core/` (Principle I/X). All endpoints continue to use `DioClient`-provided `Dio` (Principle X).
