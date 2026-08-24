# Quickstart: Manual Verification — Contract v5 Alignment

Run after implementation. Automated tests are optional (Constitution v2.0.0 §IV); this checklist is the verification of record.

## Build & analyze
```bash
flutter pub run build_runner build --delete-conflicting-outputs
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
flutter analyze   # zero warnings required
flutter run -d chrome
```

## US1 — Image upload (P1)
1. In any flow with a logo/cover/product image picker, pick a JPG/PNG/WEBP.
2. ✅ Upload succeeds (no 400 "field" error); a URL is returned.
3. Save the parent resource → ✅ the uploaded URL is persisted (re-open shows the image).

## US2 — Categories CRUD (P1) — Admin
1. Open Categories Management.
2. Create a category: slug + EN & AR name/description → ✅ appears in list (no `/admin/categories` 404).
3. Edit content / toggle active / change sort order → ✅ persists on reload.
4. Delete it → ✅ removed.
5. Toggle app locale → ✅ names render in the active locale.

## US3 — Products CRUD (P1) — Vendor
1. Open Add Product.
2. ✅ Form shows EN **and** AR fields for name and description.
3. Fill name (EN+AR), description (EN+AR), price, collection + category, upload ≥1 image; add ≥1 variant.
4. Save → ✅ created; payload sends `originalPrice`, `discount:0`, `discountType:"percentage"`, `brandId`, localized `name`/`description`, `images`, `variants`.
5. Re-open the product → ✅ all fields populated (EN/AR, price, category, images, variants).
6. Edit one field, save → ✅ partial update succeeds; other fields intact.

## US4 — Brand creation (P2) — Admin (Add New User)
1. Create a vendor + brand: logo, EN name, contact (phone/email), address, social URL, selected categories.
2. Save → ✅ request includes `name`, `logoUrl`, `categoryIds`, `contact`, `location`, `socialLinks` (platform derived from URL host).
3. Verify created brand reflects the entered values.

## US5 — Store profile edit (P2) — Vendor
1. Open Edit Store Profile.
2. ✅ Contact & Location fields are editable (no longer static).
3. Change contact/location/social and categories; save → ✅ persists on reload.
4. Category assignment change ✅ takes effect (not a no-op).
5. Remove a category that has products → ✅ 422 error message shown; edits preserved.

## Regression guard (SC-006)
- ✅ Order/issues search behavior unchanged.
- ✅ Vendor issues endpoint (`/brands/:brandId/issues`) unchanged.
- ✅ No edits to features outside the four areas.
