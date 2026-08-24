# Phase 1 Data Model: Contract v5 Alignment

Corrected Dart model shapes for the four areas. All response/request models use `@JsonSerializable`; update models use `includeIfNull: false`. Localized envelopes reuse the existing shared models. New shared models live in `lib/core/network/models/`.

## Shared / Core Models

### Reused (no change)
- **`BrandName { en: BrandNameLocale?, ar: BrandNameLocale? }`** and **`BrandNameLocale { name: String?, description: String? }`** — `core/network/models/brand_name_model.dart`. Used for brand name/description and product name/description.
- **`CategoryContent { en: CategoryLocaleContent?, ar: CategoryLocaleContent? }`** and **`CategoryLocaleContent { name: String?, description: String? }`** — `core/network/models/category_content_model.dart`. Used for category `content`.
- **`UploadApiResponse { success: bool?, data: UploadResponseData? }`**, **`UploadResponseData { fileId: String, url: String }`** — unchanged.

### New (core/network/models/)
- **`BrandContact`**: `phone: String?`, `email: String?`, `whatsapp: String?`.
- **`BrandLocation`**: `address: String?`, `city: String?`, `country: String?`, `coordinates: BrandCoordinates?`.
- **`BrandCoordinates`**: `lat: double?`, `lng: double?`.
- **`SocialLink`**: `platform: String`, `url: String`.

### New enum (core/helpers/constants.dart)
```dart
enum DiscountType {
  @JsonValue('percentage') percentage,
  @JsonValue('fixed') fixed,
}
```

## Category

### `CategoryModel` (response) — `features/categories/data/models/category_model.dart`
> **CORRECTION (per maintainer):** the response is **localized server-side** — the client sends its locale and the API returns `content` as a single already-localized `String?`, and `parent` (not `parentId`). The bilingual `{en,ar}` envelope is **request-only**. The response model therefore stays UNCHANGED.

| Field | Type | Notes |
|---|---|---|
| id | String | |
| slug | String | |
| content | `String?` | localized server-side (unchanged) |
| imageUrl | String? | keep |
| parent | String? | unchanged |
| level | int | default 0 |
| isActive | bool? | |
| sortOrder | int? | |
| createdAt / updatedAt | DateTime? | |

Display rule (FR-008): screens read `content` directly (already localized), fallback to `slug`.

### `CreateCategoryRequestModel`
`content: CategoryContent` (required), `slug: String` (required), `parentId: String?`, `sortOrder: int?` (**added**).

### `UpdateCategoryRequestModel` (`includeIfNull: false`)
`content: CategoryContent?`, `slug: String?`, `isActive: bool?` (**added**), `sortOrder: int?` (**added**).

## Product

### `CreateProductRequestModel` — rebuilt
| Field | Type | Notes |
|---|---|---|
| name | `BrandName` | localized `{en:{name},ar:{name}}` |
| description | `BrandName` | localized |
| originalPrice | double | from single price input |
| discount | num | default `0` |
| discountType | `DiscountType` | default `percentage` |
| brandId | String | from `BrandService` |
| categoryId | String | selected subcategory |
| images | `List<String>` | uploaded URLs (renamed from `imageUrls`) |
| variants | `List<ProductVariantPayload>?` | size, color, colorHex, price, stock, imagePaths |

### `UpdateProductRequestModel` (NEW, `includeIfNull: false`)
All fields optional: `name?`, `description?`, `originalPrice?`, `discount?`, `discountType?`, `categoryId?`, `images?`, `variants?`.

### `ProductDetailModel` — response
> **CORRECTION (per maintainer):** like categories, the response is **localized server-side** — `name`/`description` come back as single localized `String?`, NOT the bilingual object. Only requests use `BrandName`. The model keeps the working fields and adds new optional ones (tolerant of both `images`/`imageUrls` and `categoryId`/`category`).

| Field | Type | Notes |
|---|---|---|
| id | String | |
| name | `String?` | localized server-side (unchanged) |
| description | `String?` | localized server-side (unchanged) |
| originalPrice | double? | **added** |
| discount | num? | **added** |
| discountType | `DiscountType?` | **added** |
| price | double? | backend-computed (kept) |
| categoryId | String? | **added** (read `categoryId ?? category?.id`) |
| category | `ProductCategoryRef?` | kept for tolerance |
| images | `List<String>?` | **added** (read `images ?? imageUrls`) |
| imageUrls | `List<String>?` | kept for tolerance |
| variants | `List<ProductVariantModel>?` | existing model |
| createdAt / updatedAt | DateTime? | |

Edit-mode mapping (cubit): seed the **active-locale** name/description controller from the localized `name`/`description` string (other locale empty); `priceController` from `originalPrice` (fallback `price`); `selectedCategoryId` from `categoryId ?? category?.id`; `uploadedImageUrls` from `images ?? imageUrls`. On save, empty locales are omitted so the un-prefilled language isn't wiped.

## Brand (Create — users feature)

### `BrandCreateRequestModel` — `features/users/data/models/brand_create_request_model.dart`
Existing: `name: BrandName`, `description: BrandName?`, `logoUrl: String?`, `categoryIds: List<String>`.
**Added**: `contact: BrandContact?`, `location: BrandLocation?`, `socialLinks: List<SocialLink>?`.
(AR name optional — EN required; existing convention retained.)

## Brand (Store profile — store feature)

### `UpdateBrandRequestModel` (`includeIfNull: false`)
Existing: `name?`, `description?`, `imageUrl?`, `logoUrl?`, `coverUrl?`, `categoryIds?`.
**Added**: `contact: BrandContact?`, `location: BrandLocation?`, `socialLinks: List<SocialLink>?`.

### `BrandDetailModel` / `BrandModel` — rebuilt localized
| Field | Type | Notes |
|---|---|---|
| id | String | |
| name | `BrandName?` | **changed** from String |
| description | `BrandName?` | **changed** from String |
| imageUrl | String? | (also logoUrl/coverUrl tolerated) |
| categoryIds | `List<String>?` | **added** |
| contact | `BrandContact?` | **added** |
| location | `BrandLocation?` | **added** |
| socialLinks | `List<SocialLink>?` | **added** |
| owner | String? | |
| createdAt / updatedAt | DateTime? | |

## Validation Rules (from spec)
- Product create requires: EN name non-empty, valid price > 0, collection + subcategory selected (existing cubit guards retained), brandId resolved.
- Category create requires: slug + EN name.
- Removing a brand category with assigned products → backend 422 → surface message via dialog (Principle VIII Pattern 2), preserve edits (FR-019).
- Optional objects (contact/location/social) omitted entirely when empty.

## State Transitions
No new lifecycle states. Existing Cubit triads (`[action]Loading/Success/Error`) are reused for create/update/delete in each feature Cubit (products, categories, store, users).
