# Phase 1 Data Model: Dashboard Screen UI & Functional Fixes

This feature introduces **no new entities or enums**. It modifies presentation and wiring around
existing models. The entities below already exist in `lib/features/**/data/models/` and
`lib/core/helpers/constants.dart`; this document records how each is used/constrained by the fixes.

## Enums (existing — `core/helpers/constants.dart`)

### `OrderStatus` (UNCHANGED — do not edit)
| Variant | `@JsonValue` | percentage | Forward-list member? | UI surfaced? |
|---------|--------------|-----------|----------------------|--------------|
| `pending` | `pending` | 20 | ✅ (index 0) | yes |
| `preparing` | `preparing` | 40 | ✅ (index 1) | yes |
| `cancellationRequested` | `cancellation_requested` | 30 | ❌ excluded | **never** (FR-011, FR-015) |
| `outForDelivery` | `out_for_delivery` | 70 | ✅ (index 2) | yes |
| `delivered` | `delivered` | 100 | ✅ (index 3, terminal) | yes |
| `cancelled` | `cancelled` | 0 | ❌ excluded (terminal) | yes (as status only) |

- **Forward progression** (FR-011): ordered list `[pending, preparing, outForDelivery, delivered]`.
  The update-status options are the slice **after** the current status's index. Derive from this
  explicit list, **not** by sorting `percentage` (cancellationRequested=30 would misorder).
- `cancellationRequested` remains a valid enum member (deserialization safety) but is filtered out of
  every display and selection path.

### `Gender` (UNCHANGED): `male` / `female` — drives the reused gender dropdown (FR-006, FR-017, FR-030).
### `IssueType` (UNCHANGED): `missingItem` / `wrongItem` / `damagedItem` / `lateOrder` — now shown on the
return card's left badge (FR-033).
### `IssueStatus` (UNCHANGED): retained in enum but **omitted from returns UI** this release (FR-032);
related controls commented out, not removed.

## Modified data-flow surfaces (existing models)

### Product (`features/products/data/models/`)
- `create_product_request_model.dart`, `product_variant_request_model.dart` — must carry all captured
  Add/Edit Product inputs (general info, pricing, color options, SKU, image, collection, subcategory)
  (FR-020…FR-024). Verify every field has a backing model field; comment out unbacked UI per VII.
- `category_model.dart` — the Add Product category control lists **only subcategories of the selected
  collection** (FR-023). Filter the existing categories by parent/collection id.
- Validation rules: all fields validated before save (FR-026) using `app_regex`.

### Review (`features/reviews/data/`)
- The fetch operation gains a `rating` query param (1–5, omitted for "All Reviews") threaded
  api-service → repo → `ReviewsCubit` (FR-043). No model shape change.

### Issue/Return (`features/returns/data/models/`)
- `issue_list_item_model.dart`, `vendor_issue_list_item_model.dart` — identical shapes; vendor screen
  uses the vendor-scoped endpoint only (FR-042). Badge reads `issueType`; status field present in model
  but not rendered.

### Profile / Customer / Vendor (`features/profile`, `features/users`)
- After successful update, the success state carries the saved/refreshed model so fields repopulate
  (FR-004, FR-005). Edit-mode validation on all editable fields (FR-009, FR-016).
- Customer order-history fetch must execute **exactly once** per request (FR-007) — guard against the
  duplicate-load trigger in the current fetch path.
- Vendor revenue chart renders gridlines + faint placeholder bar at zero values (FR-018) — presentation
  only, no data submitted.

### Store/Brand (`features/store/data/models/`)
- `brand_detail_model.dart` / `update_brand_request_model.dart` — logo upload updates the stored logo;
  Store Profile hero renders `image` and `name` in correct positions (FR-045, FR-047).

## State transitions (Cubit additions — existing Cubits, no new Cubit)

| Cubit | New/changed operation | Loading → Success → Error |
|-------|----------------------|----------------------------|
| `ReviewsCubit` | fetch with `rating` filter | reuse/extend existing reviews fetch triad |
| `ProductsCubit` | create / update / delete product, upload image, filtered subcategory load | per-operation triad (`buildWhen`/`listenWhen` guarded) |
| `UsersCubit` | update customer/vendor reflect-on-success; vendor product search loading | success carries saved model; loading reuses order-history presentation |
| `ProfileCubit` | update profile reflect-on-success | success carries refreshed profile |
| `StoreCubit` | change/upload logo | upload triad; success updates displayed logo |
| `CategoriesCubit` | edit pre-fill (read existing data into dialog) | no new network op; dialog seeded from current item |

All additions follow Principle IX: three variants per async op, `maybeWhen`/`whenOrNull` consumption,
`ApiErrorHandler` on the `Either` left side.
