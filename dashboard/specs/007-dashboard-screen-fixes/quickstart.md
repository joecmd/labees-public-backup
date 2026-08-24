# Quickstart — Dashboard Screen UI & Functional Fixes

This feature is a **brownfield batch of fixes** across existing, already-wired screens. No new feature
folders, Cubits, enums, or endpoints. Follow the constitution (esp. Principle VII Static-to-Dynamic
Wiring and Principle X Core Reuse) for every change.

## Prerequisites

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs   # only if models/states change
```

## Where things live

| Concern | Live file(s) to edit | Reference / reuse |
|---------|----------------------|-------------------|
| Selection color (FR-001) | `lib/labees_app.dart` ThemeData → `textSelectionTheme` | `core/themes/app_colors.dart` |
| Table loading (FR-002) | `core/widgets/app_table.dart` | Users Management table loading |
| Save reflects (FR-004/005) | `profile`, `users` Cubits + edit screens | success Pattern 1 (Constitution §VIII-C) |
| Order status (FR-010…015) | `orders/.../order_details_screen.dart`, `order_details_widgets.dart` | `OrderStatus` enum (do not edit) |
| Add/Edit Product (FR-020…026) | `products/.../add_edit_product_screen.dart` + widgets, `ProductsCubit` | `static_ui/.../products/` |
| Add New User (FR-027…031) | `users/.../add_new_user_*` | `GenderToggle`, `AppDropdownField`, `AppTextButton` |
| Customer Details (FR-006…009) | `users/.../customer_details_screen.dart` + widgets | vendor-form gender control |
| Vendor Details (FR-016…019) | `users/.../vendor_details_screen.dart` + widgets | `sales_performance_chart.dart` (gridlines) |
| Returns parity (FR-032/033/042) | `returns/.../process_returns_screen.dart`, `vendor_returns_screen.dart`, `return_card.dart` | `IssueType` badge |
| Categories (FR-034…037) | `categories/.../categories_management_screen.dart`, `category_expansion_tile.dart` | `app_dialogs.dart` |
| Manage Products (FR-038…041) | `products/.../manage_products_screen.dart` + widgets | `static_ui/.../products/` |
| Product Reviews (FR-043/044) | `reviews/.../products_reviews_screen.dart` + widgets, `ReviewsCubit` | `static_ui/.../reviews/` |
| Store Profile (FR-045/046) | `store/.../store_profile_screen.dart`, `store_profile_hero.dart` | `app_dialogs.dart` |
| Edit Store logo (FR-047) | `store/.../edit_store_profile_screen.dart`, `StoreCubit` | existing upload helper |

## Critical rules for this feature

1. **Static UI is read-only design truth** — port item layouts from `static_ui/`; wire values only, do
   not restructure (Principle VII).
2. **`cancellationRequested` stays in the `OrderStatus` enum** but is never shown/selectable in the order
   UI. Build the forward status list from the explicit ordered list
   `[pending, preparing, outForDelivery, delivered]`, **not** by sorting `percentage`.
3. **Comment out, never delete** deferred UI (returns status controls/buttons) with `// TODO(#<issue>):`.
4. **Reuse core widgets** — `AppTable`, `AppDropdownField`, `GenderToggle`, `AppTextFormField`,
   `AppTextButton`, `ErrorRetryWidget`, `AppDialogs`. Add missing params to the core widget; never wrap.
5. **No hard-coded** pixels/colors/strings — use `flutter_screenutil`, `AppColors`/`AppTextStyles`,
   `easy_localization` keys (add to `assets/langs/{ar,en}.json`).

## Verify per acceptance scenario

```bash
flutter analyze        # zero warnings (Constitution §V)
flutter test
flutter run -d chrome  # manual UX pass per spec acceptance scenarios (RTL: switch to ar and re-check)
```

Manual smoke checklist (maps to spec Success Criteria):
- Highlight text anywhere → brand color, not violet (SC-001).
- Every table's loading == Users Management (SC-001).
- Save on Edit Profile / Customer Details / Vendor Details → values reflect immediately (SC-002).
- Order in pending/delivered/cancelled → correct buttons & status options (SC-003).
- Full add-product (image, info, pricing, colors, SKU, subcategory, save) + edit/delete (SC-004).
- All 3 Add New User forms reject invalid / accept valid; in-button spinner (SC-005).
- Cancel any categories dialog & open Store "Add Section" → no blank screen (SC-006).
- Manage Products matches static UI; dropdown/search/filters/pagination work (SC-007).
- Review rating filters (All/5/4/3/2/1) return correct subsets on the list screen (SC-008).
- Upload logo on Add New User & Edit Store Profile succeeds and displays (SC-009).
