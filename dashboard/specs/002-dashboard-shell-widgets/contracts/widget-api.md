# Widget API Contracts: Dashboard Shell Route & Generic Widgets Refactor

**Phase**: 1 | **Date**: 2026-04-04

---

## Contract 1: AppDropdownField<T>

**File**: `lib/core/widgets/app_dropdown_field.dart`  
**Type**: Generic `StatelessWidget`  
**Consumer**: Any dashboard screen or feature widget requiring a dropdown selector

### Constructor

```
AppDropdownField<T>({
  required List<DropdownMenuItem<T>> items,
  required T? value,
  required String hintText,
  required ValueChanged<T?> onChanged,
  bool isClearable = false,
  double? borderRadius,
})
```

### Behaviour Contract

| Scenario | Expected Result |
|----------|----------------|
| `value == null` | Renders `hintText` in hint style; no clear icon |
| `value != null && isClearable == false` | Renders selected item label; no clear icon |
| `value != null && isClearable == true` | Renders selected item label; clear (✕) icon visible |
| User taps clear icon | `onChanged(null)` called |
| User selects an item | `onChanged(selectedValue)` called |
| `items` is empty | Dropdown opens but shows empty list (no crash) |
| Dropdown opens | Positioned below field; scrollable if list overflows viewport |

### Visual Specification

```
┌─────────────────────────────────────────────────┐
│  Selected value  (or hint text)        ▼  [✕]   │  ← height matches AppTextFormField
└─────────────────────────────────────────────────┘
Border: AppColors.mainDarkBlueColor, 1.3px, radius 8.r
Text: TextStyles.cairo15DarkBlueRegular
Hint opacity: 0.6
Arrow icon: Icons.keyboard_arrow_down, 20.sp
Clear icon: Icons.close, 16.sp (visible only when isClearable && value != null)
```

---

## Contract 2: VendorDashboardShell

**File**: `lib/features/vendor/presentation/widgets/vendor_dashboard_shell.dart`  
**Type**: `StatelessWidget`  
**Consumer**: `app_router.dart` — `ShellRoute` builder for `/vendor/*`

### Constructor

```
VendorDashboardShell({
  required Widget child,
  required String activeRoute,
})
```

### Behaviour Contract

| Scenario | Expected Result |
|----------|----------------|
| LTR locale active | Sidebar on left; content area fills remaining width |
| RTL locale (Arabic) active | Sidebar on right; content area fills remaining width |
| Route changes | `child` widget swaps; `VendorSidebar` widget unchanged (no re-mount) |
| `activeRoute` matches a sidebar item | That item renders with active highlight |
| Unauthenticated (redirected before shell) | Shell never rendered |

---

## Contract 3: AdminDashboardShell

**File**: `lib/features/admin/presentation/widgets/admin_dashboard_shell.dart`  
**Type**: `StatelessWidget`  
**Consumer**: `app_router.dart` — `ShellRoute` builder for `/admin/*`

Identical contract to `VendorDashboardShell` with `AdminSidebar` substituted.

---

## Contract 4: SidebarNavItem (promoted to core)

**File**: `lib/core/widgets/sidebar_nav_item.dart`  
**Type**: `StatelessWidget`  
**Consumer**: `VendorSidebar`, `AdminSidebar`

### Constructor

```
SidebarNavItem({
  required IconData icon,
  required String label,
  required bool isActive,
  required VoidCallback onTap,
})
```

### Behaviour Contract

| Scenario | Expected Result |
|----------|----------------|
| `isActive == true` | Background: `AppColors.sidebarActiveItemBg`, filled pill/rounded rect |
| `isActive == false` | Background: transparent |
| Tapped | `onTap()` called |

---

## Contract 5: SidebarHeader (new core widget)

**File**: `lib/core/widgets/sidebar_header.dart`  
**Type**: `StatelessWidget` (no props)  
**Consumer**: `VendorSidebar`, `AdminSidebar`

Renders a fixed-height (`75.h`) dark-blue container with the Labees SVG logo and brand name centered. No external inputs.

---

## Routing Contract: Dashboard ShellRoutes

**File**: `lib/core/routing/app_router.dart`

### Before (flat GoRoutes)
```
GoRouter(routes: [
  ShellRoute(/* auth */),
  GoRoute(path: '/admin/dashboard', ...),
  GoRoute(path: '/admin/users', ...),
  GoRoute(path: '/vendor/dashboard', ...),
  GoRoute(path: '/vendor/products', ...),
  ...
])
```

### After (two ShellRoutes for dashboard namespaces)
```
GoRouter(
  redirect: _globalRedirect,   ← unauthenticated guard
  routes: [
    ShellRoute(/* auth — unchanged */),
    ShellRoute(
      builder: (ctx, state, child) => AdminDashboardShell(
        child: child,
        activeRoute: state.uri.path,
      ),
      routes: [
        GoRoute(path: AdminDashboardScreen.routePath, ...),
        GoRoute(path: AdminUsersManagementScreen.routePath, ...),
        // ... all /admin/* routes
      ],
    ),
    ShellRoute(
      builder: (ctx, state, child) => VendorDashboardShell(
        child: child,
        activeRoute: state.uri.path,
      ),
      routes: [
        GoRoute(path: VendorDashboardScreen.routePath, ...),
        GoRoute(path: VendorManageProductsScreen.routePath, ...),
        // ... all /vendor/* routes
      ],
    ),
  ],
)
```

**All existing `ScreenClass.routePath` values are unchanged** — no deep-link regression.

---

## Migration Contract: Per-Screen Cleanup

Every vendor and admin screen currently has this pattern:

```dart
// BEFORE — remove this
Scaffold(
  body: Row(
    children: [
      VendorSidebar(activeRoute: routePath),  // ← DELETE
      Expanded(child: /* content */),
    ],
  ),
)
```

After the shell is added, screens are simplified to:

```dart
// AFTER — screen owns only its content
Scaffold(
  backgroundColor: AppColors.whiteColor,
  body: /* content directly, no Row or sidebar */,
)
```
