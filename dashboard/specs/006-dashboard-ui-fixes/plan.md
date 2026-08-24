# Implementation Plan: Dashboard UI & Functional Fixes

**Branch**: `006-dashboard-ui-fixes` | **Date**: 2026-06-20 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/006-dashboard-ui-fixes/spec.md`

## Summary

A brownfield batch of UI-parity and wiring fixes across 14 areas of the admin/vendor dashboard. The work is overwhelmingly **static-to-dynamic wiring** (Constitution Principle VII) and **core-widget reuse** (Principle X): connect existing screens to already-defined Retrofit services, make search/filters server-side, restore static_ui layout parity, and correct two shared widgets (the sales chart and, where needed, AppTable usage). No new feature folders are introduced; almost all changes live in existing `presentation/` (screens, widgets, cubits) plus a few `data/` model/request additions. The two genuinely new behaviors are (a) selecting brand **main categories** as "store sections" during vendor creation / store editing, and (b) a non-overshooting, relatively-scaled sales chart.

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x
**Primary Dependencies**: flutter_bloc (Cubits), get_it, go_router, retrofit + dio + pretty_dio_logger, freezed, json_serializable, easy_localization, flutter_screenutil, fl_chart, infinite_scroll_pagination, cached_network_image, dartz
**Storage**: SharedPreferences (via `shared_pref_helper.dart`) for non-sensitive prefs (incl. selected locale); flutter_secure_storage for tokens. No new storage.
**Testing**: flutter_test, bloc_test, mockito
**Target Platform**: Flutter Web (admin/vendor dashboard) primary; mobile targets share the codebase
**Project Type**: Single Flutter app (feature-first Clean Architecture)
**Performance Goals**: 60 fps; Dio connect ≤ 10 s / receive ≤ 15 s; paginated lists via server-side queries
**Constraints**: Constitution v1.12.0 — Cubits only, one Cubit per feature, `Either<ApiErrorHandler,T>`, no inline styles/hex, all strings localized, files ≤ 300 lines, enums in `constants.dart`, no manual edits to generated files
**Scale/Scope**: ~14 screens/areas, ~51 functional requirements; spans features: auth, admin, vendor, users, returns, orders, products, reviews, store, profile, categories

### Authoritative references

- **API**: `report/used/mobile-dashboard-api-contracts v4.0.md` (endpoint selection is binding)
- **Layout/style parity**: `static_ui/` project (structure is the source of truth; only data values change)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Relevance | Compliance approach | Status |
|-----------|-----------|---------------------|--------|
| I. Clean Architecture | All wiring goes through existing repos returning `Either<ApiErrorHandler,T>` | Reuse existing `*_repo_impl.dart`; domain layer stays omitted where it already is (documented pass-through) | PASS |
| II. SOLID / DI | New API calls reuse existing `get_it`-registered services | No `new ConcreteClass()`; add methods to existing services/cubits | PASS |
| III. UX Consistency | RTL, theme, screenutil, route constants, `ErrorRetryWidget` | All new text via `easy_localization` keys; dimensions via `.w/.h/.sp/.r`; colors/styles from theme | PASS |
| IV. Testing | Cubit transitions + P1 flows | **Deviation (maintainer-approved)**: test tasks removed from this feature's scope; testing deferred. Re-introduce `bloc_test`/widget/integration coverage in a follow-up before release | DEVIATION (approved) |
| V. Code Quality | "Comment out" requests = UI-deferral exception | Use `// TODO(#<issue>):` in-place comment-out for login forgot/reset/create-account, sidebar system-settings, profile address, vendor 30-day filter, assigned-categories section. Keep files ≤ 300 lines (split widgets where needed) | PASS |
| VI. Performance | Paginated lists, image caching | Server-side search keeps pages bounded. **Maintainer-confirmed**: AppTable's page-pagination is the sanctioned pattern for data tables (US6/US8); `infinite_scroll_pagination` remains for non-table unbounded lists | PASS |
| VII. Static-to-Dynamic Wiring (NON-NEGOTIABLE) | Core driver of this feature | Restore static_ui structure where it drifted (customer header, vendor products, reviews flow); replace values not structures; comment out unbacked UI | PASS |
| VIII. Loading/Error/Success states | Every wired screen | Loading → success/error with `CircularProgressIndicator(AppColors.mainDarkBlueColor)`, `ErrorRetryWidget` (screen-level), `AppDialogs`/`AppNotifications` (item-level: save/create) | PASS |
| IX. Cubit conventions | One Cubit per feature; freezed triads | Add `[action]Loading/Success/Error` variants to existing feature cubits; use `buildWhen`/`listenWhen`; controllers disposed in `close()` | PASS |
| X. Core Infrastructure Reuse | AppTable, chart, AppTextFormField/Button, dropdown | Use `AppTable` for vendor products & reviews product list; upgrade `SalesPerformanceChart` in place; reuse gender selector widget for customer details | PASS |

**Initial gate**: PASS — no violations; no entries needed in Complexity Tracking.

### Notable constitution-driven decisions

- **"Comment out" = Principle V/VII UI-deferral**, not deletion. Every commented block keeps full code with a `// TODO(#<issue>):` line above it citing the reason (feature not functional / no API backing). A tracking issue number is required; this plan uses `#006` as the placeholder until a real issue is filed.
- **Gender selector reuse**: Customer Details must reuse the exact gender widget from Add New User (`AppDropdownField`-based block). Per Principle X, if it needs to appear on two screens it should be promoted to `core/widgets/` (or a shared users widget) before the second use.
- **One Cubit per feature**: customer/vendor save, reviews product-list, store sections, returns search all extend their existing feature cubit with new concern triads — no new cubits.

## Project Structure

### Documentation (this feature)

```text
specs/006-dashboard-ui-fixes/
├── plan.md              # This file
├── research.md          # Phase 0 — technical decisions (chart, search, sections, comment-out)
├── data-model.md        # Phase 1 — entities, new request/model fields, state triads
├── quickstart.md        # Phase 1 — how to verify each user story
├── contracts/
│   ├── endpoint-map.md   # FR → API endpoint (from v4.0 contract)
│   └── ui-behavior.md    # UI/interaction contracts per screen
├── checklists/
│   └── requirements.md   # Spec quality checklist (from /speckit.specify)
└── tasks.md             # Phase 2 — created by /speckit.tasks (NOT here)
```

### Source Code (repository root — existing feature-first layout)

```text
lib/
├── core/
│   ├── widgets/
│   │   ├── sales_performance_chart.dart   # FIX: relative maxY, no overshoot, static "Monthly"
│   │   ├── app_table.dart                 # REUSE: vendor products + reviews product list
│   │   ├── app_dropdown_field.dart        # REUSE: gender selector
│   │   └── error_retry_widget.dart        # REUSE: screen-level errors
│   ├── helpers/constants.dart             # enums (Gender etc.) — single source
│   └── localization/                      # locale_keys.g.dart + ar/en json (new strings)
│
├── features/
│   ├── auth/presentation/screens/login_screen.dart            # US12: lang toggle; comment forgot/reset/create
│   ├── admin/presentation/widgets/admin_sidebar.dart          # US13: colorFilter, dynamic profile, comment settings
│   │   └── screens/admin_dashboard_screen.dart                # US10: greeting name, chart wiring
│   ├── vendor/presentation/widgets/vendor_sidebar.dart        # US13
│   │   └── screens/vendor_dashboard_screen.dart               # US10
│   ├── profile/presentation/screens/edit_profile_screen.dart  # US14: comment address (manage_addresses_section)
│   ├── users/                                                 # US1,2,5: add user, customer & vendor details
│   │   ├── presentation/screens/{add_new_user,customer_details,vendor_details}_screen.dart
│   │   ├── presentation/widgets/{customer_order_history_table,vendor_products_table,
│   │   │                         vendor_details_header_widgets,...}.dart
│   │   ├── presentation/cubits/users_cubit.dart + users_state.dart
│   │   └── data/models|repos|apis/...                          # create admin/customer requests, brand categoryIds
│   ├── returns/                                               # US4: data wiring, search, filters, vendor endpoint
│   │   ├── presentation/screens/{process_returns,vendor_returns}_screen.dart
│   │   └── presentation/cubits/returns_cubit.dart
│   ├── orders/presentation/screens/{order_details,vendor_orders}_screen.dart  # US11: vendor update/reject
│   ├── products/                                              # US6,7: vendor products screen, add/edit product
│   │   ├── presentation/screens/{manage_products,add_edit_product}_screen.dart
│   │   └── presentation/widgets/product_listing_table.dart    # AppTable-backed
│   ├── reviews/presentation/screens/{products_reviews,product_review_detail}_screen.dart  # US8
│   ├── store/presentation/screens/{store_profile,edit_store_profile}_screen.dart          # US9
│   └── categories/                                            # navigation target for "Manage categories"; main-category source
│
└── test/  (mirrors lib/) — bloc_test + widget happy-paths for changed cubits/screens
```

**Structure Decision**: Keep the existing feature-first Clean Architecture. No new features or top-level folders. Changes are additive within existing features (new cubit state variants, new request models / model fields, new localization keys) plus targeted edits to two shared `core/widgets`. Cross-feature reads (e.g., store/users needing the platform's main categories) reuse the `categories` feature's existing service via `get_it`.

## Complexity Tracking

> No constitution violations — table intentionally empty.

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| — | — | — |

## Phase Outputs

- **Phase 0** → [research.md](./research.md): resolves chart curve/scale, server-side search wiring, sections=main-categories assignment, comment-out mechanics, gender-widget promotion.
- **Phase 1** → [data-model.md](./data-model.md), [contracts/endpoint-map.md](./contracts/endpoint-map.md), [contracts/ui-behavior.md](./contracts/ui-behavior.md), [quickstart.md](./quickstart.md), agent context update.
- **Phase 2** → tasks.md via `/speckit.tasks` (not produced here).
