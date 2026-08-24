---
description: "Task list for Contract v5 Alignment (categories, products, brand, upload)"
---

# Tasks: Align Categories, Products, Brand & Upload with API Contract v5

**Input**: Design documents from `/specs/009-contract-alignment/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: OMITTED — automated tests are optional per Constitution v2.0.0 §IV and were not requested. Verification is manual via [quickstart.md](./quickstart.md).

**Organization**: Tasks grouped by user story (US1–US5) for independent implementation and testing.

## Conventions

- After any change to `@JsonSerializable` / `@freezed` / Retrofit code, run the generator (a dedicated task is included per phase). Generated files (`*.g.dart`, `*.freezed.dart`) MUST NOT be hand-edited.
- Codegen command (single, global — never `[P]`):
  `flutter pub run build_runner build --delete-conflicting-outputs`
- Localization regen (when keys added):
  `dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization`

---

## Phase 1: Setup

**Purpose**: Establish a clean baseline before changes.

- [X] T001 Confirm baseline builds: run `flutter analyze` and `flutter pub run build_runner build --delete-conflicting-outputs` from repo root; note any pre-existing warnings so new ones are distinguishable.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared enum, models, and helper consumed by multiple stories (US3, US4, US5). MUST complete before those stories.

**⚠️ CRITICAL**: US3 depends on T002; US4/US5 depend on T003–T006.

- [X] T002 [P] Add `DiscountType` enum (`@JsonValue('percentage') percentage`, `@JsonValue('fixed') fixed`) to `lib/core/helpers/constants.dart` (no `fromString` factory; per Constitution §V).
- [X] T003 [P] Create `BrandContact` model (`phone`, `email`, `whatsapp` — all `String?`) in `lib/core/network/models/brand_contact_model.dart` (`@JsonSerializable`).
- [X] T004 [P] Create `BrandLocation` (`address`, `city`, `country`, `coordinates`) and `BrandCoordinates` (`lat: double?`, `lng: double?`) in `lib/core/network/models/brand_location_model.dart` (`@JsonSerializable`).
- [X] T005 [P] Create `SocialLink` model (`platform: String`, `url: String`) in `lib/core/network/models/social_link_model.dart` (`@JsonSerializable`).
- [X] T006 [P] Add a `socialPlatformFromUrl(String url)` helper (host → `instagram`/`tiktok`/`facebook`/`twitter`/`snapchat`/…; fallback `other`) in `lib/core/helpers/extensions.dart`.
- [X] T007 Run code generation for new models (`build_runner build --delete-conflicting-outputs`).

**Checkpoint**: Shared types compile and are importable.

---

## Phase 3: User Story 1 - Image upload works everywhere (Priority: P1) 🎯 MVP

**Goal**: Image uploads succeed and return a usable URL.

**Independent Test**: Pick an image in any picker flow → upload returns a URL with no field-name error; saving the parent persists that URL.

- [X] T008 [US1] Keep the multipart field name as `'file'` in `lib/core/network/upload_api_service.dart` (`@Part(name: 'file')`) — backend expects `file`, per maintainer; [contracts/uploads.md](./contracts/uploads.md) updated accordingly.
- [X] T009 [US1] Code generation already reflects `'file'` in `upload_api_service.g.dart` (`_data.files.add(MapEntry('file', image))`); no regen needed.

**Checkpoint**: Upload returns `{ fileId, url }`; downstream save flows receive a valid URL.

---

## Phase 4: User Story 2 - Admin manages categories (CRUD) (Priority: P1)

**Goal**: Admin can list/create/update/delete categories with bilingual content via the correct endpoints.

**Independent Test**: Create (EN+AR) → list → edit → delete on the Categories Management screen with no `/admin/categories` 404 and correct locale display.

- [X] T010 [P] [US2] Re-point category path constants to `/categories` in `lib/features/categories/data/apis/categories_api.dart` (remove `/admin/categories`).
- [X] T011 [US2] Update `lib/features/categories/data/apis/categories_api_service.dart`: `POST /categories`, `PUT /categories/{categoryId}`, `DELETE /categories/{categoryId}`; remove the awaiting-backend TODO comments. Per [contracts/categories.md](./contracts/categories.md). (Also wired `categories_repo_impl.dart` CRUD methods to the service — previously stubbed with `UnimplementedError` — so CRUD actually round-trips.)
- [X] T012 [P] [US2] `lib/features/categories/data/models/category_model.dart` (response) left UNCHANGED: the API returns `content` already localized to the requested locale (a plain `String?`), and `parent` as-is. The bilingual `{en,ar}` object is a **request-only** concern, already handled by `CreateCategoryRequestModel`/`UpdateCategoryRequestModel` (`CategoryContent`). (Earlier attempt to retype the response model + rename `parent`→`parentId` was reverted — it broke working consumers; corrects data-model.md which assumed a bilingual response.)
- [X] T013 [P] [US2] In `lib/features/categories/data/models/category_request_model.dart`: add optional `sortOrder` to `CreateCategoryRequestModel`; add optional `isActive` + `sortOrder` to `UpdateCategoryRequestModel`.
- [ ] T014 [US2] Run code generation for category models/service (`build_runner build --delete-conflicting-outputs`). ⏳ command to run (see below).
- [X] T015 [US2] N/A — response model unchanged (T012), so existing `CategoryModel` consumers (`products_cubit.dart`, `categories_cubit.dart`, `add_product_right_panels.dart`, `store_profile_screen.dart`, `edit_store_profile_sections.dart`) keep working as-is. No consumer edits needed.
- [X] T016 [US2] Category display already reads the localized `content` string (fallback `slug`) — no change needed since the response stays a localized string.
- [X] T017 [US2] N/A — `edit_store_profile_sections.dart` `StoreSectionsGroup` already reads `cat.content ?? cat.slug` correctly (localized string).
- [X] T018 [US2] `CategoriesCubit` create/update pass bilingual `CategoryContent` (EN+AR) via the corrected request models; the create/edit dialog already builds `CategoryContent(en, ar)` and prefills the active-locale name on edit. `sortOrder`/`isActive` remain optional (no form inputs added — preserving the existing dialog per Constitution §VII).

**Checkpoint**: Category CRUD round-trips with bilingual content; all `CategoryModel` consumers compile.

---

## Phase 5: User Story 3 - Vendor/Admin manages products (CRUD) (Priority: P1)

**Goal**: Create/update products with bilingual name/description, pricing, category, brand, images, variants.

**Independent Test**: Create a product (EN+AR, price, category, image, variant) → re-open with all fields intact → edit a field → partial update persists.

**Depends on**: Phase 2 (T002 `DiscountType`), Phase 4 (T012 `CategoryModel`).

- [X] T019 [P] [US3] Rebuilt `create_product_request_model.dart` (`includeIfNull: false`): `name: BrandName`, `description: BrandName?` (optional), `originalPrice`, `discount` (num, default 0), `discountType` (`DiscountType`, default percentage), `brandId`, `categoryId`, `images: List<String>`. **Variants NOT inlined** — the UI only adds variants post-create via the dedicated `/products/variants` endpoints (existing flow), so inline variants would be dead. Per [contracts/products.md](./contracts/products.md).
- [X] T020 [P] [US3] Created `update_product_request_model.dart` (`includeIfNull: false`) — all fields optional, no `brandId` (brand not reassignable).
- [X] T021 [P] [US3] `product_detail_model.dart` (response): **kept `name`/`description` as localized `String?`** per maintainer (response is localized server-side, NOT a bilingual object — same lesson as categories). Added optional `originalPrice`, `discount`, `discountType`, `updatedAt`, plus tolerant `images`/`categoryId` (read alongside existing `imageUrls`/`category` so it works whichever keys the backend returns). Existing working fields untouched.
- [X] T022 [US3] `products_api_service.dart`: `updateProduct` uses `UpdateProductRequestModel`; `createProduct` uses the rebuilt create model.
- [X] T023 [US3] `products_repo_impl.dart` `updateProduct` signature accepts `UpdateProductRequestModel`.
- [ ] T024 [US3] Run code generation for product models/service. ⏳ command to run (see below).
- [X] T025 [US3] Added EN+AR name and EN+AR description fields to `add_product_general_info_card.dart` (new `nameArController`/`descriptionArController` params; localized labels). Existing widget tree preserved.
- [X] T026 [US3] `products_cubit.dart`: added `nameArController` + `descriptionArController`; all four disposed in `close()`.
- [X] T027 [US3] `saveProduct`: builds bilingual `BrandName` via `_buildLocalizedName` (omits empty locales so a single-locale edit doesn't wipe the other), price → `originalPrice`, `discount: 0` + `discountType: percentage`, `brandId` from `_brandService`, `images` from `uploadedImageUrls`; uses `UpdateProductRequestModel` for edits. Name validation relaxed to **at least one locale** (so editing in the AR locale, where EN isn't prefilled, isn't blocked).
- [X] T028 [US3] `loadProductDetail(productId, languageCode)`: seeds the active-locale name/description controller from the localized response string (other locale empty), `originalPrice` (fallback `price`) → price, `categoryId ?? category?.id`, `images ?? imageUrls` → `uploadedImageUrls`.
- [X] T029 [US3] Wired EN/AR controllers into `add_edit_product_screen.dart`; passes `languageCode` to `loadProductDetail` via post-frame callback; field validator accepts EN-or-AR name.
- [X] T030 [P] [US3] Added `add_product.name_en/name_ar/description_en/description_ar` to en.json + ar.json. ⏳ regenerate locale keys (see below).

**Checkpoint**: Product create + partial update round-trip with bilingual content (request), localized display (response), pricing, and images. Variants continue via their dedicated endpoints.

---

## Phase 6: User Story 4 - Brand creation captures full store identity (Priority: P2)

**Goal**: Add New User (brand create) sends name, logo, categories, contact, location, social links.

**Independent Test**: Create a brand with logo/EN name/contact/address/social URL/categories → created brand reflects all of them.

**Depends on**: Phase 2 (T003–T006).

- [X] T031 [US4] Extended `brand_create_request_model.dart` with optional `contact: BrandContact?`, `location: BrandLocation?`, `socialLinks: List<SocialLink>?` (switched to `includeIfNull: false` so unset fields aren't serialized).
- [ ] T032 [US4] Run code generation (`build_runner build --delete-conflicting-outputs`). ⏳ command to run (see below).
- [X] T033 [US4] Mapped section-04 phone/email/address/social URL into `BrandContact`/`BrandLocation`/`SocialLink` in `add_new_user_screen.dart`'s `_onVendorSubmit` (platform via `socialPlatformFromUrl`; empty sub-fields omitted). The named widget `add_new_user_store_info_section.dart` is presentation-only (binds the existing `vendorControllers`); the request is assembled where the controllers are owned — the screen — so the mapping lives there. Widget tree preserved (no UI change).
- [X] T034 [US4] `users_cubit.dart` `createVendorWithBrand` now carries `contact`/`location`/`socialLinks` through the logo-URL re-wrap so they aren't dropped when a logo is uploaded; `logoUrl` still sourced from the upload.

**Checkpoint**: New brand persists contact/location/social/categories (none dropped).

---

## Phase 7: User Story 5 - Vendor edits store profile (Priority: P2)

**Goal**: View/update store profile bilingual name/description, logo/cover, contact, location, social, categories; changes persist; 422 surfaced.

**Independent Test**: Edit contact/location/social/categories → save → reload shows changes; category assignment takes effect; removing a category with products shows 422.

**Depends on**: Phase 2 (T003–T006).

- [X] T035 [P] [US5] Extended `update_brand_request_model.dart` with optional `contact: BrandContact?`, `location: BrandLocation?`, `socialLinks: List<SocialLink>?`.
- [X] T036 [P] [US5] Extended `brand_model.dart`: **kept `name`/`description` as localized `String?`** (server returns the active-locale string, NOT a bilingual `{en,ar}` object — same maintainer lesson as categories T012 and products T021; retyping to `BrandName?` would break `BrandService`/store-profile consumers). Added `categoryIds: List<String>?`, `contact: BrandContact?`, `location: BrandLocation?`, `socialLinks: List<SocialLink>?` as tolerant nullables.
- [X] T037 [P] [US5] Aligned `brand_detail_model.dart` the same way — `name`/`description` stay localized `String?`; added `categoryIds`/`contact`/`location`/`socialLinks` so the values round-trip from `BrandModel` to seed the edit form. (Still consumed via `StoreState.profileSuccess`.)
- [ ] T038 [US5] Run code generation for brand/store models + state (`build_runner build --delete-conflicting-outputs`). ⏳ command to run (see below). Regenerates `brand_model.g.dart`, `brand_detail_model.g.dart`, `update_brand_request_model.g.dart`, `brand_create_request_model.g.dart`, `api_error_model.g.dart`, and `store_state.freezed.dart` (new `updateError.statusCode`).
- [X] T039 [US5] Wired `ContactAndLocationSection` to optional `TextEditingController`s (phone, email, address, the "Google Maps Link" → social/location URL, "Customer support contact" → whatsapp). Layout preserved per §VII; no new fields added (the section has no dedicated "social link" input, so the existing Google Maps/location link field is mapped to `socialLinks` with platform derived from host — matching the Add-New-User "Social/Location Link" precedent).
- [X] T040 [US5] `store_cubit.dart`: owns + disposes the five new controllers; seeds them from the loaded brand's `contact`/`location`/`socialLinks` in `loadStoreProfile`; on save builds `BrandContact`/`BrandLocation`/`SocialLink` (platform via `socialPlatformFromUrl`, empty sub-fields omitted) into `UpdateBrandRequestModel`; continues to submit `categoryIds`.
- [X] T041 [US5] Added a JSON-excluded `statusCode` to `ApiErrorModel` (populated by `ApiErrorHandler` from the Dio response) since the handler previously dropped the HTTP status. `StoreState.updateError` now carries `statusCode`; the edit-store-profile update-error listener routes `422` (`ResponseCode.apiLogicError`) to the Pattern 2 `AppDialogs.showDialogError` dialog and all other errors to the existing snackbar. Controllers are untouched on error, so the user's edits are preserved (FR-019, §VIII).
- [X] T042 [US5] Store name is already displayed via `StoreProfileHero` as the localized `String` (active-locale, since responses are localized server-side) — no change needed. `description`/`contact`/`location`/`socialLinks` have **no existing display elements** on `store_profile_screen.dart`/`store_profile_hero.dart`; adding them would be a redesign, out of scope for the "wire-only, no redesign" qualifier and §VII. Documented as N/A.

**Checkpoint**: Store profile round-trips contact/location/social/categories; 422 surfaced cleanly.

---

## Phase 8: Polish & Cross-Cutting

**Purpose**: Final validation and cleanup across all stories.

- [ ] T043 Run `flutter analyze` — resolve to zero new warnings (Constitution §V). ⏳ command to run (see below). NOTE: two errors (`store_state.dart` redirected constructor, `edit_store_profile_screen.dart` `whenOrNull` arity) are expected to disappear only **after** codegen (T038) regenerates `store_state.freezed.dart`; run codegen before analyze.
- [X] T044 [P] Audited `en.json` + `ar.json`: the only new user-facing strings in this feature are the bilingual product fields (`add_product.name_en/name_ar/description_en/description_ar`), present in **both** locales. The Contact & Location section labels are pre-existing (preserved widget tree — no new strings introduced by US4/US5 wiring). Locale-key regen is the command below.
- [X] T045 [P] No obsolete TODOs from this feature remain — the `// TODO(#categories-crud)` / awaiting-backend comments were already removed in Phase 4 (T011). A grep for `TODO.*backend` / `UnimplementedError` across `lib/` found only one unrelated TODO (`edit_profile_sections.dart` Manage-Addresses, out of scope). No dead code introduced (unused imports were cleaned up as the cubit was wired).
- [X] T046 Verified loading + error/retry states on all affected screens (FR-021): Categories Management, Add/Edit Product, Manage Products, Store Profile, Edit Store Profile each use `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` + `ErrorRetryWidget`/`AppDialogs`/`AppNotifications`. Add New User (brand-create) surfaces loading via the submit button's `isLoading` (`createVendorWithBrandLoading`) and errors via `AppNotifications.showError`. No screen missing a state; no redesign needed.
- [ ] T047 Execute [quickstart.md](./quickstart.md) end-to-end (US1–US5 + regression guard SC-006: search and `/brands/:brandId/issues` unchanged). ⏳ manual verification (run after codegen + analyze pass).

---

## Dependencies & Execution Order

### Phase dependencies
- **Setup (Phase 1)**: no dependencies.
- **Foundational (Phase 2)**: after Setup. Blocks US3 (T002) and US4/US5 (T003–T006).
- **US1 (Phase 3)** and **US2 (Phase 4)**: independent — can start right after Setup (do not require Phase 2). Both are P1.
- **US3 (Phase 5)**: requires Phase 2 (T002) and Phase 4 (T012 — shared `CategoryModel`).
- **US4 (Phase 6)** and **US5 (Phase 7)**: require Phase 2 (T003–T006). US5 also relies on US2 (T017 already aligned the category consumer).
- **Polish (Phase 8)**: after all targeted stories.

### Story independence notes
- US1 (upload) is fully standalone — smallest MVP slice.
- US2 must keep all `CategoryModel` consumers compiling (T015–T017), which lightly couples US3/US5 to US2 completion (shared model).
- US3, US4, US5 touch disjoint feature folders and can proceed in parallel once their prerequisites are met.

### Parallel opportunities
- Phase 2: T002, T003, T004, T005, T006 all `[P]` (different files); T007 after.
- US2: T010, T012, T013 `[P]`; then T011/T014; then consumers T015–T018.
- US3: T019, T020, T021 `[P]`; then service/repo/codegen; then UI/cubit; T030 `[P]`.
- US5: T035, T036, T037 `[P]`; then T038; then wiring.

---

## Implementation Strategy

### MVP first
1. Phase 1 Setup → 2. Phase 3 US1 (upload fix) → **validate** (unblocks all image-dependent flows).
3. Phase 4 US2 (categories) → validate.

### Incremental delivery
1. Setup → US1 (MVP, P1) → US2 (P1) → Foundational → US3 (P1) → US4 (P2) → US5 (P2) → Polish.
2. Each story is demoable against its quickstart section without breaking earlier ones.

### Parallel team strategy
- After Phase 2: Dev A → US3, Dev B → US4, Dev C → US5 (disjoint folders). US1/US2 can be done first by anyone since they don't need Phase 2.

---

## Notes
- `[P]` = different files, no incomplete-task dependency.
- Codegen tasks are intentionally not `[P]` (single global command).
- Preserve existing widget trees (Constitution §VII); only the AR product fields and wiring of the static store-profile section are additive UI changes (both mandated by clarifications).
- Commit after each task or logical group.
