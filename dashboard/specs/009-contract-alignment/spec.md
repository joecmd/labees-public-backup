# Feature Specification: Align Categories, Products, Brand & Upload with API Contract v5

**Feature Branch**: `009-contract-alignment`  
**Created**: 2026-06-27  
**Status**: Draft  
**Input**: User description: "Use the new backend API contract (mobile-dashboard-api-contracts_v5.md) as the source of truth to fix the four dashboard areas that were failing against the backend — categories CRUD, product CRUD, brand creation + store profile, and image upload. Scope is limited to the issues raised in `endpoints issues.docx`. Skip issues already resolved backend-side (order-history search, vendor issues endpoint)."

## Context & Scope

The dashboard previously integrated against an earlier, partly-mocked backend. The backend team has since shipped real implementations and published contract **v5**. Four areas the team flagged in `endpoints issues.docx` now behave differently from what the dashboard sends/expects, so they fail in production:

1. **Categories CRUD** — admins cannot create, update, or delete categories.
2. **Product CRUD** — vendors/admins cannot create or update products correctly.
3. **Brand creation + Store profile** — store identity, contact, location, and social links are collected in the UI but never reach the backend; brand category assignment had no effect.
4. **Image upload** — uploading images (avatar, brand logo, product images) fails.

**In scope**: Only the four areas above, aligned strictly to contract v5.

**Out of scope** (do NOT change, even if they technically differ from the contract):

- Order-history / order-list / issues **search** params — already fixed backend-side.
- The **vendor issues endpoint** (`/brands/:brandId/issues`) — already fixed backend-side.
- Any other dashboard feature (auth, dashboards, orders, returns, reviews, addresses, settings, users/vendor listing, customer details) that was not named in the issues report.

## Clarifications

### Session 2026-06-27

- Q: How should the product form capture bilingual name/description (contract requires `en`+`ar`)? → A: Add dedicated Arabic name + description fields to the product form (full bilingual UI, matching the store-profile pattern).
- Q: How complete should the brand contact/location/social inputs be vs. the richer contract objects? → A: Best-effort map existing UI fields (phone, email, address, social URL) into the contract objects and omit sub-fields that have no UI input (city, country, coordinates, whatsapp, per-link platform); wire up the currently-static store-profile Contact & Location section to controllers.
- Q: How should product pricing/discount be captured given the form has a single price field? → A: Treat the single field as `originalPrice`, send `discount: 0` and a default `discountType` of `percentage`; no discount-editing UI is added.
- Q: The single social/location URL must become a valid `socialLinks` entry (`{platform, url}`) — how is `platform` set? → A: Auto-derive `platform` from the URL host (e.g. instagram.com → `instagram`); fall back to `other` when the host is unknown.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Image upload works everywhere (Priority: P1)

As an admin or vendor, when I upload an image (user/brand logo, store cover, or product photo), the upload succeeds and the returned URL can be attached to the target resource.

**Why this priority**: Every other story depends on it — brand logos, product images, and avatars all require a successful upload first. It is also the smallest, highest-leverage fix.

**Independent Test**: Pick any image from the brand-create or product-create flow; confirm the upload returns a URL and no error, then confirm that URL is what gets saved on the resource.

**Acceptance Scenarios**:

1. **Given** I am authenticated, **When** I upload a JPG/PNG/WEBP image, **Then** the request is accepted by the backend and a usable image URL is returned.
2. **Given** an upload succeeded, **When** I save the parent resource (brand/product/profile), **Then** the previously returned URL is persisted on that resource.

---

### User Story 2 - Admin manages categories (CRUD) (Priority: P1)

As an admin, I can list, create, update, and delete categories from the Categories Management screen, including bilingual (English + Arabic) name and description.

**Why this priority**: Category management was entirely non-functional (wrong endpoints) and categories are a prerequisite for assigning products and brands.

**Independent Test**: From the Categories Management screen, create a category with EN+AR content, see it in the list, edit it, then delete it — all without errors.

**Acceptance Scenarios**:

1. **Given** I am an admin on the Categories screen, **When** I create a category with a slug and EN/AR name+description, **Then** the category is created and appears in the list.
2. **Given** an existing category, **When** I update its content, active state, or sort order, **Then** the changes persist and are reflected on reload.
3. **Given** an existing category, **When** I delete it, **Then** it is removed from the list.
4. **Given** the category list loads, **When** the backend returns localized content objects, **Then** the screen displays the name/description for the current app locale (EN or AR).

---

### User Story 3 - Vendor/Admin manages products (CRUD) (Priority: P1)

As a vendor (or admin), I can create and update products with bilingual name/description, pricing (original price + discount), category, brand, images, and variants.

**Why this priority**: Product creation/editing is a core vendor workflow and was sending a flat, incompatible payload.

**Independent Test**: Create a product with EN/AR name+description, an original price, a discount, a category, at least one image, and one variant; confirm it saves and re-opens with all fields intact; then edit a field and confirm it persists.

**Acceptance Scenarios**:

1. **Given** I am on the Add Product screen, **When** I submit a product with bilingual name/description, original price, discount + discount type, category, brand, images, and variants, **Then** the product is created and the response reflects the computed price.
2. **Given** an existing product, **When** I update one or more fields, **Then** only the changed fields are sent and the update succeeds.
3. **Given** a product detail loads, **When** the backend returns localized name/description and pricing fields, **Then** the screen renders the locale-appropriate text and correct price/discount.
4. **Given** I add, edit, or remove a variant, **When** I save, **Then** the variant change is persisted.

---

### User Story 4 - Brand creation captures full store identity (Priority: P2)

As an admin creating a new vendor + brand (Add New User flow), the store's visual identity, bilingual name/description, contact info, location, and social links I enter are all sent to and stored by the backend, and the brand's allowed categories are assigned.

**Why this priority**: The Add New User form already collects contact/location/social fields, but they had no place in the request and were silently dropped.

**Independent Test**: Create a brand via Add New User with logo, EN/AR name, contact (phone/email/whatsapp), location (address/city/country/coordinates), social links, and selected categories; confirm the created brand reflects all of them.

**Acceptance Scenarios**:

1. **Given** I fill the store info section, **When** I create the brand, **Then** name, description, logo URL, contact, location, social links, and category IDs are all included in the request and stored.
2. **Given** I assign main categories to the brand, **When** the brand is created, **Then** those category IDs are persisted on the brand.

---

### User Story 5 - Vendor edits store profile (Priority: P2)

As a vendor, I can view and update my store profile — bilingual name/description, logo/cover image, contact, location, social links, and allowed categories — and the changes persist.

**Why this priority**: Store profile editing previously could not round-trip contact/location/social data, and category assignment "had no effect."

**Independent Test**: Open Edit Store Profile, change contact/location/social/category fields, save, reload, and confirm the values persisted.

**Acceptance Scenarios**:

1. **Given** I am on Edit Store Profile, **When** I update contact, location, or social links, **Then** the changes are sent as the contract-defined objects and persist on reload.
2. **Given** I change the brand's assigned categories, **When** I save, **Then** the new category assignment takes effect (no longer a no-op).
3. **Given** I remove a category that still has products assigned, **When** I save, **Then** the backend rejects it with a business-rule error (422) and I see a meaningful message.
4. **Given** the store profile loads, **When** the backend returns localized name/description and the contact/location/social objects, **Then** the screen displays them for the current locale.

---

### Edge Cases

- **Upload field name mismatch**: If the upload sends the wrong multipart field name, the backend rejects it — the dashboard MUST use the exact field name the contract specifies.
- **Localized content rendering**: When only one locale (e.g. EN) is provided, the other locale may be empty/absent — the UI must not crash and should fall back gracefully.
- **Partial product update**: Sending only changed fields must not wipe unspecified fields server-side.
- **Category removal conflict**: Removing a brand category with existing products must surface the 422 message rather than failing silently.
- **Empty/optional contact/location/social**: These objects are optional; omitting them must not break create/update.
- **Discount handling**: A product with zero/no discount must compute and display price correctly.

## Requirements *(mandatory)*

### Functional Requirements

**Image Upload**

- **FR-001**: The image upload request MUST use the exact multipart field name defined by contract v5 for `POST /uploads/images` so the backend accepts the file and returns `{ fileId, url }`.
- **FR-002**: Flows that depend on upload (avatar, brand logo/cover, product images) MUST use the returned `url` when saving the parent resource.

**Categories CRUD**

- **FR-003**: Category create/update/delete MUST target the contract endpoints (`POST /categories`, `PUT /categories/:categoryId`, `DELETE /categories/:categoryId`), not the previously-used `/admin/categories` paths.
- **FR-004**: The category data model MUST represent `content` as a localized object containing EN and AR `name` and `description`, matching the contract response shape (not a flat string).
- **FR-005**: The category create request MUST send `slug`, localized `content`, optional `parentId`, and optional `sortOrder`.
- **FR-006**: The category update request MUST support sending any subset of `slug`, localized `content`, `isActive`, and `sortOrder`.
- **FR-007**: The category model MUST read the parent reference under the contract field name (`parentId`).
- **FR-008**: The Categories Management screen MUST display category name/description in the active app locale from the localized `content` object.

**Products CRUD**

- **FR-009**: The product create request MUST match the contract shape: localized `name` and `description` objects, `originalPrice`, `discount`, `discountType`, `brandId`, `categoryId`, `images` (array of URLs), and `variants` (with `size`, `color`, `colorHex`, `price`, `stock`, `imagePaths`).
- **FR-010**: The product update request MUST support partial updates (send only changed fields) against `PUT /products/:productId`.
- **FR-011**: The product detail model MUST parse the contract response: localized `name`/`description`, `originalPrice`, `discount`, `discountType`, computed `price`, `brandId`, `categoryId`, `images`, and `variants`.
- **FR-012**: Product create/edit screens MUST provide dedicated English and Arabic input fields for both name and description, and submit them as the contract's localized objects. The single price input MUST be sent as `originalPrice` with `discount: 0` and `discountType: percentage`; no discount-editing UI is added in this scope.
- **FR-013**: Product variants create/update/delete MUST conform to the contract variant payloads.

**Brand Create + Store Profile**

- **FR-014**: The brand create request MUST include localized `name` and `description`, `logoUrl`, `categoryIds`, and the optional `contact`, `location`, and `socialLinks` objects defined by the contract.
- **FR-015**: The Add New User store-info section MUST map its collected contact, location, and social fields into the contract's `contact`/`location`/`socialLinks` structures so they are actually sent. Sub-fields that have no corresponding UI input (e.g. `city`, `country`, `coordinates`, `whatsapp`) MAY be omitted. For each social link, `platform` MUST be auto-derived from the URL host (e.g. instagram.com → `instagram`), defaulting to `other` for unknown hosts, so the `{platform, url}` entry is valid and persists.
- **FR-015a**: The store-profile Contact & Location section (currently static) MUST be wired to controllers so phone, email, address, and the social URL are editable and submitted.
- **FR-016**: The brand update (store profile) request MUST support localized `name`/`description`, `imageUrl`/`logoUrl`/`coverUrl`, `categoryIds`, and the `contact`, `location`, and `socialLinks` objects.
- **FR-017**: The brand detail/model used by store profile MUST parse localized `name`/`description`, `categoryIds`, `contact`, `location`, and `socialLinks` from the contract response.
- **FR-018**: Brand category assignment MUST take effect on both create and update (no longer a no-op).
- **FR-019**: When the backend rejects a category removal that still has assigned products (422), the dashboard MUST surface a meaningful error message and not lose the user's edits.
- **FR-020**: Store profile and brand-create screens MUST render bilingual name/description and the contact/location/social data in the active locale.

**Cross-cutting**

- **FR-021**: All four areas MUST continue to show loading (shimmer) and meaningful error states with retry, per existing app conventions.
- **FR-022**: No endpoint, model, or screen outside the four named areas may be modified, including the already-resolved search and vendor-issues endpoints.

### Key Entities *(include if feature involves data)*

- **Category**: A global, hierarchical catalog node. Attributes: `id`, `slug`, localized `content` (EN/AR name + description), optional `parentId`, `sortOrder`, `isActive`, `level`.
- **Product**: A vendor-owned catalog item. Attributes: `id`, localized `name`/`description`, `originalPrice`, `discount`, `discountType`, computed `price`, `brandId`, `categoryId`, `images[]`, `variants[]` (size, color, colorHex, price, stock, imagePaths).
- **Brand (Store)**: A vendor storefront. Attributes: `id`, localized `name`/`description`, image/logo/cover URLs, `categoryIds[]`, `contact` (phone/email/whatsapp), `location` (address/city/country/coordinates), `socialLinks[]` ({platform, url}), `owner`.
- **Upload Result**: Returned after an image upload. Attributes: `fileId`, `url`.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of image uploads from the brand-create, product, and profile flows succeed (no field-name rejection) and return a usable URL.
- **SC-002**: An admin can create, edit, and delete a category end-to-end with bilingual content without any request reaching a wrong endpoint or failing schema validation.
- **SC-003**: A vendor can create and update a product with bilingual content, pricing/discount, category, brand, images, and at least one variant, and re-open it with every field intact.
- **SC-004**: A newly created brand persists 100% of the fields entered in the Add New User store-info section (name, description, logo, contact, location, social links, categories) — none are silently dropped.
- **SC-005**: Editing a store profile's contact, location, social links, and categories persists across reload, and category assignment is reflected (previously had no effect).
- **SC-006**: Zero regressions in out-of-scope areas — search and vendor-issues behavior remain unchanged.

## Assumptions

- Contract v5 (`report/issues report fixed/mobile-dashboard-api-contracts_v5.md`) is the authoritative source for request/response shapes; where the docx issue and the contract disagree, the contract wins.
- The four named areas are the only ones to change; the contract describes many other endpoints that are intentionally left untouched.
- The backend honors partial updates (only-changed-fields) for product and brand updates as the contract's "all fields optional" notes imply.
- The localized object convention is `{ "<locale>": { "name": ..., "description": ... } }` for categories/brands and `{ "<locale>": { "name": ... } }` for product name/description, exactly as shown in the contract examples.
- The development upload constraints (supported formats jpg/png/webp) match the contract notes; final format validation is owned by the backend.
- Existing localization keys, theme styles, and core widgets are reused; new user-facing strings (if any) are added to both `ar.json` and `en.json`.
