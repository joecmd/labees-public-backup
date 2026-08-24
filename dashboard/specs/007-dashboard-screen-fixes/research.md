# Phase 0 Research: Dashboard Screen UI & Functional Fixes

All three open questions were resolved during `/speckit.clarify` (see spec §Clarifications). The
remaining items below capture the technical decisions that ground each requirement in the existing
codebase. No `NEEDS CLARIFICATION` markers remain.

---

## 1. Global text-selection / highlight color (FR-001)

- **Decision**: Add a `textSelectionTheme: TextSelectionThemeData(...)` to the `ThemeData` in
  `lib/labees_app.dart`, sourcing `selectionColor`, `cursorColor`, and `selectionHandleColor` from
  `AppColors`. The current `ThemeData` only sets `primaryColor` and `scaffoldBackgroundColor`, so the
  default Material violet/pink selection leaks through.
- **Rationale**: A single theme-level setting fixes selection color app-wide (every input/selectable
  region) with zero per-widget changes — the broadest, most maintainable fix.
- **Alternatives considered**: Per-`TextField` `cursorColor`/selection overrides (rejected: violates
  DRY, misses non-input selectable text); wrapping the app in a custom `SelectionArea` theme (rejected:
  unnecessary, doesn't cover form fields). If no existing `AppColors` constant is a perceptual match for
  the desired brand selection tint, add one to `app_colors.dart` first (Principle III).

## 2. Unified table loading presentation (FR-002)

- **Decision**: Make `core/widgets/app_table.dart` render the Users Management table's loading state for
  every consumer, so all table-bearing screens (orders, products, reviews, returns, users, vendor
  products) inherit the identical loading look. Callers pass an `isLoading` flag; the widget owns the
  presentation.
- **Rationale**: Users Management already shows the canonical loading; centralizing it in the shared
  `AppTable` removes per-screen drift and satisfies Principle VIII §A loading consistency.
- **Alternatives considered**: Copying the Users Management loading widget into each screen (rejected:
  duplication, drift risk).

## 3. Gender control reuse across forms and detail screens (FR-006, FR-017, FR-030)

- **Decision**: Reuse the existing vendor-creation gender control (`core/widgets/gender_toggle.dart` /
  the dropdown used in `add_new_user_vendor_form.dart`) on: the customer-creation form, Customer Details
  (edit mode), and Vendor Details (edit mode, replacing the brand-name field). Out of edit mode the
  control renders as a read-only field styled like the other info fields (Customer Details).
- **Rationale**: One gender control already exists and is the design reference; reusing it prevents
  overflow and visual inconsistency. The read/edit swap is trivial UI state → `setState`/conditional
  render, not Cubit state (Principle IX simple-UI rule).
- **Alternatives considered**: A new gender widget per screen (rejected: Principle X duplication).

## 4. Order-status lifecycle controls (FR-010 … FR-015)

- **Decision**: Canonical forward progression is `pending → preparing → outForDelivery → delivered`
  (from `OrderStatus` percentages 20/40/70/100). The update-status list offers only statuses *after* the
  current one in this ordered list. `cancellationRequested` (percentage 30) and `cancelled` (0) are
  excluded from the forward list; `cancellationRequested` is **never surfaced anywhere** in the order UI
  but **stays in the enum**. Button visibility:
  - Delivered → hide "Update Order Status" and "Cancel Order".
  - Cancelled → hide both buttons.
  - Rename the existing "Reject Order" action to "Cancel Order" (localization key + handler unchanged).
- **Rationale**: Matches the resolved clarification; uses the existing enum ordering rather than adding a
  new field. A small helper deriving the forward list from the current status keeps logic in one place.
- **Implementation note**: Derive the forward set by ordering the four lifecycle variants explicitly
  (do **not** sort by `percentage`, since `cancellationRequested`'s 30 sits between preparing/40 and
  would corrupt the order). Define an ordered `const` list of the four forward statuses and slice after
  the current index.
- **Alternatives considered**: Adding a new `order` field to the enum (rejected: percentages already
  encode order for the forward four; an explicit ordered list is clearer and avoids touching the enum).

## 5. Product Reviews rating filter (FR-043)

- **Decision**: Filter on the Product Reviews **list** screen, server-side, via the reviews endpoint's
  existing `rating` query param (1–5). Options: All Reviews, 5, 4, 3, 2, 1. "All Reviews" omits the
  param. The `rating` filter is added to the reviews API service call → repo → `ReviewsCubit` as a
  parameter on the existing fetch operation; the filter UI moves from the detail screen to the list
  screen.
- **Rationale**: Clarification-confirmed; the endpoint already supports `rating`, so this is wiring, not
  a new contract.
- **Alternatives considered**: Client-side filtering of a full fetch (rejected: violates pagination /
  Principle VI; the param exists).

## 6. Returns parity — issue type badge, omit status, drop vendor advance buttons (FR-032, FR-033, FR-042)

- **Decision**: In `process_returns_screen.dart` (admin) comment out the issue/return **status** from the
  filter row, card, and update controls; change the left card badge to display **issue type** instead of
  status. Make `vendor_returns_screen.dart` behave identically — same omit + badge changes — and comment
  out the vendor status-advance buttons (Move to Under Review / Resolve / Reject). Only the endpoint
  differs (vendor-scoped URL, identical request/response shape).
- **Rationale**: Clarification-confirmed. Status is a not-yet-supported concept this release; commenting
  out (not deleting) follows Principle V/VII dead-code exception with `// TODO(#<issue>):`.
- **Alternatives considered**: Deleting status code (rejected: must be reactivatable when the API
  supports it).

## 7. Categories & Store "Add Section" dialog-cancel blank-screen crash (FR-035, FR-046)

- **Decision**: Root cause is almost certainly an incorrect `Navigator`/dialog `context` being popped
  (popping the screen route instead of the dialog) or a `setState`-after-dispose path. Fix by using the
  dialog's own `dialogContext` for `Navigator.pop(dialogContext)` on Cancel and routing all dialogs
  through the shared `AppDialogs` helper. The same fix applies to Store Profile "Add Section".
- **Rationale**: A single shared dialog-dismiss pattern eliminates both crash sites and keeps theming
  consistent (also addresses FR-034 purple removal by using app-themed dialogs).
- **Alternatives considered**: Per-dialog ad-hoc fixes (rejected: same bug recurs; centralize in
  `AppDialogs`). *To be confirmed during implementation by reading the current dialog code.*

## 8. Manage Products & Product Reviews static-UI parity (FR-039, FR-040, FR-044)

- **Decision**: Treat `static_ui/lib/features/products/...` and `static_ui/lib/features/reviews/...` as
  the visual source of truth. Port the `product_listing_table` / `vendor_products_table` and
  `product_review_table` item layouts into the live screens, backing them with `AppTable` + the
  pagination row where the static UI lacks pagination. Wire data values only; preserve widget trees
  (Principle VII).
- **Rationale**: The live and static projects share identical folder/widget names, making a structural
  diff straightforward. Reuse the live `ProductsCubit` / `ReviewsCubit` and models.
- **Alternatives considered**: Redesigning the tables freehand (rejected: Principle VII forbids implicit
  redesign).

## 9. Image / logo upload mechanism (FR-020, FR-031, FR-047)

- **Decision**: Reuse the app's existing file-picker + upload path already used elsewhere in the
  dashboard (no new upload client). Wire it to: Add Product image, Add New User store logo ("Upload
  Logo"), and Edit Store Profile "Change Logo". On failure show an error and keep the previous image
  (edge case in spec).
- **Rationale**: Assumption in spec; avoids a parallel upload implementation (Principle X). *Exact helper
  located during implementation.*
- **Alternatives considered**: New per-screen upload code (rejected: duplication).

## 10. Save-then-reflect on edit screens (FR-004, FR-005, FR-016 context)

- **Decision**: After a successful update, the Cubit emits success carrying the saved/refreshed model and
  the screen rebuilds its fields from that state (Principle VIII success Pattern 1, state-driven),
  optionally confirming via `AppNotifications`. Fields must not silently reset on error — edits are
  retained and an error is shown (spec edge case).
- **Rationale**: Existing Cubits already follow loading/success/error triads; ensure the success payload
  re-populates controllers/fields rather than relying on stale initial state.
- **Alternatives considered**: Forcing a re-navigation/refetch (rejected: spec requires no manual
  refresh; also wasteful).

## 11. Validation reuse (FR-008, FR-009, FR-016, FR-026, FR-028)

- **Decision**: Use existing `core/helpers/app_regex.dart` patterns and the shared validators for name,
  email, phone, password. Any genuinely missing pattern is added to `app_regex.dart` (not inlined).
  Email validation warning rendered through `AppTextFormField`'s standard error styling.
- **Rationale**: Principle X; assumption confirmed in spec.

## 12. In-button loading spinner (FR-029)

- **Decision**: Use/extend `core/widgets/app_text_button.dart` so its loading state replaces only the
  button **text** with a sized `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` while the
  button frame remains. Apply to all three Add New User submit buttons.
- **Rationale**: Principle VIII §A.3 inline indicator + Principle X (extend core button, never wrap).
