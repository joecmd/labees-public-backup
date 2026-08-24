# Data Model: Dashboard Shell Route & Generic Widgets Refactor

**Phase**: 1 | **Date**: 2026-04-04 | **Plan**: [plan.md](plan.md)

---

## Overview

This feature is a pure UI/routing refactoring. There are no new persistent entities, API models, or database schemas. The "data" described here are **widget API contracts** — the inputs each new or promoted widget accepts.

---

## Widget: `SidebarItem` (promoted to `core/widgets/`)

Replaces both `SidebarItem` (vendor) and `AdminSidebarItem` (admin) models.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `icon` | `IconData` | ✅ | FontAwesome icon for the nav item |
| `label` | `String` | ✅ | Display label (localization key resolved by caller) |
| `routePath` | `String` | ✅ | Absolute route path; must match a `ScreenClass.routePath` constant |
| `hasSubItems` | `bool` | ❌ (default `false`) | Whether this item expands to reveal sub-navigation entries |

**Validation rules**:
- `routePath` must start with `/`
- `label` must not be empty

---

## Widget: `SidebarNavItem` (promoted to `core/widgets/`)

Replaces both the public `SidebarNavItem` (vendor) and private `_AdminSidebarNavItem` (admin). Identical visual behaviour.

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `icon` | `IconData` | ✅ | Nav item icon |
| `label` | `String` | ✅ | Nav item label |
| `isActive` | `bool` | ✅ | Whether this item represents the current route |
| `onTap` | `VoidCallback` | ✅ | Called when user taps the item |

---

## Widget: `SidebarHeader` (new, `core/widgets/`)

Extracted from the duplicate header block in `VendorSidebar` and `AdminSidebar`.

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| *(none)* | — | — | Stateless; renders Labees logo SVG + brand name. No external inputs. |

---

## Widget: `AppDropdownField<T>` (new, `core/widgets/`)

Generic, reusable dropdown selection widget.

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `items` | `List<DropdownMenuItem<T>>` | ✅ | Selectable options |
| `value` | `T?` | ✅ | Currently selected value; `null` shows `hintText` |
| `hintText` | `String` | ✅ | Placeholder when no value selected |
| `onChanged` | `ValueChanged<T?>` | ✅ | Callback when selection changes; receives `null` on clear |
| `isClearable` | `bool` | ❌ (default `false`) | When `true`, a clear (✕) icon appears when a value is selected |
| `borderRadius` | `double?` | ❌ | Border radius override; defaults to `8.r` |

**Visual contract**:
- Container height: matches `AppTextFormField` content padding (48 h equivalent)
- Border: `OutlineInputBorder` with `AppColors.mainDarkBlueColor`, width `1.3`
- Dropdown arrow icon: `Icons.keyboard_arrow_down`, size `20.sp`, color `AppColors.mainDarkBlueColor`
- Clear icon (when `isClearable && value != null`): `Icons.close`, size `16.sp`, color `AppColors.mainDarkBlueColor`
- Text style: `TextStyles.cairo15DarkBlueRegular`
- Hint text style: `TextStyles.cairo15DarkBlueRegular` with reduced opacity

**State transitions**:
```
null (hint shown) ──[user selects]──▶ value shown
value shown ──[user taps clear]──▶ null (hint shown)   [only when isClearable=true]
value shown ──[user selects new]──▶ new value shown
```

---

## Shell Layouts

### `VendorDashboardShell` (new, `lib/features/vendor/presentation/widgets/`)

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `child` | `Widget` | ✅ | The routed content screen (provided by go_router) |
| `activeRoute` | `String` | ✅ | Current route path; passed from `GoRouterState.uri.path` |

**Layout**:
```
Row(
  children: [
    VendorSidebar(activeRoute: activeRoute),   ← left in LTR, right in RTL (Flutter Row auto-flips)
    Expanded(child: child),
  ]
)
```
Wrapped in `Scaffold(backgroundColor: AppColors.whiteColor)`.

### `AdminDashboardShell` (new, `lib/features/admin/presentation/widgets/`)

Same structure as `VendorDashboardShell` but uses `AdminSidebar`.

---

## Widget: `DashboardSectionHeader` (new, `core/widgets/`) — conditional

Extracted only if 2+ screens use an identical heading + subtitle pattern. Current candidates:

| Screen | Heading | Subtitle |
|--------|---------|----------|
| `VendorManageProductsScreen` | "Manage Products" | "Manage your product inventory and details" |
| `VendorDashboardScreen` | (TBD after read) | — |
| `AdminDashboardScreen` | (TBD after read) | — |

**Props** (if promoted):

| Prop | Type | Required | Description |
|------|------|----------|-------------|
| `title` | `String` | ✅ | Large heading text |
| `subtitle` | `String?` | ❌ | Optional smaller subtitle below heading |

If only one screen uses this pattern, it stays inline (§VIII Rule 1).
