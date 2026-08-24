# Phase 0 Research: API Alignment v2

**Date**: 2026-05-15
**Source of truth**: `api-alignment-report-2.md` (the agreed v2 contract)
**Codebase scan**: completed against `lib/features/{notifications,favorite,reviews,help_center}/` on branch `002-api-alignment-v2`

This document records the decision behind each contract delta and the **as-found state** in the codebase. There were no `[NEEDS CLARIFICATION]` markers in the spec, so all entries here are decisions, not open questions.

---

## R-1 — Notifications: PUT → PATCH on three routes

- **Decision**: Change `@PUT` to `@PATCH` on `markNotificationRead`, `markAllNotificationsRead`, and `updateNotificationSettings` in `lib/features/notifications/data/apis/notifications_api_service.dart`.
- **Rationale**: v2 contract is explicit (`§1.1–1.3`). The earlier alignment report (v1) claimed the codebase was already on PATCH, but a direct read of the current file shows it is still on `@PUT`. The report was stale; the code change is real.
- **Alternatives considered**: Leaving as `@PUT` and asking the backend to accept both. Rejected — the backend has committed to a single verb in the v2 contract; mismatched verbs become 405 errors immediately at cutover.

---

## R-2 — Favorites add: query/body → path param

- **Decision**: In `favorites_api_service.dart`, change `addProductToFavorites(@Query('productId') String productId)` to `addProductToFavorites(@Path('productId') String productId)` and update `favorites_api_constants.dart` so the endpoint template reads `/users/favorites/products/{productId}` (Retrofit colon syntax `/users/favorites/products/:productId`). No request body. Same for `followBrand`.
- **Rationale**: v2 §2.1, §2.2. Symmetry with the existing `DELETE /users/favorites/products/{productId}` route. The previous alignment said the app sent the id in a JSON body — current code actually sends it as a query param (`@Query`), but either way the conclusion is the same: it must move to the URL path.
- **Alternatives considered**: Keep query param. Rejected — backend will require path param.

---

## R-3 — Reviews update: PUT → PATCH

- **Decision**: Change `updateReview` annotation in `reviews_api_service.dart` from `@PUT` to `@PATCH`.
- **Rationale**: v2 §3.2 explicitly calls for `PATCH` on review update. The codebase request body is already aligned (`rating?`, `title?`, `comment?` all optional in `UpdateReviewRequestModel`). This is a verb-only change.
- **Alternatives considered**: None — this is a pure spec/contract item.

---

## R-4 — Reviews create: body already aligned

- **Decision**: No code change needed in `submit_review_request_model.dart` — `rating`, `title`, `comment` are already declared as required non-nullable.
- **Rationale**: v2 §3.1 matches the existing model exactly. The earlier alignment report flagged a missing `title`, but that was already fixed.
- **Alternatives considered**: N/A. We do still need to verify the review composer UI actually surfaces a title field with required validation; this is covered as a UI verification task, not a model change.

---

## R-5 — Image upload: response carries `fileId` + `imageUrl`

- **Decision**: Update `ImageUploadDataModel` to add a required `String fileId` field alongside the existing `imageUrl`. Multipart field name is already `file` in `order_issues_api_service.dart` line 32 — no rename needed.
- **Rationale**: v2 §4.1 explicitly returns `{ fileId, imageUrl }`. The downstream issue-report bodies will reference `fileIds`, so capturing only `imageUrl` is no longer sufficient.
- **Alternatives considered**:
  - Keep two parallel models (one for legacy URL-based callers, one for the new fileId callers). Rejected — there are no remaining legacy callers after this feature lands. One model with two non-nullable fields is simpler.
  - Make `fileId` optional. Rejected — the backend guarantees it; making it nullable would silently hide regressions.

---

## R-6 — Order issues: drop `type` from request bodies

- **Decision**: The `MissingItem`, `WrongItem`, `Damaged`, and `LateOrder` request models stay typed-distinctly (one model per endpoint), and none carries a `type` discriminator. The path itself identifies the type.
- **Rationale**: v2 §5.1–5.5 explicitly removes the `type` field. Each endpoint has a dedicated sub-path. The current models already lack `type`, so this is a verification only.
- **Alternatives considered**: Generic `IssueRequestModel` with a `type` enum. Rejected — the backend dropped this approach; replicating it client-side would create a dead surface.

---

## R-7 — Order issues: free-text item/brand → `orderItemIndex`

- **Decision**: Replace the free-text item/brand fields in `MissingItemRequestModel`, `WrongItemRequestModel`, and `DamagedItemRequestModel` with a required `int orderItemIndex`. The four issue-report screens load the order's items array via the existing `validateOrder` cubit method and present a picker (radio list, sheet, or dropdown) bound to the index.
- **Rationale**: v2 §5.2–5.4. The backend will derive item, brand, and product information server-side from the index — this avoids name-typo bugs and lets the backend show the item canonically in the support dashboard.
- **Alternatives considered**:
  - Keep the free-text fields and have the client compute index, sending both. Rejected — sending both invites desync; v2 only accepts the index.
  - Use `orderItemId` instead of `orderItemIndex`. Rejected — backend explicitly chose index. The `OrderValidationItemModel` already exposes `productId`/`productName`; adding the index is a presentation-layer concern.
- **Pre-condition**: `OrderValidationModel.items` must already be a `List` with stable order. Confirmed — current model uses `List<OrderValidationItemModel>` and the backend returns items in their original order.

---

## R-8 — Order issues: `photoUrls` → `fileIds`

- **Decision**: All issue request models that carry image attachments use `List<String> fileIds` (each item is the `fileId` returned by `/uploads/images`). No more `photoUrls`, no more raw URL strings. The cubit collects `fileId` values from the upload-success state into per-screen lists (`damagedFileIds`, `wrongFileIds`, `missingFileIds`).
- **Rationale**: v2 §5.2–5.4. The server resolves the URL from the `fileId` reference; the wire payload is shorter and tamper-resistant.
- **Alternatives considered**:
  - Send both `fileIds` and `imageUrl` for backward compat. Rejected — the backend will reject unknown fields per its v2 strict-shape policy; sending both is risk with no benefit.

---

## R-9 — Wrong item: `resolution` enum

- **Decision**: Introduce a `WrongItemResolution` enum in `core/helpers/constants.dart` (per Principle V — all enums live there) with two variants `exchange` and `refund`, each annotated with `@JsonValue('exchange')` / `@JsonValue('refund')`. The `WrongItemRequestModel.resolution` field uses this enum (Principle V also requires the most specific Dart type — `String` would be a violation now that the value set is finite).
- **Rationale**: v2 §5.3 declares this as a strict enum on the wire. The current code uses a `String`, which is a Principle V violation we should fix while we're touching this model.
- **Alternatives considered**: Leave as `String`. Rejected — violates Principle V's "most-specific Dart type" rule.

---

## R-10 — Order issue response shape

- **Decision**: Update `OrderIssueModel` (used in `OrderIssueResponseModel` and the GET-list response) to carry `id`, `type`, `orderItemIndex?`, `notes?`, `fileIds?`, and keep `createdAt`. Drop `status` from the create-response decoding (it isn't in v2 §5.2 response). The `type` field stays a `String` for now — see "Out of scope" below.
- **Rationale**: v2 §5.2 response example shows `{ id, type, orderItemIndex, notes, fileIds }`. The existing model has `status` and `createdAt` only — `status` is shown only in the GET list response example, not the create response, so we keep it nullable.
- **Decision on GET list shape**: v2 §5.1 returns `data: [...]` directly (an array). The current `order_issue_response_model.dart` wraps a single issue under `data.issue`. The list-response wrapper needs a separate model or `OrderIssueListResponseModel` with `List<OrderIssueModel>` directly under `data`. Leave the existing single-create wrapper untouched if possible — but check at task time whether the create response is also `data: { id, ... }` directly (it is, per §5.2) which means `OrderIssueDataModel { issue: ... }` must be removed too.
- **Alternatives considered**: Keep both wrappers and change only the field set. Rejected — the wrapper IS the issue per v2; the `issue` sub-key was a v1 fiction.
- **Out of scope**: Promoting `type` to a Dart enum. The constitution would prefer it (Principle V), but that touches more places than this feature needs to. Filed as a follow-up.

---

## R-11 — Late-order body: already aligned

- **Decision**: `LateOrderRequestModel` is unchanged.
- **Rationale**: Already a single optional `notes` field, which matches v2 §5.5.

---

## R-12 — Order cancellation: already aligned

- **Decision**: `CancelOrderRequestModel` and route are unchanged.
- **Rationale**: v2 §5.6 explicitly says no change. Verified `CancelOrderRequestModel` carries `reason` (required) and `comments` (optional).

---

## R-13 — Removal of the deprecated generic endpoint

- **Decision**: There is no remaining call site for `POST /orders/:orderId/issues` in the app — the four sub-paths are already wired in `OrderIssuesApiService` (`reportMissingItem`, `reportWrongItem`, `reportDamagedItem`, `reportLateOrder`). No deletion needed.
- **Rationale**: Verified by reading `order_issues_api_service.dart` and `order_issues_api_constants.dart`. The backend will remove its handler in the same release window.
- **Alternatives considered**: N/A.

---

## R-14 — Lockstep deploy strategy

- **Decision**: Mobile release containing this branch must be cut and either ship before, or be bundled in the same window as, the backend v2 deploy. Communicate this in the PR description and to the release manager.
- **Rationale**: Asymmetric deploys break either side (per spec edge cases). The backend's removal of the legacy `/issues` generic endpoint means an old app can't fall back gracefully.
- **Alternatives considered**:
  - Add a runtime feature flag that switches request shape based on a backend health-check. Rejected — overengineering; the backend has committed to a single deploy window.

---

## R-15 — Test scope

- **Decision**: Cubit unit tests for the changed flows (favorites add, brand follow, review update, image upload, four issue submissions). Widget smoke tests for the four issue-report screens because the rendered UI changes (item picker). No new tests for screens where only a verb or a field name changed without UI impact.
- **Rationale**: The deviation is documented in the plan's Complexity Tracking and is consistent with constitutional intent (test where behavior changes; do not pad coverage with no-op assertions).
- **Alternatives considered**: Mirror-test every touched file. Rejected — high churn, low signal. The cubit-level coverage already protects the request shape, which is the real risk.

---

## Summary table

| # | Topic | Decision in one line |
|---|-------|----------------------|
| R-1 | Notifications verb | PUT → PATCH on 3 routes |
| R-2 | Favorites add path | @Query → @Path; same for brand follow |
| R-3 | Reviews update verb | PUT → PATCH |
| R-4 | Reviews create body | Already aligned — verify only |
| R-5 | Upload response | Add `fileId` alongside `imageUrl`; field name `file` already correct |
| R-6 | Issue body `type` field | Already absent — verify only |
| R-7 | Issue item identification | Adopt `orderItemIndex`; UI item picker on 3 screens |
| R-8 | Issue photo refs | `photoUrls` → `fileIds` |
| R-9 | Wrong-item resolution | Introduce `WrongItemResolution` enum in `core/helpers/constants.dart` |
| R-10 | Issue response shape | Update `OrderIssueModel` field set; remove `data.issue` wrapper |
| R-11 | Late-order body | Already aligned |
| R-12 | Order cancellation | Already aligned |
| R-13 | Deprecated generic endpoint | No remaining call site — no removal needed |
| R-14 | Deploy coordination | Lockstep with backend release |
| R-15 | Test scope | Cubit + repo tests + 4 widget smoke tests; document deviation |
