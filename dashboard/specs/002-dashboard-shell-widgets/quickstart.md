# Quickstart: Dashboard Shell Route & Generic Widgets Refactor

**Date**: 2026-04-04 | **Branch**: `002-dashboard-shell-widgets`

---

## Prerequisites

- Flutter SDK (Dart 3.8+) installed and on PATH
- Project dependencies installed: `flutter pub get`
- Working directory: `d:\Work-Coding\flutter projects\Labees\labees_dashboard`

---

## Development Workflow

### 1. Run on Chrome

```bash
flutter run -d chrome
```

### 2. Hot Reload / Hot Restart

- `r` → Hot reload (preserves state)
- `R` → Hot restart (resets state)
- `q` → Quit

### 3. After Code Generation Changes

If you add new `@freezed` states or `@JsonSerializable` models (unlikely in this pure UI refactor):

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. After Adding Localisation Keys

```bash
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization
```

### 5. Lint Check (required before merge)

```bash
flutter analyze
```

Zero warnings required.

### 6. Tests

```bash
flutter test
```

---

## Implementation Order

Work through these in sequence — each step is independently testable.

### Step 1 — Promote shared widgets to `core/`

1. Move `SidebarNavItem` from `lib/features/vendor/presentation/widgets/` → `lib/core/widgets/`
2. Move `SidebarItem` model into `lib/core/widgets/sidebar_nav_item.dart` (same file, above the widget)
3. Delete `AdminSidebarItem` from `admin_sidebar.dart`; replace with `SidebarItem` from core
4. Delete `_AdminSidebarNavItem` from `admin_sidebar.dart`; replace with `SidebarNavItem` from core
5. Create `lib/core/widgets/sidebar_header.dart` — extract the logo+brand-name container from both sidebars
6. Update both sidebars to use `SidebarHeader` and `SidebarNavItem` from core
7. **Test**: `flutter run -d chrome` → both sidebar variants render identically to before

### Step 2 — Create `AppDropdownField`

1. Create `lib/core/widgets/app_dropdown_field.dart` (see widget API contract)
2. Replace `_DropdownField` in `lib/features/vendor/presentation/widgets/add_product_right_panels.dart` with `AppDropdownField`
3. Replace `ManageProductsFilterChip` dropdown usage (category filter) with `AppDropdownField`
4. **Test**: Verify dropdown opens, selects, clears (when `isClearable: true`)

### Step 3 — Create shell layout widgets

1. Create `lib/features/admin/presentation/widgets/admin_dashboard_shell.dart`
2. Create `lib/features/vendor/presentation/widgets/vendor_dashboard_shell.dart`
3. **Test**: Render each shell with a placeholder child; confirm sidebar visible

### Step 4 — Wire ShellRoutes in `app_router.dart`

1. Wrap all `/admin/*` `GoRoute` entries in an admin `ShellRoute` using `AdminDashboardShell`
2. Wrap all `/vendor/*` `GoRoute` entries in a vendor `ShellRoute` using `VendorDashboardShell`
3. Add `redirect` callback for unauthenticated guard (reads from `SharedPrefHelper`)
4. **Test**: Navigate every sidebar link; confirm sidebar stays mounted

### Step 5 — Remove inline sidebars from screens

For each screen file:
1. Remove the `VendorSidebar(...)` or `AdminSidebar(...)` widget reference
2. Remove the outer `Row(children: [sidebar, Expanded(...)])` wrapper
3. Ensure the screen's `Scaffold` body is the direct content
4. **Test after each screen**: Route to that screen; sidebar still visible (from shell)

### Step 6 — Replace non-core buttons and fields

Grep for remaining violations:
```bash
# Find ElevatedButton usage in feature files
grep -rn "ElevatedButton" lib/features/
# Find TextFormField / TextField usage in feature files
grep -rn "TextFormField\|TextField" lib/features/
```

Replace each with `AppTextButton` or `AppTextFormField` as appropriate.

### Step 7 — Extract repeated heading pattern (if applicable)

1. Check if `DashboardSectionHeader` is needed (2+ screens with identical heading+subtitle)
2. If yes: create `lib/core/widgets/dashboard_section_header.dart` and update screens
3. If no: leave headings inline per §VIII Rule 1

### Step 8 — Line count audit

```bash
# Check all screen files for > 300 lines
find lib/features -name "*_screen.dart" | xargs wc -l | sort -rn | head -20
```

Refactor any file still over 300 lines by extracting feature widgets per §VIII rules.

---

## Verification Checklist

- [ ] All sidebar links navigate correctly (no regressions)
- [ ] Sidebar does NOT re-mount between navigations (check with Flutter DevTools widget inspector)
- [ ] Arabic locale: sidebar appears on the right
- [ ] `AppDropdownField` opens, selects, clears correctly
- [ ] `flutter analyze` returns zero warnings
- [ ] No `ElevatedButton`, `TextButton`, `TextFormField`, or `TextField` in `lib/features/`
- [ ] All screen files ≤ 300 lines
- [ ] Unauthenticated access to `/vendor/*` or `/admin/*` redirects to `/login`
