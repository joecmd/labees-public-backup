# Feature Specification: API Alignment v2 — Sync App Client to Final Backend Contract

**Feature Branch**: `002-api-alignment-v2`
**Created**: 2026-05-15
**Status**: Draft
**Input**: User description: "Make the changes needed to the app to align with the backend according to the new alignment file `api-alignment-report-2.md`."

## Context

The app's API client was built against `expected_api_endpoints.md`. After the backend implemented the endpoints, two rounds of alignment produced a final agreed contract documented in `api-alignment-report-2.md` (2026-05-14). The backend has committed to ship its side; this feature delivers the corresponding app-side changes so mobile and the backend agree on a single contract before the rollout window.

This is **primarily an integration/alignment effort**, not a new product feature. No new user-visible behavior is added — but several existing flows must keep working unchanged after the request/response shapes shift. One exception: the upload flow now returns a `fileId` that order-issue submissions must reference instead of raw `imageUrl` strings.

**Additive UX scope (bundled, not required by the alignment report)**: FR-021a — replacing the free-text order-number input with a bottom-sheet `OrderPicker` on the four issue-report screens AND the cancel-order screen — is **NOT** required by `api-alignment-report-2.md`. It is included in this branch as an additive UX improvement, bundled with the alignment delta for efficiency (the cubit and screens are already being touched). This is called out in the spec so reviewers can mentally separate the two concerns; the PR description (T067) flags the same.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Existing flows keep working after backend cutover (Priority: P1)

When the backend deploys the v2 contract, every screen that already exists in the app must continue to function without regression: notifications list/read/settings, favorite products and followed brands, product reviews (browse/create/edit/delete), image uploads, and the four order-issue report flows plus order cancellation.

**Why this priority**: This is the entire point of the feature. If any of these flows breaks at backend cutover, real users see errors in production. Every other priority below is a sub-slice of this guarantee.

**Independent Test**: Run the full mobile QA pass against the staging backend immediately after the backend ships its v2 PR. Each flow in the list above should complete end-to-end with no error toasts or empty states caused by request/response shape mismatches.

**Acceptance Scenarios**:

1. **Given** a user is on the Favorites screen, **When** they tap the heart icon on a product card to add it to favorites, **Then** the product is added on the server and the heart fills in — no "productId required" 422 error.
2. **Given** a user is viewing a brand, **When** they tap "Follow", **Then** the brand is followed server-side and the button updates to "Following".
3. **Given** a user opens the product review composer, **When** they enter a title, comment, and rating and submit, **Then** the review is created and appears in the list with the title intact.
4. **Given** a user has previously submitted a review, **When** they edit it and change the title, **Then** the updated title persists on refresh.
5. **Given** a user attaches a photo to a damaged-item issue, **When** they submit the report, **Then** the issue is created server-side with the uploaded photo linked, and no "imageUrl invalid" error is returned.
6. **Given** a user has a notification, **When** they tap "Mark as read" or "Mark all as read", **Then** the unread count updates and the notification is marked read on the server.

---

### User Story 2 - Order-issue submissions use file IDs and item index (Priority: P1)

The four order-issue endpoints (`missing-item`, `wrong-item`, `damaged-item`, `late-order`) now expect `orderItemIndex` and `fileIds` (returned from the upload endpoint) instead of free-text item/brand names and raw image URLs. This requires both the API client to send the new shape and the issue-report screens to collect the new inputs.

**Why this priority**: This is the largest behavioral change in the alignment. Existing screens currently collect free-text item names and brand info; they must be replaced with an item picker populated from the order's items array, and the upload result must be threaded into submissions as `fileIds`, not `imageUrl` strings.

**Independent Test**: On each of the four issue screens, the user can pick the affected item from a list of the order's actual items, attach photos where required, and submit. The resulting issue appears in `GET /orders/{orderId}/issues` with the correct `type`, `orderItemIndex`, and `fileIds`.

**Acceptance Scenarios**:

1. **Given** an order with three items, **When** the user opens "Report missing item", **Then** they see a picker listing those three items (not a free-text field) and must choose one before submitting.
2. **Given** the user has uploaded two photos via the upload endpoint, **When** they submit a wrong-item report, **Then** the request body contains `fileIds: [<id1>, <id2>]` and not `photoUrls`.
3. **Given** a late-order report, **When** the user submits with only a notes string, **Then** the request body contains only `notes` (no `orderItemIndex`, no `fileIds`).
4. **Given** the new endpoints exist, **When** the app makes a request, **Then** it hits the per-type sub-path (`/issues/missing-item`, `/issues/wrong-item`, `/issues/damaged-item`, `/issues/late-order`) — never the old generic `POST /orders/:orderId/issues` path that the backend will remove in this release.

---

### User Story 3 - Upload response carries both fileId and imageUrl (Priority: P1)

The upload endpoint now returns `{ fileId, imageUrl }`. The app must capture both: `fileId` is what gets sent in subsequent issue-report bodies, while `imageUrl` is still needed to render the photo preview in the upload UI. The multipart field name also changes from `image` to `file`.

**Why this priority**: Without this, every issue-report flow that requires photos breaks. It's a P1 dependency of User Story 2.

**Independent Test**: Pick a photo on any issue-report screen, observe that the preview thumbnail renders (proving `imageUrl` was captured), then submit the report and confirm the resulting issue references the same `fileId` server-side.

**Acceptance Scenarios**:

1. **Given** the user picks a JPG, **When** the upload completes, **Then** the response is parsed into a model that exposes both `fileId` and `imageUrl`.
2. **Given** the upload model holds both values, **When** the issue-report submit handler runs, **Then** it sends `fileIds: [fileId]` to the backend and renders `imageUrl` for the preview.
3. **Given** the multipart request, **When** sent to the server, **Then** the file part is named `file` (not `image`).

---

### User Story 4 - Method and path normalization for notifications, favorites, follows, and reviews (Priority: P2)

Several routes change verb or path shape:
- Notifications: `PUT` → `PATCH` for `/notifications/{id}/read`, `/notifications/read-all`, `/notifications/settings`. (The v1 alignment report claimed the app was already on `PATCH`; direct read of the current code shows it is still on `@PUT`. Three real verb changes required.)
- Favorites add: `POST /users/favorites/products` (id in body) → `POST /users/favorites/products/{productId}` (id in path, no body).
- Follows add: `POST /users/follows/brands` (id in body) → `POST /users/follows/brands/{brandId}` (id in path, no body).
- Product review create: add required `title`; make `comment` required.
- Product review update: `PUT` → `PATCH`; add optional `title`. (The codebase is currently on `@PUT` per [reviews_api_service.dart](../../lib/features/reviews/data/apis/reviews_api_service.dart) line 33; real verb change required. The `title` field is already in the update body model.)

**Why this priority**: P2 because these are surgical changes to existing requests. Users won't see new behavior, but the calls will start failing the moment the backend cuts over if the app side isn't updated.

**Independent Test**: For each affected route, fire the call from the running app and assert the request line and body match the spec — verb, path, and JSON keys.

**Acceptance Scenarios**:

1. **Given** the user adds a product to favorites, **When** the request is made, **Then** the URL is `POST /users/favorites/products/{id}` with no JSON body.
2. **Given** the user follows a brand, **When** the request is made, **Then** the URL is `POST /users/follows/brands/{id}` with no JSON body.
3. **Given** the review composer enforces title and comment as required client-side, **When** either is empty, **Then** submit is blocked with a validation message; **When** both are present, **Then** the request body includes `title`, `comment`, and `rating`.
4. **Given** a review update, **When** the user changes the title, **Then** the request is `PATCH /products/{id}/reviews/{id}` and the body includes the updated `title`.

---

### Edge Cases

- **Backend deploys before app**: The old generic `POST /orders/:orderId/issues` will be removed. If the deployed app version still calls it, all four issue flows break. Mobile must ship and roll out the v2-aligned client *before* the backend cutover, or be released in lockstep.
- **App deploys before backend**: New favorites/follows path-param requests will hit the old body-based handler and 404/422. Same lockstep concern.
- **Upload returns only `imageUrl`**: If the backend hasn't shipped the response change yet, parsing must fail loudly so the dev catches it in staging — not silently submit issue reports with empty `fileIds`.
- **Existing in-flight reviews without `title`**: Existing review records on the server may have no title. The list/detail UI must render gracefully when `title` is null/empty.
- **User picks more than 5 photos**: The damaged/wrong-item endpoints cap at 5 `fileIds`. The picker should enforce this client-side rather than relying on a 422 response.
- **Late-order report with no body**: `notes` is optional; the endpoint must accept an empty `{}` body without error.
- **Order with zero items**: `orderItemIndex` pickers must handle (or hide) this case rather than crash.

## Requirements *(mandatory)*

### Functional Requirements

#### Favorites & Follows

- **FR-001**: The app MUST send `POST /users/favorites/products/{productId}` with the product ID in the URL path and no request body when adding a product to favorites.
- **FR-002**: The app MUST send `POST /users/follows/brands/{brandId}` with the brand ID in the URL path and no request body when following a brand.
- **FR-003**: Existing `DELETE` and `GET` favorite/follow endpoints MUST continue to work unchanged (already aligned).

#### Product Reviews

- **FR-004**: The review-create request body MUST include `rating` (int 1–5), `title` (string 1–120 chars), and `comment` (string 1–2000 chars), all required.
- **FR-005**: The review composer UI MUST collect a title from the user and block submission when title or comment is empty.
- **FR-006**: The review-update request body MUST accept optional `rating`, `title`, and `comment` fields, with at least one present.
- **FR-007**: The review list and detail rendering MUST handle reviews where `title` is missing or empty (legacy data).
- **FR-008**: Review update MUST use the `PATCH` verb. (Codebase is currently on `@PUT`; real verb change required.)

#### Notifications

- **FR-009**: Notification mark-as-read, mark-all-as-read, and settings update MUST use `PATCH`. (The codebase is currently on `@PUT` despite the v1 alignment report's claim — three real verb changes required.)
- **FR-010**: At least one settings field MUST be present in the update request (already enforced).

#### Image Upload

- **FR-011**: The multipart form field MUST be named `file` (not `image`).
- **FR-012**: The upload response model MUST capture both `fileId` (ObjectId string) and `imageUrl` (URL string).
- **FR-013**: All consumers of upload results MUST expose `fileId` to the issue-report submission layer and `imageUrl` to the preview rendering layer.

#### Order Issues

- **FR-014**: Each of the four issue types MUST be submitted to its dedicated sub-path: `/orders/{orderId}/issues/missing-item`, `.../wrong-item`, `.../damaged-item`, `.../late-order`.
- **FR-015**: Issue request bodies MUST NOT include a `type` discriminator field.
- **FR-016**: Missing-item, wrong-item, and damaged-item bodies MUST send `orderItemIndex` (int, index into the order's items array) instead of any free-text item name, brand name, brand ID, or product ID.
- **FR-017**: Wrong-item and damaged-item bodies MUST send `fileIds` (array of ObjectId strings, 1–5 items) instead of `photoUrls`.
- **FR-018**: Missing-item bodies MAY include `fileIds` (array of ObjectId strings, 0–5 items) instead of a single `imageUrl`.
- **FR-019**: Late-order bodies MUST contain only an optional `notes` field — no `orderItemIndex`, no `fileIds`.
- **FR-020**: Wrong-item bodies MUST include `resolution` (`"exchange"` or `"refund"`) as a required field.
- **FR-021**: The four issue-report screens MUST replace any existing free-text item/brand inputs with a **bottom-sheet item picker** populated from the loaded order's items array.
- **FR-021a**: The four issue-report screens AND the cancel-order screen MUST replace the free-text order-number input with a **bottom-sheet order picker** populated from the user's orders list (`GET /orders`). Selection from this picker yields a valid `orderId`. The cubit then calls `validateOrder(orderId)` (existing method, repurposed) to fetch the order's full details — including `items[]` — into `selectedOrderDetails`, which the `OrderItemPicker` reads from. `validateOrder` and its use case + repo method are **retained** in this role; only the old call site (the order-number text field's onSubmit) is removed. The `OrderItemPicker` is disabled while `validateOrder` is in flight and re-enables once `selectedOrderDetails` is populated.
- **FR-022**: The app MUST stop calling the old generic `POST /orders/:orderId/issues` endpoint — there must be no remaining code path that hits it.

#### Order Cancellation

- **FR-023**: `POST /orders/{orderId}/cancel` MUST continue to work unchanged (already aligned).

#### Cross-cutting

- **FR-024**: All affected request and response models MUST be regenerated (Freezed/JsonSerializable) so the new field shapes are reflected in code.
- **FR-025**: Error handling for the new endpoints MUST surface backend error messages (`success: false`, `error: "..."` shape) consistently with existing flows.

### Key Entities

- **UploadedFile**: Represents a successful upload. Carries `fileId` (used in subsequent issue submissions) and `imageUrl` (used for in-app preview). Replaces the previous upload model that exposed only `imageUrl`.
- **OrderItemReference**: Logical reference to an item within a loaded order, surfaced by `orderItemIndex` (int). The issue-report screens must let the user select one of the order's items via a bottom-sheet picker and translate that selection into the index.
- **OrderSelection**: A user-chosen entry from the `GET /orders` list, surfaced to the issue-report and cancel screens via a bottom-sheet picker. Drives the `orderId` used in subsequent issue/cancel requests and provides the `items[]` array consumed by the item picker. Replaces the free-text order-number input.
- **ReviewComposerInput**: Now carries a required `title` alongside `rating` and `comment`.
- **IssueReportRequest (per type)**: Four distinct shapes — missing-item, wrong-item, damaged-item, late-order — each posted to its own sub-path, with no shared `type` discriminator on the wire.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: After the backend v2 deploy, 100% of the seven affected flows (favorites add, brand follow, review create, review edit, image upload, four issue reports, cancellation) complete successfully end-to-end in staging QA — zero shape-mismatch failures.
- **SC-002**: Zero remaining call sites in the app target the deprecated endpoints: `POST /users/favorites/products` (body form), `POST /users/follows/brands` (body form), or the generic `POST /orders/:orderId/issues`. Verifiable by code search.
- **SC-003**: A user can submit each of the four order-issue types in under 60 seconds from opening the issue screen, including item selection and (where required) photo attachment.
- **SC-004**: 0 production errors related to "field required: title" on review submission within the first 7 days after release — confirms the title field flows through.
- **SC-005**: Every photo attached to an issue report renders as a thumbnail preview before submission — confirms `imageUrl` is captured alongside `fileId`.
- **SC-006**: The mobile release containing these changes is cut and either ships before, or is bundled with, the backend v2 deploy window — no asymmetric deploy that would break either side.

## Assumptions

- The backend ships items 2–7 from `api-alignment-report-2.md` in a single release as planned. Mobile aligns to the v2 contract exactly as documented in that file; no further negotiation is needed.
- The order detail payload already exposes `items[]` in a stable order so `orderItemIndex` is a meaningful integer for both client and server.
- Existing model generation (`build_runner`) is the standard path for regenerating Freezed/JsonSerializable artifacts.
- Localization strings for the new "select item" picker UI on issue screens can be added to existing `ar.json` / `en.json` files without a separate spec.
- The web client is doing the equivalent alignment in parallel and is out of scope here.

## Out of Scope

- Backend changes (handled by the backend team).
- Spec doc updates (the backend will update `expected-apis-endpoints.md` to match v2).
- Any new product features — this is alignment only.
- Web client changes.
- Migrating historical reviews that lack a `title` (read-side handles missing values gracefully; no backfill).
