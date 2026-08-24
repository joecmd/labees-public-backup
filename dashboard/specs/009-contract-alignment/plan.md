# Implementation Plan: Align Categories, Products, Brand & Upload with API Contract v5

**Branch**: `009-contract-alignment` | **Date**: 2026-06-27 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/009-contract-alignment/spec.md`

## Summary

Bring four dashboard areas into conformance with backend contract v5: image upload, categories CRUD, product CRUD, and brand create + store profile. The work is a data-layer realignment (Retrofit endpoints, request/response models) plus the minimum presentation wiring required to feed the corrected models — explicitly NOT a redesign (Principle VII). Shared localized envelope models (`BrandName`, `CategoryContent`) already exist and are reused. Scope is strictly limited to the four areas named in `endpoints issues.docx`; search and the vendor-issues endpoint are out of scope (already fixed backend-side).

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x  
**Primary Dependencies**: flutter_bloc (Cubits), get_it, go_router, retrofit + dio + pretty_dio_logger, freezed, json_serializable, easy_localization, flutter_screenutil, dartz, infinite_scroll_pagination, cross_file  
**Storage**: N/A (remote API only; tokens via flutter_secure_storage — unchanged)  
**Testing**: Manual verification via quickstart + `flutter analyze` (automated tests OPTIONAL per Constitution v2.0.0 Principle IV)  
**Target Platform**: Flutter Web (admin/vendor dashboard), also iOS/Android targets  
**Project Type**: Mobile/web dashboard app (single Flutter project)  
**Performance Goals**: 60 fps; Dio connect ≤10s / receive ≤15s (existing DioClient)  
**Constraints**: Contract v5 is the source of truth; no changes outside the four areas; preserve existing widget trees (Principle VII)  
**Scale/Scope**: 4 feature areas, ~12 data-layer models, ~5 Retrofit services, ~6 presentation touch-points

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Relevance | Status |
|---|---|---|
| I. Clean Architecture | Data/presentation split; repos return `Either<ApiErrorHandler, T>`; domain omitted (pure pass-through, already documented in cubits) | PASS — keep existing pattern |
| II. SOLID / DI | All services wired via `get_it`; no `new` outside DI | PASS — reuse existing registrations |
| III. UX Consistency | RTL + localized strings; new strings → `ar.json` + `en.json`; loading/error states reused | PASS |
| IV. Testing | Optional; manual verification via quickstart | PASS (no gate) |
| V. Code Quality | `discountType` → enum in `constants.dart` with `@JsonValue`; models `@JsonSerializable`; specific types (`DateTime`, enum); files ≤300 lines; run `build_runner` | PASS — enum added to constants.dart |
| VI. Performance | No new network patterns; reuse `cached_network_image`, existing timeouts | PASS |
| VII. Static-to-Dynamic Wiring (NON-NEGOTIABLE) | Wire corrected models into existing widget trees; add only the AR product fields the clarification mandates; comment out unmapped fields with `// TODO(#)` | PASS — no redesign; additive fields only |
| VIII. Loading/Error/Success | Reuse `ErrorRetryWidget` / `AppDialogs`; 422 category-removal → dialog error (Pattern 2) | PASS |
| IX. Cubit conventions | One Cubit per feature already exists (products, categories, store, users); add methods, not new Cubits; dispose new controllers in `close()` | PASS |
| X. Core Infrastructure Reuse | Reuse `BrandName`/`CategoryContent` envelopes, `UploadApiResponse`, `AppTextFormField`, `DioClient`; add missing params to core widgets if needed | PASS |

**Result**: No violations. No entries in Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/009-contract-alignment/
├── plan.md              # This file
├── research.md          # Phase 0 — decisions & contract-mapping rationale
├── data-model.md        # Phase 1 — corrected model shapes
├── contracts/           # Phase 1 — endpoint contracts for the 4 areas
│   ├── uploads.md
│   ├── categories.md
│   ├── products.md
│   └── brands.md
├── quickstart.md        # Phase 1 — manual verification checklist
└── checklists/
    └── requirements.md  # from /speckit.specify
```

### Source Code (repository root)

Touched files, grouped by area (only these change):

```text
lib/
├── core/
│   ├── network/
│   │   ├── upload_api_service.dart        # FIX field name: 'file' → 'image'
│   │   └── models/
│   │       ├── brand_name_model.dart      # REUSE (localized {en,ar}{name,description})
│   │       └── category_content_model.dart# REUSE
│   └── helpers/
│       └── constants.dart                 # ADD DiscountType enum (@JsonValue)
│
├── features/
│   ├── categories/
│   │   ├── data/apis/
│   │   │   ├── categories_api.dart            # path constants → /categories
│   │   │   └── categories_api_service.dart    # CRUD endpoints → /categories[/{id}]
│   │   ├── data/models/
│   │   │   ├── category_model.dart            # content → CategoryContent; parent → parentId
│   │   │   └── category_request_model.dart    # create: +sortOrder; update: +isActive,+sortOrder
│   │   └── presentation/                      # screen reads content.<locale>.name
│   │
│   ├── products/
│   │   ├── data/apis/products_api_service.dart    # update uses Update model; create payload
│   │   ├── data/models/
│   │   │   ├── create_product_request_model.dart  # localized name/desc, originalPrice, discount, discountType, brandId, images, variants
│   │   │   ├── update_product_request_model.dart  # NEW — partial update (includeIfNull:false)
│   │   │   └── product_detail_model.dart          # localized name/desc, pricing fields, brandId, categoryId, images, variants
│   │   └── presentation/
│   │       ├── cubits/products_cubit.dart         # AR controllers; build localized payload; map detail
│   │       └── widgets/add_product_general_info_card.dart  # add AR name + AR description fields
│   │
│   ├── vendor/data/models/brand_model.dart        # name/desc → BrandName; +categoryIds,+contact,+location,+socialLinks
│   │
│   ├── store/
│   │   ├── data/models/
│   │   │   ├── brand_detail_model.dart            # localized name/desc + contact/location/social/categoryIds
│   │   │   └── update_brand_request_model.dart    # +contact,+location,+socialLinks
│   │   └── presentation/
│   │       ├── widgets/edit_store_profile_sections.dart  # wire static Contact&Location to controllers
│   │       └── cubits/store_cubit.dart            # collect + submit contact/location/social; 422 handling
│   │
│   └── users/
│       ├── data/models/brand_create_request_model.dart    # +contact,+location,+socialLinks (AR name optional)
│       └── presentation/widgets/add_new_user_store_info_section.dart  # map fields to contract objects
│
└── core/network/models/  (shared, NEW)
    ├── brand_contact_model.dart   # NEW — {phone,email,whatsapp}
    ├── brand_location_model.dart  # NEW — {address,city,country,coordinates{lat,lng}}
    └── social_link_model.dart     # NEW — {platform,url}
```

**Structure Decision**: Single Flutter project, existing feature-folder layout (`lib/features/<feature>/{data,presentation}`). The contract's `contact`/`location`/`socialLinks` objects are shared by brand-create (users feature) and brand-update (store feature), so their models live in `lib/core/network/models/` to avoid cross-feature imports (Principle I/X). All other changes stay within their owning feature.

## Phase 0 — Research

See [research.md](./research.md). Key decisions:
- Upload field name is `image` (contract §UPLOADS) — fixes the regression in the working tree.
- Reuse `BrandName` / `CategoryContent` for every localized `{en,ar}{name,description}` envelope (product name/description reuse `BrandName` since its locale carries both `name` and `description`, and the `description` stays null).
- `discountType` becomes an enum in `constants.dart`; default `percentage`, `discount: 0` (clarification Q3).
- Social `platform` derived from URL host with `other` fallback (clarification Q4).
- Product/brand updates use dedicated partial-update request models with `includeIfNull: false`.

## Phase 1 — Design & Contracts

- [data-model.md](./data-model.md) — corrected entity shapes (Category, Product, Brand, contact/location/social, Upload result).
- [contracts/](./contracts/) — per-area endpoint contracts extracted from v5.
- [quickstart.md](./quickstart.md) — manual verification flow for all five user stories.
- Agent context updated via `update-agent-context.ps1`.

## Complexity Tracking

No constitution violations — section intentionally empty.
