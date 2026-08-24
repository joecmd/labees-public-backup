# Quickstart: Verifying Dashboard UI & Functional Fixes

How to build, regenerate, and manually verify each user story. Run from repo root.

## Build & codegen

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization
flutter analyze        # zero warnings required
flutter test           # all pass
flutter run -d chrome  # verify on target (web dashboard)
```

## Per-story verification (maps to spec acceptance scenarios)

| Story | Steps | Expected |
|-------|-------|----------|
| US1 Create users | Add New User → each of Customer/Admin/Vendor → fill → submit | Account created, success shown, returns to user list; invalid input blocks submit |
| US2 Store sections | Vendor form → Store Sections | Options are platform main categories; "Manage categories" → Categories section; no pen icon |
| US3 Search | Type in any list search (order history, vendor products, returns, reviews products) | List filters server-side; clearing restores |
| US4 Process Returns | Open admin & vendor returns | Cards/detail show API data; search + filters work; vendor calls `/brands/:brandId/issues` |
| US5 Cust/Vendor details | Edit a field incl. gender; Save; tap order/product rows | Persists with feedback; rows navigate; badges have no down arrow; customer header matches static_ui |
| US6 Vendor products | Open vendor products | static_ui layout, AppTable+pagination, only "Out of stock", search/filters work |
| US7 Add/Edit product | Open product form | Collection above Category; pick collection → category populates; save works |
| US8 Reviews | Open reviews | Product AppTable (searchable) first → select → paginated reviews |
| US9 Store profile | Select section / Add section / View details; open Edit | Real category products; section added; details nav; no Assigned-categories; sections like Add New User |
| US10 Dashboards | Open admin & vendor dashboards | Greeting shows name; "Monthly" no arrow/dropdown; curve fluid, never below zero; relative Y, no clipping |
| US11 Vendor order details | Open a vendor order | Update-state + Reject present like admin and functional |
| US12 Login | Tap language control | Toggles ar↔en (RTL); forgot/reset/create-account hidden |
| US13 Sidebars | Open admin & vendor | White logo (colorFilter); real profile data; no System Settings (admin) |
| US14 Profile | Open admin & vendor profile | Address section hidden |

## Regression watch (Constitution VII)

- Diff each touched screen against `static_ui/` — only data values should differ, not widget structure (except the explicitly approved AppTable adoption for vendor products & reviews product list).
- Confirm no `SizedBox.shrink()` hiding errors; all states use Principle VIII patterns.
- Confirm commented-out blocks retain full code with `// TODO(#006):` above them.
- Confirm no new file exceeds 300 lines without widget extraction.
