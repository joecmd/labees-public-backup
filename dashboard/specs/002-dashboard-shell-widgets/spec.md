# Feature Specification: Dashboard Shell Route & Generic Widgets Refactor

**Feature Branch**: `002-dashboard-shell-widgets`  
**Created**: 2026-04-04  
**Status**: Draft  
**Input**: User description: "Persistent sidebar via shell route, missing generic widgets (dropdown), enforce reuse of AppTextButton / AppTextFormField, and apply Clean Code / SOLID / DRY across the dashboard UI."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Persistent Sidebar Navigation (Priority: P1)

A logged-in user (admin or vendor) navigates between dashboard sections without seeing the sidebar flicker, re-render, or lose its state. The sidebar stays mounted while only the main content area changes.

**Why this priority**: This is the foundation for all dashboard navigation. Without a shell route the sidebar re-mounts on every page change, causing visual glitches and making deeper refactors harder.

**Independent Test**: A tester can open the dashboard, click every sidebar link in sequence, and observe that the sidebar never disappears or reloads between transitions. Each destination screen displays the correct active highlight on the sidebar item.

**Acceptance Scenarios**:

1. **Given** a vendor is on the Dashboard screen, **When** they click "Products" in the sidebar, **Then** the main content area navigates to the Manage Products screen while the sidebar remains visually identical and highlights "Products".
2. **Given** a vendor is on any dashboard screen, **When** they tap the "Store Settings" item, **Then** the sub-items (Manage Store, Payment Information, Tax Information) expand inline within the sidebar without navigating away.
3. **Given** an admin is on any dashboard screen, **When** they click any admin sidebar item, **Then** the correct admin screen loads in the content area and the sidebar reflects the active route.
4. **Given** any user is on an auth screen (login, OTP, reset password), **When** they view the screen, **Then** no sidebar is rendered.

---

### User Story 2 - Generic Dropdown Widget (Priority: P2)

A developer building any dashboard screen can use a single reusable dropdown component to let users select a value from a list of options, with consistent styling matching the design system.

**Why this priority**: The "Category" filter on Manage Products and the "Category" / "Collection" fields on Add Product all need a functional dropdown. Without a shared widget each screen re-implements its own version, violating DRY.

**Independent Test**: Open Manage Products, click the "Category" filter chip — a dropdown appears with category options, selecting one filters the table. The same widget is confirmed reused on the Add Product screen.

**Acceptance Scenarios**:

1. **Given** a vendor is on the Manage Products screen, **When** they tap the "Category" dropdown, **Then** a list of available categories appears and they can select one to filter the product table.
2. **Given** a vendor is on the Add Product screen, **When** they tap the "Category" field, **Then** the same dropdown widget opens allowing selection of a product category.
3. **Given** the dropdown is open, **When** the user taps outside it, **Then** the dropdown closes without making a selection.
4. **Given** a dropdown field has no options loaded, **When** a user opens it, **Then** an appropriate empty-state message is shown.

---

### User Story 3 - Consistent Core Widget Usage (Priority: P3)

Every form field and primary action button across the entire dashboard uses the shared `AppTextFormField` and `AppTextButton` components, so visual and behavioural changes need only be made in one place.

**Why this priority**: Duplicate custom implementations in feature screens mean future design changes must be applied in many places. Centralising ensures consistency with less maintenance cost.

**Independent Test**: Audit every screen for inline `TextFormField` or `ElevatedButton` constructions — none should exist once this story is complete. Changing the button colour in the core widget should propagate everywhere immediately.

**Acceptance Scenarios**:

1. **Given** any dashboard screen contains a text input, **When** a developer inspects it, **Then** it uses `AppTextFormField` with no custom wrapper or parallel implementation.
2. **Given** any dashboard screen contains a primary action button (e.g., "Add New Product", "Save Changes"), **When** a developer inspects it, **Then** it uses `AppTextButton` with no custom `ElevatedButton` or parallel wrapper.
3. **Given** the core `AppTextButton` loading state is triggered, **When** an async operation is in progress, **Then** the spinner appears consistently across all screens that use it.

---

### User Story 4 - DRY Widget Decomposition (Priority: P3)

Repeated UI patterns across screens (section headings, stat cards, filter chip rows, search bars) are extracted into shared widgets, eliminating duplicated layout code.

**Why this priority**: Multiple screens repeat the same heading style, stat-card row, and filter-chip patterns verbatim. Extracting them reduces file lengths below the 300-line limit and makes future changes trivial.

**Independent Test**: Verify that the same heading/stat-card widget instance is imported and used in all screens that previously duplicated those layouts; no screen exceeds 300 lines.

**Acceptance Scenarios**:

1. **Given** two or more screens share an identical UI pattern, **When** a developer traces the widget tree, **Then** they find a single shared widget definition rather than duplicate code.
2. **Given** a shared widget is updated, **When** any screen that uses it is rebuilt, **Then** the change is reflected without additional edits.

---

### Edge Cases

- What happens when a deep-linked URL is opened directly (e.g., `/vendor/products`) — the shell route and sidebar must still render correctly without the user having navigated there manually.
- What happens when a vendor navigates to an admin-only route — the routing guard must redirect without rendering a broken layout.
- What happens when an unauthenticated user opens a dashboard URL directly — the shell MUST redirect to `/login` before rendering any dashboard UI.
- What happens when the sidebar sub-items (Store Settings) are open and the user navigates away — the expansion state may reset on return (acceptable default behaviour).
- What happens when a dropdown has a very long list of options — the list must be scrollable without overflowing the viewport.

---

## Clarifications

### Session 2026-04-04

- Q: In Arabic (RTL) mode, should the sidebar mirror to the right side of the screen? → A: Yes — sidebar mirrors to right side in RTL (Arabic).
- Q: If a user is not logged in and navigates directly to a dashboard route, what should happen? → A: Redirect to `/login`; no dashboard UI shown to unauthenticated users.
- Q: Should `AppDropdownField` support clearing the selected value? → A: Optional — a clear/reset action is shown only when the caller explicitly enables it.

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The dashboard MUST use a persistent shell layout so that the sidebar remains mounted across all non-auth screen transitions. The shell layout MUST respect the active locale direction: the sidebar is rendered on the left in LTR (English) and on the right in RTL (Arabic).
- **FR-002**: The vendor sidebar and admin sidebar MUST be rendered exclusively by the shell layout; individual screens MUST NOT include the sidebar widget directly.
- **FR-003**: Each sidebar navigation item MUST navigate to its associated screen when tapped, updating the active-highlight state immediately.
- **FR-004**: The shell layout MUST NOT render for any auth route (`/login` and its children).
- **FR-004a**: The shell MUST redirect unauthenticated users to `/login` before rendering any dashboard content; no dashboard UI (including the sidebar) is shown to users who are not logged in.
- **FR-005**: A generic `AppDropdownField` widget MUST exist in `core/widgets/` and be used wherever a dropdown selection is needed across the dashboard.
- **FR-006**: `AppDropdownField` MUST accept a typed list of labelled options, a current selection, a hint text, and an `onChanged` callback. It MUST also accept an optional `isClearable` flag; when enabled, a clear/reset control is shown that returns the field to its unselected (hint) state.
- **FR-007**: `AppDropdownField` MUST follow the same visual design system tokens (colours, border radius, font styles) as `AppTextFormField`.
- **FR-008**: Every primary action button across all dashboard screens MUST use `AppTextButton`; direct use of `ElevatedButton` or `TextButton` in screen/feature widgets is forbidden.
- **FR-009**: Every text input across all dashboard screens MUST use `AppTextFormField`; direct use of `TextFormField` or `TextField` in screen/feature widgets is forbidden.
- **FR-010**: Any UI pattern (heading block, stat-card row, filter-chip row, search bar) that appears in two or more screens MUST be extracted into a shared widget in `core/widgets/` or the appropriate feature widgets directory.
- **FR-011**: No screen file MUST exceed 300 lines after refactoring.
- **FR-012**: The private `_DropdownField` widget in the Add Product screen MUST be replaced with the new `AppDropdownField` core widget.

### Key Entities

- **Shell Route**: A layout wrapper that renders the appropriate sidebar (admin or vendor, determined by the active route prefix) alongside a child content area that changes per navigation event.
- **Sidebar Navigation Item**: A labelled, icon-bearing, tappable entry that maps to a specific dashboard route and reflects the active state visually.
- **AppDropdownField**: A reusable selection widget presenting a labelled list of options with design-system-consistent styling, accepting options, a selected value, hint text, a change callback, and an optional `isClearable` flag that reveals a clear control when enabled.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Zero visual sidebar re-renders are observable when navigating between any two dashboard screens (verified by visual inspection or widget-test assertions confirming the sidebar widget key is unchanged across navigations).
- **SC-002**: 100% of dashboard screens use `AppTextButton` and `AppTextFormField` — zero direct usages of `ElevatedButton`, `TextButton`, `TextFormField`, or `TextField` remain in feature screen or widget files after the refactor.
- **SC-003**: The `AppDropdownField` widget is the single dropdown implementation across all screens; zero private or duplicated dropdown widgets remain in the codebase.
- **SC-004**: All screen files remain at or under 300 lines (measurable via line count on each screen file).
- **SC-005**: All existing navigation flows continue to work correctly after refactoring — every sidebar link reaches its correct destination screen with no regression (verified by smoke-testing each route).

---

## Assumptions

- The authenticated user role (admin vs. vendor) can be determined from the active route prefix (`/admin/` vs. `/vendor/`) so the shell can render the correct sidebar without coupling to auth state directly.
- Auth screens (`/login` and all sub-routes) are completely outside the shell and will not be affected by this refactoring.
- The admin sidebar and vendor sidebar share the same visual design language; they differ only in their navigation item lists.
- Dropdown option data (e.g., product categories, collections) is provided to `AppDropdownField` by the calling widget or Cubit; `AppDropdownField` itself is a pure UI component and does not fetch data.
- The "Store Settings" sub-item expansion in the vendor sidebar remains local UI state managed with `StatefulWidget`/`setState` (not a Cubit), consistent with the Simple UI State rule in the project constitution.
- All localisable strings introduced in this refactor will be added to both `assets/langs/en.json` and `assets/langs/ar.json`.
- The shell layout adapts to the active locale direction: sidebar on the left in LTR (English), on the right in RTL (Arabic). The main content area fills the remaining space in both cases.
- Screens that already correctly use `AppTextButton` and `AppTextFormField` will be left unchanged unless they also violate another requirement (e.g., over 300 lines or contain a duplicate dropdown).
