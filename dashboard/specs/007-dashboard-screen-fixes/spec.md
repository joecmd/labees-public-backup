# Feature Specification: Dashboard Screen UI & Functional Fixes

**Feature Branch**: `007-dashboard-screen-fixes`
**Created**: 2026-06-25
**Status**: Draft
**Input**: User description: "Batch of dashboard screen fixes addressing UI inconsistencies (highlight color, table loading), reflecting saved edits back into fields, validation gaps, gender input controls, order status flow, product add/edit functionality, returns type display, category dialog crashes, vendor product management parity with static UI, review filtering, store profile rendering, and logo upload wiring."

## Clarifications

### Session 2026-06-25

- Q: Canonical forward order-status progression for the update-status list? → A: pending → preparing → out for delivery → delivered; `cancellationRequested` and `cancelled` are excluded from the forward progression. `cancellationRequested` is fully ignored in the UI (never shown or selectable) but MUST remain in the `OrderStatus` enum.
- Q: Product Reviews star filter — options and mechanism? → A: Filter options are All Reviews, 5, 4, 3, 2, and 1. Filtering is server-side using the reviews endpoint's existing `rating` query param (1–5; omitted for "All Reviews").
- Q: Vendor Returns — keep or drop the status-advance buttons? → A: Drop them. Comment out the vendor status-advance buttons (Move to Under Review / Resolve / Reject) so Vendor Returns matches Process Returns exactly, including the status-omit and issue-type-badge changes; only the endpoint differs.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Consistent app theming and table loading (Priority: P1)

A dashboard operator navigates across screens and sees a coherent brand identity: selecting/highlighting text uses the app's brand color (not the default violet/pink), and every data table presents the same loading appearance as the table on the Users Management screen.

**Why this priority**: These are global, cross-cutting visual defects that affect every screen and undermine the perceived quality of the entire dashboard. Fixing them yields the broadest improvement.

**Independent Test**: Highlight text in any input/selectable area and confirm the selection color matches the app palette; trigger a load on any table-bearing screen and confirm the loading state visually matches the Users Management table loading.

**Acceptance Scenarios**:

1. **Given** any screen with selectable or editable text, **When** the user highlights text, **Then** the highlight color is the app brand color, not violet/pink.
2. **Given** any screen containing an app table, **When** its data is loading, **Then** the loading presentation matches the Users Management screen table loading.

---

### User Story 2 - Edits reflect immediately after saving (Priority: P1)

An admin edits a customer, vendor, or their own profile, saves, and immediately sees the updated values reflected in the on-screen fields without needing to leave and re-enter the screen.

**Why this priority**: Saved changes silently disappearing from view makes operators distrust the system and re-submit edits, risking data confusion. Core data-integrity perception.

**Independent Test**: Edit a field on Edit Profile, Customer Details, and Vendor Details; save; confirm the field shows the new value without manual refresh or re-navigation.

**Acceptance Scenarios**:

1. **Given** the Edit Profile screen with changed values, **When** the user saves successfully, **Then** the fields display the newly saved values.
2. **Given** the Customer Details screen in edit mode with changed values, **When** the user saves successfully, **Then** the displayed fields reflect the saved values.
3. **Given** the Vendor Details screen in edit mode with changed values, **When** the user saves successfully, **Then** the displayed fields reflect the saved values.
4. **Given** the Edit Profile screen, **When** the email field renders, **Then** it is visually distinguished as read-only/disabled and cannot be edited.

---

### User Story 3 - Correct order status lifecycle controls (Priority: P1)

An operator viewing an order sees status actions that match the order's real lifecycle: a "Cancel Order" action (not "Reject Order"), a status-update list showing only statuses still ahead of the current one, and no contradictory or out-of-context actions for cancelled or delivered orders.

**Why this priority**: Order status drives fulfillment operations; mislabeled or invalid actions can cause incorrect status transitions and operational errors.

**Independent Test**: Open orders in pending, delivered, and cancelled states and confirm the visible actions and status options behave per the rules below.

**Acceptance Scenarios**:

1. **Given** an order detail view, **When** the action row renders, **Then** the cancellation action is labeled "Cancel Order" instead of "Reject Order".
2. **Given** an order at a given status, **When** the user opens the update-status list, **Then** only statuses that come after the current status in the lifecycle are offered.
3. **Given** an order that has reached the final delivered status, **When** the action row renders, **Then** no "Update Order Status" button is shown.
4. **Given** a cancelled order, **When** the detail view renders, **Then** neither "Update Order Status" nor "Cancel Order" buttons are shown.
5. **Given** a delivered order, **When** the detail view renders, **Then** the "Cancel Order" button is not shown.
6. **Given** a cancelled order, **When** the status is displayed, **Then** the "cancellation requested" interim state is not shown as the current status.

---

### User Story 4 - Functional Add/Edit Product screen (Priority: P1)

A vendor adds or edits a product with all inputs working end to end: image upload, general info, pricing, color options, SKU, a category list scoped to the subcategories of the selected collection, validated fields, and working save/delete actions whose primary button reads "Add Product" when creating and "Save Changes" when editing.

**Why this priority**: Product creation/editing is a core revenue workflow; if any part is non-functional, vendors cannot list or maintain inventory.

**Independent Test**: Create a new product (button reads "Add Product") and edit an existing one (button reads "Save Changes"); confirm image upload, all fields, subcategory scoping, validation, save, and delete each work.

**Acceptance Scenarios**:

1. **Given** the Add Product screen, **When** the user uploads an image, **Then** the image is uploaded and shown.
2. **Given** the screen, **When** the user enters general info, pricing, color options, and SKU, **Then** the values are captured and persisted on save.
3. **Given** a selected collection (main category), **When** the category control opens, **Then** it lists only the subcategories of that collection.
4. **Given** the create variant of the screen, **When** the primary action renders, **Then** its label reads "Add Product"; in edit mode it reads "Save Changes".
5. **Given** the edit variant, **When** the user taps delete, **Then** the product is deleted.
6. **Given** any required field is empty or invalid, **When** the user attempts to save, **Then** validation messages prevent submission.

---

### User Story 5 - Validated, consistent Add New User flows (Priority: P2)

An admin creating a vendor, customer, or admin user gets validated inputs across all three forms, a consistent app-themed date picker (the customer date is manually selected like the vendor flow), a gender dropdown matching the vendor form, an in-button loading indicator (the button text is replaced by a spinner, not the whole button), and a working store logo upload labeled "Upload Logo".

**Why this priority**: User creation is frequent and error-prone without validation; consistency reduces operator mistakes.

**Independent Test**: Submit each of the three forms with invalid and valid data; confirm validation, the themed date picker on the customer form, the gender dropdown, the in-button spinner, and a functioning "Upload Logo" action.

**Acceptance Scenarios**:

1. **Given** any of the three creation forms, **When** the user submits with invalid/empty fields, **Then** validation blocks submission with messages.
2. **Given** the customer form, **When** the user sets the date of birth, **Then** an app-themed date picker requiring manual selection is used (matching the vendor flow).
3. **Given** the customer form, **When** the user selects gender, **Then** the same gender dropdown used in the vendor creation form is presented.
4. **Given** the create-user button, **When** creation is in progress, **Then** the button's text is replaced by a progress indicator while the button itself remains.
5. **Given** the vendor store section, **When** the logo control renders, **Then** it is labeled "Upload Logo" and uploading a logo works.

---

### User Story 6 - Customer Details gender, search, and validation polish (Priority: P2)

An admin on Customer Details sees a non-overflowing gender control (dropdown in edit mode, read-only field otherwise), order history that loads results exactly once per search/fetch, a cleanly presented email validation message, and validation on all editable fields.

**Why this priority**: These defects degrade a frequently used admin screen but are localized.

**Independent Test**: Toggle edit mode and confirm the gender control; perform an order-history search and confirm a single load; enter an invalid email and other invalid fields and confirm clean validation.

**Acceptance Scenarios**:

1. **Given** Customer Details in edit mode, **When** the gender control renders, **Then** it is the vendor-form gender dropdown and does not overflow; out of edit mode it renders as a read-only field like the other fields.
2. **Given** the order history panel, **When** a normal fetch or a search runs, **Then** the result list loads exactly once (no duplicate load).
3. **Given** an invalid email entry, **When** validation triggers, **Then** the warning is presented cleanly (consistent with app styling).
4. **Given** other editable fields with invalid input, **When** the user saves, **Then** validation prevents submission with messages.

---

### User Story 7 - Vendor Details gender, validation, chart, and product loading (Priority: P2)

An admin on Vendor Details edits validated fields, sees a gender dropdown (vendor-form style) instead of the brand name, views a revenue chart that always renders gridlines and a faint placeholder bar even when values are zero, and sees a proper loading state when searching vendor products.

**Why this priority**: Improves a key admin oversight screen; localized scope.

**Independent Test**: Edit fields and confirm validation; confirm gender dropdown replaces brand name in edit mode; view a vendor with zero revenue and confirm gridlines/placeholder bar; search vendor products and confirm the order-history-style loading.

**Acceptance Scenarios**:

1. **Given** Vendor Details in edit mode, **When** the editable fields are present, **Then** all have validation.
2. **Given** Vendor Details, **When** the info panel renders, **Then** the brand name is not shown and a gender dropdown (vendor-form style) is shown in edit mode instead.
3. **Given** a vendor with zero chart values, **When** the performance chart renders, **Then** horizontal gridlines (like Sales Performance) and a faint placeholder bar are shown to indicate the empty data point.
4. **Given** a vendor product search, **When** results load, **Then** the loading presentation matches the Customer Details order-history loading.

---

### User Story 8 - Returns screens show issue type and omit return status (Priority: P2)

An operator processing returns (admin and vendor) sees the issue/return status omitted from the filter, card, and update controls, and the left card badge displays the issue type instead of status. The vendor returns screen behaves identically to the admin one, differing only by endpoint.

**Why this priority**: Aligns returns handling with the intended workflow and removes a not-yet-supported status concept.

**Independent Test**: Open admin and vendor returns; confirm status is absent from filter/card/update and the card badge shows issue type; confirm vendor screen matches admin behavior.

**Acceptance Scenarios**:

1. **Given** the Process Returns screen, **When** filters, cards, and update controls render, **Then** the issue/return status is omitted (commented out).
2. **Given** a return card, **When** it renders, **Then** the left badge shows the issue type instead of the status.
3. **Given** the Vendor Returns screen, **When** it loads, **Then** it behaves exactly like Process Returns — including the status-omit and issue-type-badge changes and with the status-advance buttons removed — using only the vendor endpoint (same request/response shape).

---

### User Story 9 - Categories management without purple theming and dialog crashes (Priority: P2)

An admin managing categories sees app-themed (non-purple) expandable category widgets and dialogs, can cancel any add/edit/delete dialog without the screen going blank, sees no divider lines at the top/bottom of an expanded tile, and has edit dialogs pre-filled with the category's current data.

**Why this priority**: A blanking screen on cancel is a functional blocker; theming and pre-fill are quality fixes on the same screen.

**Independent Test**: Open add/edit/delete dialogs for main and subcategories; cancel each and confirm the screen remains intact; expand a tile and confirm no top/bottom lines; open an edit dialog and confirm fields are pre-filled; confirm no purple coloring.

**Acceptance Scenarios**:

1. **Given** the categories screen and its dialogs, **When** they render, **Then** no purple/violet coloring is present (app palette used).
2. **Given** any add/edit/delete dialog for a main or sub category, **When** the user taps Cancel, **Then** the dialog closes and the screen remains rendered (no blank/white screen).
3. **Given** an expanded category tile, **When** it is open, **Then** there are no divider lines at its top and bottom.
4. **Given** an edit action on a category, **When** the dialog opens, **Then** its fields are pre-populated with the category's existing data.

---

### User Story 10 - Vendor Manage Products matches static UI and works (Priority: P2)

A vendor on Manage Products sees the screen styled like the static UI reference, with a working category dropdown, a product listing table that matches the static UI item layout (using the app table with pagination if the static UI lacks one), and working search and filters.

**Why this priority**: Brings the vendor product management screen to design parity and restores broken filtering.

**Independent Test**: Compare the screen to the static UI; use the category dropdown, search, and filters; page through products.

**Acceptance Scenarios**:

1. **Given** the Manage Products screen, **When** it renders, **Then** its layout matches the static UI screen.
2. **Given** the category dropdown, **When** the user selects a category, **Then** the listing filters accordingly.
3. **Given** the product listing, **When** it renders, **Then** it uses the static UI's product listing table item layout, backed by the app table with pagination if needed.
4. **Given** search and filter inputs, **When** the user uses them, **Then** the listing reflects the applied search/filters.

---

### User Story 11 - Product Reviews filtering and static-UI item layout (Priority: P3)

A vendor on Product Reviews filters by rating (All Reviews, 5, 4, 3, 2, 1) on this screen (not on the detail screen) using the reviews endpoint's `rating` query param, and the table items match the static UI's product reviews layout.

**Why this priority**: A usability refinement on a secondary screen.

**Independent Test**: Apply each rating filter (All Reviews, 5, 4, 3, 2, 1) on the reviews list and confirm filtering happens here via the endpoint's `rating` param; confirm item layout matches the static UI.

**Acceptance Scenarios**:

1. **Given** the Product Reviews screen, **When** a rating filter (All Reviews, 5, 4, 3, 2, or 1) is used, **Then** filtering occurs on this screen (via the `rating` query param) rather than the detail screen.
2. **Given** the reviews table, **When** it renders, **Then** its items match the static UI product reviews layout.

---

### User Story 12 - Store Profile rendering and add-section dialog stability (Priority: P3)

A vendor on Store Profile sees the store image and name rendered in their correct places, and can open the "Add Section" dialog without the screen blanking (same fix as the categories cancel issue).

**Why this priority**: Polish and stability on the vendor store screen.

**Independent Test**: Load Store Profile and confirm image/name appear; open Add Section and confirm the screen stays intact.

**Acceptance Scenarios**:

1. **Given** the Store Profile screen, **When** the hero renders, **Then** the store image and name appear in their correct positions.
2. **Given** the Add Section action, **When** the dialog opens (and is dismissed), **Then** the screen does not blank/white out.

---

### User Story 13 - Edit Store Profile logo upload (Priority: P3)

A vendor on Edit Store Profile uses a working "Change Logo" control that picks and uploads a new store logo.

**Why this priority**: Completes the store branding workflow; low frequency.

**Independent Test**: Tap Change Logo, pick an image, and confirm the upload occurs and the logo updates.

**Acceptance Scenarios**:

1. **Given** the Edit Store Profile screen, **When** the user taps the change-logo control, **Then** an image is selected and uploaded, and the displayed logo updates.

---

### Edge Cases

- Order at `cancellationRequested`: the update-status list and lifecycle display must resolve to a sensible forward set and never show "cancellation requested" as the active status for a cancelled order.
- Add Product with a collection that has no subcategories: the category control shows an empty/disabled state rather than stale options.
- Customer/vendor save returns an error: fields retain the user's edits and an error is shown (no silent reset).
- Returns list with no items or a failed fetch: empty/error states render without showing the removed status concept.
- Logo/image upload failure (network or unsupported file): a clear error is shown and the previous logo/image remains.
- Zero-value vendor revenue chart: gridlines and a faint placeholder bar render without implying real data.

## Requirements *(mandatory)*

### Functional Requirements

**Global**

- **FR-001**: Text highlight/selection color across the app MUST use the app brand palette, not the default violet/pink.
- **FR-002**: Every app table's loading state MUST visually match the Users Management screen table loading.

**Edit Profile**

- **FR-003**: The non-editable email field MUST be visually distinguished as read-only/disabled.
- **FR-004**: After a successful profile update, the on-screen fields MUST reflect the saved values.

**Customer Details**

- **FR-005**: After a successful customer update, the displayed fields MUST reflect the saved values.
- **FR-006**: The gender control MUST use the vendor-form gender dropdown in edit mode and a read-only field (styled like other fields) when not editing, without overflow.
- **FR-007**: Order history (normal fetch and search) MUST load results exactly once per request.
- **FR-008**: Invalid email entry MUST present a cleanly styled validation warning.
- **FR-009**: All editable fields MUST have validation.

**Order Details**

- **FR-010**: The cancellation action MUST be labeled "Cancel Order" (not "Reject Order").
- **FR-011**: The update-status list MUST present only statuses that come after the current status in the forward order lifecycle (pending → preparing → out for delivery → delivered). The `cancellationRequested` status MUST be fully ignored in the UI — never shown as a current status nor offered as a selectable option — while remaining a valid member of the `OrderStatus` enum.
- **FR-012**: When an order is delivered (final status reached), the "Update Order Status" button MUST be hidden.
- **FR-013**: For cancelled orders, both "Update Order Status" and "Cancel Order" buttons MUST be hidden.
- **FR-014**: The "Cancel Order" button MUST be hidden when the order is delivered.
- **FR-015**: A cancelled order MUST NOT display "cancellation requested" as its current status; `cancellationRequested` is never surfaced anywhere in the order UI.

**Vendor Details**

- **FR-016**: All editable fields MUST have validation.
- **FR-017**: The info panel MUST hide the brand name and instead show a gender dropdown (vendor-form style) in edit mode.
- **FR-018**: The performance chart MUST render horizontal gridlines (like Sales Performance) and a faint placeholder bar for zero values.
- **FR-019**: Vendor product search loading MUST match the Customer Details order-history loading presentation.

**Add/Edit Product**

- **FR-020**: Image upload MUST be functional.
- **FR-021**: General info inputs MUST be functional and persisted.
- **FR-022**: Pricing, color options, and SKU inputs MUST be functional and persisted.
- **FR-023**: The category control MUST list only the subcategories of the selected collection (main category).
- **FR-024**: Save and delete actions MUST be functional.
- **FR-025**: The primary save button label MUST read "Add Product" in create mode and "Save Changes" in edit mode.
- **FR-026**: All fields MUST have validation.

**Add New User**

- **FR-027**: The customer date-of-birth input MUST use the same app-themed, manually-selected date picker as the vendor flow, styled with app colors.
- **FR-028**: All three creation forms (vendor, customer, admin) MUST validate their fields, reusing existing app regex/validators where available.
- **FR-029**: The create-user button loading state MUST replace only the button text with a progress indicator (the button itself remains).
- **FR-030**: The customer creation form MUST use the same gender dropdown as the vendor creation form.
- **FR-031**: The vendor store logo control MUST be labeled "Upload Logo" and MUST perform a working upload.

**Process Returns (Admin)**

- **FR-032**: The issue/return status MUST be omitted (commented out) from the filter, card, and update-status controls.
- **FR-033**: The left card badge MUST display the issue type instead of the status.

**Categories Management**

- **FR-034**: Category expandable widgets and add/edit/delete dialogs MUST use the app palette with no purple/violet coloring.
- **FR-035**: Cancelling any add/edit/delete dialog (main or subcategory) MUST close the dialog without blanking the screen.
- **FR-036**: An expanded category tile MUST NOT show divider lines at its top and bottom.
- **FR-037**: Editing a category MUST pre-populate the dialog fields with its existing data.

**Manage Products (Vendor)**

- **FR-038**: The category dropdown MUST be functional.
- **FR-039**: The screen layout MUST match the static UI reference.
- **FR-040**: The product listing MUST use the static UI's product listing table item layout, backed by the app table with pagination if the static UI lacks one.
- **FR-041**: Search and filters MUST be functional.

**Vendor Returns**

- **FR-042**: The Vendor Returns screen MUST behave exactly like Process Returns, differing only by using the vendor endpoint (same request/response shape). This includes the status-omit (FR-032) and issue-type-badge (FR-033) changes, and the vendor status-advance buttons (Move to Under Review / Resolve / Reject) MUST be commented out so no status-update actions remain.

**Product Reviews**

- **FR-043**: Rating filtering MUST occur on the Product Reviews list screen (not the detail screen) and MUST offer the options All Reviews, 5, 4, 3, 2, and 1, applied server-side via the reviews endpoint's `rating` query param (omitted for "All Reviews").
- **FR-044**: The reviews table items MUST match the static UI product reviews layout.

**Store Profile**

- **FR-045**: The store image and name MUST render in their correct positions.
- **FR-046**: Opening (and dismissing) the Add Section dialog MUST NOT blank the screen (same fix as the categories cancel issue).

**Edit Store Profile**

- **FR-047**: The change-logo control MUST pick and upload a new logo, updating the displayed logo.

### Key Entities

- **Order**: Has a status within a defined lifecycle (pending → preparing → out for delivery → delivered) plus special states (cancellation requested, cancelled); status drives which actions are valid.
- **Product**: Has general info, pricing, color options, SKU, images, a collection (main category) and a category (subcategory of that collection), and variants.
- **Customer / Vendor (Brand Owner) / Admin user**: Editable profile attributes including name, email, phone, gender, and (for vendors) store/brand details.
- **Return/Issue**: Has a type (and a status concept that is being omitted from this release's UI); associated with an order and a customer.
- **Category**: Main category (collection) with localized name and slug, containing subcategories; managed via add/edit/delete.
- **Store/Brand**: Has a name, logo image, and assigned sections (categories).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of app tables present the same loading appearance as the Users Management table, and no screen shows a violet/pink text highlight.
- **SC-002**: After saving on Edit Profile, Customer Details, and Vendor Details, updated values are visible without leaving the screen in 100% of saves.
- **SC-003**: Order action controls match the lifecycle rules in 100% of pending, delivered, and cancelled order states (correct labels, no invalid actions).
- **SC-004**: A vendor can complete a full add-product flow (image, info, pricing, colors, SKU, subcategory, save) and an edit/delete flow with zero non-functional controls.
- **SC-005**: All three Add New User forms reject invalid submissions and accept valid ones, with the in-button spinner shown during creation.
- **SC-006**: Cancelling any categories dialog and opening the Store Profile Add Section dialog never results in a blank screen (0 occurrences in testing).
- **SC-007**: Vendor Manage Products visually matches the static UI and supports working category dropdown, search, filters, and pagination.
- **SC-008**: Product review rating filters operate on the list screen and return the correct subset for All Reviews and each of the 5/4/3/2/1 selections.
- **SC-009**: The change/upload logo controls on Add New User and Edit Store Profile successfully upload and display a new logo.

## Assumptions

- The order lifecycle forward progression is pending → preparing → out for delivery → delivered; "cancelled" is a terminal/special state excluded from the forward update list, and "cancellation requested" is fully ignored in the UI (kept in the enum only).
- "Static UI" refers to the reference screens under the `static_ui/` directory in the repository, used as the visual source of truth for Manage Products and Product Reviews item layouts.
- Vendor returns use a vendor-scoped endpoint whose request and response shapes are identical to the admin returns endpoint (per the API contracts document); only the URL differs.
- Existing validators in the app regex/field-validator helpers are sufficient for the required field validations (name, email, phone, password, etc.); any missing pattern is added to the shared helpers rather than inlined.
- Image/logo upload reuses the app's existing upload mechanism and file-picker approach already used elsewhere in the dashboard.
- The "faint placeholder bar" for zero-value charts is a purely visual affordance and does not represent or submit any data.
- Read-only field styling for non-editable email reuses the app's existing disabled/read-only field treatment.
