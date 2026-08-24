# Implementation Plan: Dashboard Shell Route & Generic Widgets Refactor

**Branch**: `002-dashboard-shell-widgets` | **Date**: 2026-04-04 | **Spec**: [spec.md](spec.md)  
**Input**: Feature specification from `/specs/002-dashboard-shell-widgets/spec.md`

---

## Summary

Refactor the dashboard to eliminate per-screen sidebar duplication by introducing two `ShellRoute` wrappers (one for `/admin/*`, one for `/vendor/*`) in `app_router.dart`. Each shell renders the appropriate sidebar persistently alongside a child content slot. Simultaneously, promote a generic `AppDropdownField` to `core/widgets/`, replace all non-core button and field usages with `AppTextButton` / `AppTextFormField`, and extract repeated UI patterns (section headings, stat-card rows, filter chips) into shared widgets — reducing every screen file to ≤ 300 lines.

---

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x  
**Primary Dependencies**: `go_router` (ShellRoute), `flutter_bloc`, `get_it`, `flutter_screenutil`, `easy_localization`, `font_awesome_flutter`  
**Storage**: N/A — pure UI layer refactoring, no persistence changes  
**Testing**: `flutter_test`, `bloc_test`, `mockito`  
**Target Platform**: Web (Chrome); also renders on desktop  
**Project Type**: Dashboard web application  
**Performance Goals**: 60 fps sidebar transitions; no layout jank on route change  
**Constraints**: All dimensions via `flutter_screenutil`; all strings via `easy_localization`; no file > 300 lines; zero `ElevatedButton`/`TextField` usage in feature widgets  
**Scale/Scope**: 12 vendor screens + 7 admin screens; 2 sidebar variants; 1 new core widget

---

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-checked after Phase 1 design.*

| Rule | Status | Notes |
|------|--------|-------|
| §I Clean Architecture — no cross-layer coupling | ✅ Pass | Shell is pure `presentation/` widget. No domain/data changes. |
| §II SOLID — single responsibility per widget | ✅ Pass | `DashboardShell` owns layout only. `AppDropdownField` owns selection UI only. |
| §III RTL support | ✅ Pass | Shell `Row` uses Flutter's built-in `Directionality` — sidebar auto-flips in RTL. |
| §III Route path constants | ✅ Pass | All existing `ScreenClass.routePath` constants preserved and referenced by shell routes. |
| §III Theme compliance | ✅ Pass | `AppDropdownField` uses `AppColors` / `TextStyles` / `flutter_screenutil` only. |
| §V Max 300 lines per file | ✅ Pass (target) | Screens refactored to ≤ 300 lines as part of this work. |
| §V Enums in `constants.dart` | ✅ Pass | No new enums introduced. |
| §V Vendor alias = `UserRole.brandOwner` | ✅ Pass | No `UserRole.vendor` usage introduced. |
| §VII One Cubit per feature | ✅ Pass | No new Cubits. Store Settings expansion uses `StatefulWidget`/`setState`. |
| §VIII Core widgets never wrapped | ✅ Pass | `AppTextButton` / `AppTextFormField` used directly; no wrapper classes. |

**Gate result: PASS — proceed to Phase 0.**

---

## Project Structure

### Documentation (this feature)

```text
specs/002-dashboard-shell-widgets/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
│   └── widget-api.md
└── tasks.md             # Phase 2 output (/speckit.tasks — NOT created here)
```

### Source Code Changes

```text
lib/
├── core/
│   ├── routing/
│   │   └── app_router.dart              # ADD two ShellRoutes; wrap admin + vendor routes
│   └── widgets/
│       └── app_dropdown_field.dart      # NEW generic dropdown widget
│
├── features/
│   ├── admin/
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── [all admin screens]  # REMOVE inline VendorSidebar/AdminSidebar + Row wrapper
│   │       └── widgets/
│   │           └── admin_sidebar.dart   # MOVE SidebarItem model here (or keep, see research)
│   └── vendor/
│       └── presentation/
│           ├── screens/
│           │   └── [all vendor screens] # REMOVE inline VendorSidebar + Row wrapper
│           └── widgets/
│               ├── vendor_sidebar.dart  # KEEP; SidebarItem model may be promoted to core
│               └── add_product_right_panels.dart  # REPLACE _DropdownField with AppDropdownField
│
└── [shared presentation layouts]
    └── core/widgets/
        └── dashboard_section_header.dart  # NEW if heading pattern used in 2+ screens
```

---

## Complexity Tracking

> No constitution violations — this section is intentionally minimal.

| Concern | Decision |
|---------|----------|
| Two ShellRoutes vs one | Two (admin + vendor) — each knows its sidebar without runtime role-detection logic |
| `StatefulShellRoute` vs `ShellRoute` | `ShellRoute` — no branch/tab index state needed; sidebar active state derived from current route |
| SidebarItem model location | Promoted to `core/widgets/` if admin sidebar reuses it; otherwise each sidebar owns its own copy |
