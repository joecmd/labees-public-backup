# Research: Dashboard Shell Route & Generic Widgets Refactor

**Phase**: 0 | **Date**: 2026-04-04 | **Plan**: [plan.md](plan.md)

---

## Decision 1: ShellRoute Strategy

**Decision**: Two separate `ShellRoute` entries in `app_router.dart` — one for `/admin/*` and one for `/vendor/*`.

**Rationale**: A single shell would require runtime role-detection logic to decide which sidebar to render, coupling the layout to auth state. Two shells are self-contained: the admin shell renders `AdminSidebar`, the vendor shell renders `VendorSidebar`. The route tree already separates these namespaces cleanly.

**Alternatives considered**:
- *Single `ShellRoute` with route-prefix detection*: Would work but adds conditional logic to the shell builder. Rejected — violates Single Responsibility.
- *`StatefulShellRoute`*: Intended for bottom-nav tab UIs that preserve individual branch scroll positions. Overkill here — the sidebar has no independent navigation state to preserve. Rejected.

**Implementation note**: Each shell wraps its routes as nested `GoRoute` children. The `activeRoute` passed to the sidebar widget is derived from `state.uri.toString()` in the shell builder.

---

## Decision 2: Active Route Detection in Shell

**Decision**: Pass `GoRouterState.uri.path` (or `state.matchedLocation`) from the shell builder directly to the sidebar widget as the `activeRoute` string.

**Rationale**: The sidebar already uses `activeRoute == item.routePath` for highlighting. Supplying the current path from `GoRouterState` in the shell builder is the canonical go_router approach and requires zero new state management.

**Alternatives considered**:
- *`context.go_router.location` inside the sidebar*: Requires `GoRouter.of(context)` inside the widget — works but couples the sidebar to the router. Rejected for cleaner testability.
- *Cubit-driven active route*: Unnecessary overhead for a pure UI concern. Rejected per §VII Simple UI State rule.

---

## Decision 3: SidebarItem Model Consolidation

**Decision**: Promote a single `SidebarItem` model to `lib/core/widgets/sidebar_nav_item.dart` (alongside the shared `SidebarNavItem` widget). Both `VendorSidebar` and `AdminSidebar` use it, eliminating the current `SidebarItem` / `AdminSidebarItem` duplication.

**Rationale**: The two models are structurally identical (`icon`, `label`, `routePath`, optional `hasSubItems`). The admin sidebar has a private `_AdminSidebarNavItem` while the vendor sidebar uses a public `SidebarNavItem` — these are also functionally identical and should be merged into one shared `SidebarNavItem` in `core/widgets/`.

**Alternatives considered**:
- *Keep two separate models*: Violates DRY; a future field addition would require editing two files. Rejected.

---

## Decision 4: Sidebar Header / Profile Duplication

**Decision**: Extract a shared `SidebarHeader` widget (logo + brand name) to `core/widgets/`. The user profile section stays inside each sidebar widget because it will eventually show different data (admin name vs. vendor/brand-owner name).

**Rationale**: The header (Labees SVG logo + "Labees" text) is pixel-identical in both sidebars. The profile section is structurally identical today but is a placeholder — its data will diverge once auth state is wired in.

---

## Decision 5: AppDropdownField Implementation

**Decision**: Build `AppDropdownField<T>` as a generic `StatefulWidget` wrapping Flutter's `DropdownButtonHideUnderline` + `DropdownButton<T>`. Style using `AppColors`, `TextStyles`, and `flutter_screenutil` to match `AppTextFormField`.

**Rationale**: `DropdownButton` is well-tested, accessible, and handles overlay positioning automatically. `DropdownMenu` (Flutter 3.7+) is designed for text-search scenarios and has mandatory text-field chrome we don't want. A fully custom overlay approach adds complexity with no UX benefit for simple selection.

**Widget signature**:
```dart
class AppDropdownField<T> extends StatelessWidget {
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String hintText;
  final ValueChanged<T?> onChanged;
  final bool isClearable;        // shows ✕ icon when value != null
  final double? borderRadius;
}
```

**Alternatives considered**:
- *`DropdownMenu`*: Designed for combo-box / type-ahead inputs. Rejects `null` hint when no value selected. Rejected.
- *Custom `Overlay` + `CompositedTransformFollower`*: Maximum flexibility but ~150 lines of boilerplate for no user-visible benefit. Rejected.

---

## Decision 6: RTL Sidebar Position

**Decision**: Use a standard Flutter `Row` inside the shell's `builder`. Flutter `Row` respects the ambient `Directionality`; the sidebar (first child) automatically appears on the right in RTL contexts.

**Rationale**: `easy_localization` sets the `Directionality` at the app root when the Arabic locale is active. No manual `Directionality` widget or `TextDirection` checks needed in the shell.

**Validation**: Widget test must assert sidebar is the first/last child and that the `Directionality` of the parent is `TextDirection.rtl` when Arabic locale is active.

---

## Decision 7: Unauthenticated Redirect

**Decision**: Add a `redirect` callback to each dashboard `ShellRoute`. The callback reads a lightweight auth-state token (e.g., from `SharedPreferences` via `SharedPrefHelper`) and redirects to `LoginScreen.routePath` if no session is found.

**Rationale**: go_router's `redirect` is the standard mechanism for route guards. It runs before the shell builder, so no dashboard UI is ever rendered for unauthenticated users.

**Implementation note**: The redirect logic is a pure function (`String? Function(BuildContext, GoRouterState)`) — easily unit-testable. It does NOT instantiate a Cubit.

---

## Decision 8: Screen Decomposition Approach

**Decision**: Follow the §VIII decomposition rules strictly:
1. Screens that include `VendorSidebar`/`AdminSidebar` directly have those removed and their `Row` wrapper replaced with a bare `Scaffold` body (`Column` or content area only).
2. Repeated heading blocks (`Text` + `Gap` + sub-text) extracted to `DashboardSectionHeader` widget in `core/widgets/` if used by 2+ screens.
3. `ManageProductsSearchBar`, `ManageProductsFilterChip`, and similar feature-specific widgets stay in their feature `widgets/` folder.
4. `AppDropdownField` replaces the private `_DropdownField` in `add_product_right_panels.dart`.

**Screens confirmed to contain direct sidebar embedding (must be cleaned up)**:
All vendor screens reference `VendorSidebar(activeRoute: routePath)` in a `Row` at the top of their `build` method. All admin screens reference `AdminSidebar(activeRoute: routePath)` similarly. After the shell is introduced, these `Row` wrappers and sidebar instantiations are removed entirely.
