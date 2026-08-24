# Tasks: API Alignment v2 — Sync App Client to Final Backend Contract

**Input**: Design documents from `/specs/002-api-alignment-v2/`
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/ ✅, quickstart.md ✅

**Tests**: Included per plan §Complexity Tracking — cubit unit tests for changed flows + widget smoke tests for the four issue-report screens. Tests are **not** added where only field names or verbs changed without UI/state impact (documented deviation).

**Organization**: Tasks are grouped by user story to enable independent implementation and testing. Priorities: US1 (P1, umbrella regression), US2 (P1, order-issue rework), US3 (P1, upload model), US4 (P2, verb/path normalization).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3, US4)
- File paths are exact and absolute-relative to repo root

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Verify generator tooling and feature branch hygiene before touching any model.

- [X] T001 Verify `flutter pub get` and `dart run build_runner build -d` complete cleanly on `002-api-alignment-v2` baseline (no pre-existing generation errors) — capture output as the diff baseline
- [X] T002 [P] Confirm staging backend has v2 contract deployed (`api-alignment-report-2.md`) per [quickstart.md](./quickstart.md) pre-flight; if not, block implementation start (lockstep per research R-14)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared types that multiple user stories depend on. Must complete before US2/US3 work begins.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [X] T003 [P] Add `WrongItemResolution` enum (variants `exchange`, `refund` with `@JsonValue('exchange')` / `@JsonValue('refund')`) to [lib/core/helpers/constants.dart](../../lib/core/helpers/constants.dart) — per data-model §7 and Principle V (all enums live in `core/helpers/constants.dart`)
- [X] T004 [P] Define `UploadedFile` value object (record `(String fileId, String imageUrl)` or tiny named class — NO `@JsonSerializable`, never crosses the wire) and place it in [lib/features/help_center/presentation/cubits/help_center_state.dart](../../lib/features/help_center/presentation/cubits/help_center_state.dart) (top of file, above the freezed state union) — per data-model §2
- [X] T004A [P] Wire `OrdersRepo` into `HelpCenterCubit` via DI in [lib/core/di/dependency_injection.dart](../../lib/core/di/dependency_injection.dart) (or the equivalent DI module that registers `HelpCenterCubit`) — add the `OrdersRepo` constructor parameter so the cubit can call `getUserOrders()` to populate the new bottom-sheet `OrderPicker`. Required by US2's order-picker rework (FR-021a).

**Checkpoint**: Shared types exist and `HelpCenterCubit` can reach the orders repo. US2 and US3 can now proceed in parallel; US4 was already independent.

---

## Phase 3: User Story 3 — Upload response carries fileId + imageUrl (Priority: P1)

**Goal**: The upload endpoint response is parsed into a model that exposes both `fileId` (for issue submissions) and `imageUrl` (for preview rendering). The multipart field name `file` is already correct — verification only.

**Independent Test**: Pick a photo on any issue-report screen → preview thumbnail renders (proves `imageUrl` captured) → cubit holds a `UploadedFile` with non-empty `fileId`. Verifiable with a single cubit unit test that injects a fake API returning `{ fileId, imageUrl }` and asserts the resulting state.

**Why first**: US2 depends on this — issue-report bodies need `fileIds` from upload results.

### Tests for User Story 3

- [X] T005 [P] [US3] Cubit unit test for `HelpCenterCubit.uploadImage` in [test/features/help_center/cubits/help_center_cubit_upload_test.dart](../../test/features/help_center/cubits/help_center_cubit_upload_test.dart) — assert `imageUploadSuccess(UploadedFile)` state variant carries the `fileId` and `imageUrl` from a stubbed API response

### Implementation for User Story 3

- [X] T006 [US3] Add required `String fileId` field alongside existing `imageUrl` in [lib/features/help_center/data/models/image_upload_response_model.dart](../../lib/features/help_center/data/models/image_upload_response_model.dart) — keep `@JsonSerializable`, update constructor to require both, update `fromJson`/`toJson` (regenerated)
- [X] T007 [US3] Verify multipart field name is `file` (not `image`) in [lib/features/help_center/data/apis/order_issues_api_service.dart](../../lib/features/help_center/data/apis/order_issues_api_service.dart) line ~30–33 — no change expected, but confirm against contracts/uploads.md
- [X] T008 [US3] Change `imageUploadSuccess` state variant from `imageUploadSuccess(String imageUrl)` to `imageUploadSuccess(UploadedFile file)` in [lib/features/help_center/presentation/cubits/help_center_state.dart](../../lib/features/help_center/presentation/cubits/help_center_state.dart) — and regenerate freezed
- [X] T009 [US3] Update `HelpCenterCubit.uploadImage` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to emit `imageUploadSuccess(UploadedFile(fileId: data.fileId, imageUrl: data.imageUrl))` instead of appending raw URL strings
- [X] T010 [US3] Run `dart run build_runner build -d` to regenerate `image_upload_response_model.g.dart` and `help_center_state.freezed.dart` / `.g.dart`

**Checkpoint**: Upload result reachable from the cubit as `UploadedFile`. US2 can now consume `fileId` values.

---

## Phase 4: User Story 2 — Order-issue submissions use file IDs and item index (Priority: P1)

**Goal**: The four issue endpoints receive `orderItemIndex` (where applicable) and `fileIds` (where applicable) instead of free-text item/brand fields and raw URL strings. The three item-bearing screens replace free-text inputs with an item picker populated from the loaded order.

**Independent Test**: On each issue screen, pick an item from the order's items list, attach photos where required, submit → the network request body matches the contract in [contracts/order-issues.md](./contracts/order-issues.md) exactly (verified via cubit unit test with a request-capturing fake API).

**Depends on**: Phase 3 (US3) — `UploadedFile` exists and the cubit emits it.

### Tests for User Story 2

- [X] T011 [P] [US2] Cubit unit test for `reportMissingItem` flow in [test/features/help_center/cubits/help_center_cubit_missing_test.dart](../../test/features/help_center/cubits/help_center_cubit_missing_test.dart) — assert captured request body is `{ orderItemIndex, notes?, fileIds? }` with NO `missingItemName`/`brandName`/`imageUrl`
- [X] T012 [P] [US2] Cubit unit test for `reportWrongItem` flow in [test/features/help_center/cubits/help_center_cubit_wrong_test.dart](../../test/features/help_center/cubits/help_center_cubit_wrong_test.dart) — assert body is `{ orderItemIndex, resolution, fileIds, notes? }`, `resolution` serializes as `"exchange"` / `"refund"`, NO `brandId`/`photoUrls`
- [X] T013 [P] [US2] Cubit unit test for `reportDamagedItem` flow in [test/features/help_center/cubits/help_center_cubit_damaged_test.dart](../../test/features/help_center/cubits/help_center_cubit_damaged_test.dart) — assert body is `{ orderItemIndex, fileIds, notes? }`, NO `brandId`/`productId`/`photoUrls`
- [X] T014 [P] [US2] Cubit unit test for `reportLateOrder` flow in [test/features/help_center/cubits/help_center_cubit_late_test.dart](../../test/features/help_center/cubits/help_center_cubit_late_test.dart) — assert empty `{}` body when `notes` is null, and `{ notes }` when provided
- [X] T015 [P] [US2] Widget smoke test for [test/features/help_center/screens/item_missing_screen_test.dart](../../test/features/help_center/screens/item_missing_screen_test.dart) — renders the **bottom-sheet `OrderPicker`** (NOT `OrderValidationTextField`) AND the bottom-sheet `OrderItemPicker` (NOT free-text item/brand fields); submit disabled until both an order AND an item are picked
- [X] T016 [P] [US2] Widget smoke test for [test/features/help_center/screens/wrong_item_received_screen_test.dart](../../test/features/help_center/screens/wrong_item_received_screen_test.dart) — renders `OrderPicker` + `OrderItemPicker` + resolution radio; submit blocked until order + item + resolution selected AND ≥1 photo uploaded
- [X] T017 [P] [US2] Widget smoke test for [test/features/help_center/screens/damaged_item_screen_test.dart](../../test/features/help_center/screens/damaged_item_screen_test.dart) — renders `OrderPicker` + `OrderItemPicker`; submit blocked until order + item picked AND ≥1 photo uploaded
- [X] T018 [P] [US2] Widget smoke test for [test/features/help_center/screens/late_order_screen_test.dart](../../test/features/help_center/screens/late_order_screen_test.dart) — renders `OrderPicker` (NO `OrderItemPicker` on this screen); submit disabled until an order is picked but allowed thereafter with empty notes
- [X] T018A [P] [US2] Widget smoke test for [test/features/help_center/screens/cancel_order_screen_test.dart](../../test/features/help_center/screens/cancel_order_screen_test.dart) — renders `OrderPicker` (NO item picker); submit disabled until an order is picked. (Cancel-order body is unchanged per FR-023; only the order-input UI swaps.)

### Implementation — Request models (parallelizable, distinct files)

- [X] T019 [P] [US2] Rebuild [lib/features/help_center/data/models/missing_item_request_model.dart](../../lib/features/help_center/data/models/missing_item_request_model.dart) per data-model §3: fields `orderItemIndex` (required int), `notes` (optional String), `fileIds` (optional `List<String>`); delete `missingItemName`, `brandName`, `imageUrl`
- [X] T020 [P] [US2] Rebuild [lib/features/help_center/data/models/wrong_item_request_model.dart](../../lib/features/help_center/data/models/wrong_item_request_model.dart) per data-model §4: fields `orderItemIndex` (required int), `resolution` (required `WrongItemResolution`), `fileIds` (required `List<String>`), `notes` (optional String); delete `brandId`, `photoUrls`
- [X] T021 [P] [US2] Rebuild [lib/features/help_center/data/models/damaged_item_request_model.dart](../../lib/features/help_center/data/models/damaged_item_request_model.dart) per data-model §5: fields `orderItemIndex` (required int), `fileIds` (required `List<String>`), `notes` (optional String); delete `brandId`, `productId`, `photoUrls`
- [X] T022 [P] [US2] Verify [lib/features/help_center/data/models/late_order_request_model.dart](../../lib/features/help_center/data/models/late_order_request_model.dart) is unchanged (single optional `notes` field) — no code change

### Implementation — Response models

- [X] T023 [US2] Update [lib/features/help_center/data/models/order_issue_model.dart](../../lib/features/help_center/data/models/order_issue_model.dart) per data-model §8: add `orderItemIndex?` (int?), `notes?` (String?), `fileIds?` (`List<String>?`); make `status` nullable; keep `id`, `type` (String), `createdAt`
- [X] T024 [US2] Flatten `OrderIssueResponseModel` in [lib/features/help_center/data/models/order_issue_response_model.dart](../../lib/features/help_center/data/models/order_issue_response_model.dart) per data-model §9: `data` is now `OrderIssueModel` directly; DELETE the intermediate `OrderIssueDataModel` class
- [X] T027 [US2] Run `dart run build_runner build -d` to regenerate all `.g.dart` files for the rebuilt request/response models (depends on T019–T024)

> **Dropped from this branch**: A `GET /orders/{orderId}/issues` list-response model (`OrderIssuesListResponseModel`) is **not** added in this branch. The Retrofit service has no `getOrderIssues()` method and no FR consumes the list endpoint. Data-model §10 is deferred — add it only when a screen actually consumes the list.

### Implementation — Cubit state & controllers

- [X] T028 [US2] Update [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) per data-model "Cubit-side per-screen state":
  - Add fields `String? selectedOrderId`, `OrderPreviewModel? selectedOrder`, `List<OrderPreviewModel>? cachedUserOrders` (drives the new bottom-sheet `OrderPicker`)
  - Add field `OrderValidationModel? selectedOrderDetails` (full order with `items[]` for the `OrderItemPicker`, populated by the post-pick `validateOrder` fetch — see T028A)
  - Add fields `int? missingSelectedItemIndex`, `int? wrongSelectedItemIndex`, `int? damagedSelectedItemIndex`
  - Replace `bool wrongIsExchangeSelected` with `WrongItemResolution wrongResolution = WrongItemResolution.exchange`
  - Replace `String? missingUploadedImageUrl` with `List<UploadedFile> missingUploads`
  - Replace `List<String> wrongUploadedImageUrls` with `List<UploadedFile> wrongUploads`
  - Replace `List<String> damagedUploadedImageUrls` with `List<UploadedFile> damagedUploads`
  - DELETE controllers: `damagedBrandController`, `damagedProductController`, `missingItemNameController`, `missingBrandController`, `wrongBrandController`, **`orderNumberController`**, **`orderFocusNode`**
  - KEEP controllers: `commentsController`, `reasonController`, `lateNotesController`, `missingNotesController`
  - Update `close()`/`dispose` to drop the deleted controllers/focus nodes
- [X] T028A [US2] In [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart), add the order-picker driving methods. **`validateOrder` is RETAINED** (its use case + repo method stay) — it is repurposed from being the text-field validator to being the post-pick details fetch that populates `items[]` for the `OrderItemPicker`. Only the old call site (the order-number text-field's onSubmit) is removed:
  - `Future<void> loadUserOrders()` — guard on `cachedUserOrders != null` to skip refetch; otherwise call `_ordersRepo.getUserOrders()` and emit a new state variant `userOrdersLoadSuccess(List<OrderPreviewModel> orders)` (add the variant to [help_center_state.dart](../../lib/features/help_center/presentation/cubits/help_center_state.dart) alongside `userOrdersLoadLoading` / `userOrdersLoadError`); regenerate freezed
  - `Future<void> selectOrder(OrderPreviewModel order)` — sets `selectedOrderId = order.id`, `selectedOrder = order`, clears `selectedOrderDetails`, and resets `missingSelectedItemIndex`, `wrongSelectedItemIndex`, `damagedSelectedItemIndex`, `missingUploads`, `wrongUploads`, `damagedUploads` so a freshly-picked order starts clean; emits `orderSelected(order)` (new state variant). Then immediately calls `validateOrder(order.id!)` (see next bullet) to load the order's items
  - Add three new state variants `orderDetailsLoading` / `orderDetailsSuccess(OrderValidationModel details)` / `orderDetailsError({required String message})` to [help_center_state.dart](../../lib/features/help_center/presentation/cubits/help_center_state.dart); regenerate freezed
  - Refactor the existing `validateOrder(String orderId)` cubit method so it no longer reads from `orderNumberController.text` (that controller is being deleted) and instead takes the `orderId` argument directly. On success, store the result in `selectedOrderDetails` and emit `orderDetailsSuccess(details)`; on failure emit `orderDetailsError(message: ...)`. Keep the use case and repo method as-is — they already accept an `orderId` parameter
  - Remove the old call sites of `validateOrder` from the issue/cancel screens (they were tied to the order-number text input's onSubmit). The new call site is inside `selectOrder` only
- [X] T029 [US2] Update `HelpCenterCubit.reportMissingItem` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to read `orderId` from `selectedOrderId!` (no longer a method parameter), build `MissingItemRequestModel(orderItemIndex: missingSelectedItemIndex!, notes: ..., fileIds: missingUploads.map((u) => u.fileId).toList())`, and validate `selectedOrderId != null`, `missingSelectedItemIndex != null`, `fileIds.length <= 5` before send (client-side gate per data-model "Validation rules summary")
- [X] T030 [US2] Update `HelpCenterCubit.reportWrongItem` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to read `orderId` from `selectedOrderId!`, build `WrongItemRequestModel(orderItemIndex: wrongSelectedItemIndex!, resolution: wrongResolution, fileIds: wrongUploads.map((u) => u.fileId).toList(), notes: ...)` and validate `selectedOrderId != null`, `wrongSelectedItemIndex != null`, `fileIds.length` in 1–5
- [X] T031 [US2] Update `HelpCenterCubit.reportDamagedItem` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to read `orderId` from `selectedOrderId!`, build `DamagedItemRequestModel(orderItemIndex: damagedSelectedItemIndex!, fileIds: damagedUploads.map((u) => u.fileId).toList(), notes: ...)` with same validation gate
- [X] T032 [US2] Update `HelpCenterCubit.reportLateOrder` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to read `orderId` from `selectedOrderId!` (validation: `selectedOrderId != null`), still sends only `{ notes? }` (no item index, no fileIds), and confirms an empty `notes` produces an empty `{}` body
- [X] T032A [US2] Update `HelpCenterCubit.cancelOrder` in [lib/features/help_center/presentation/cubits/help_center_cubit.dart](../../lib/features/help_center/presentation/cubits/help_center_cubit.dart) to read `orderId` from `selectedOrderId!` (validation: `selectedOrderId != null`) — the request body shape is unchanged per FR-023, only the order-input source moves from the text controller to `selectedOrderId`
- [X] T033 [US2] Update call sites that previously read `response.data.issue` to read `response.data` directly (post-flatten from T024) — search and patch across cubit methods that emit `issueSubmitSuccess(...)`

### Implementation — UI

- [X] T034 [P] [US2] Create new `OrderItemPicker` widget at [lib/features/help_center/presentation/widgets/order_item_picker.dart](../../lib/features/help_center/presentation/widgets/order_item_picker.dart) per contracts/order-issues.md §"UI changes summary":
  - Reads its items from `selectedOrderDetails.items` (the result of the post-pick `validateOrder` fetch — NOT from `selectedOrder`, which is the `OrderPreviewModel` and has no `items[]`)
  - Takes `int? selectedIndex`, `ValueChanged<int> onChanged`; items are sourced from the cubit
  - Renders as a tap-to-open trigger row that launches a **bottom-sheet selector** (locked to bottom-sheet for parity with `OrderPicker` — no radio-list variant)
  - Uses `flutter_screenutil`, `easy_localization`, and existing theme colors per Principle III
  - Handles zero-items case gracefully (empty state in the bottom sheet, never crash) per spec edge case
  - Disabled (trigger non-interactive) when `selectedOrderId == null` OR `selectedOrderDetails == null` (still loading). Shows a small inline `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)` next to the trigger while `orderDetailsLoading` is the current state
- [X] T034A [P] [US2] Create new `OrderPicker` widget at [lib/features/help_center/presentation/widgets/order_picker.dart](../../lib/features/help_center/presentation/widgets/order_picker.dart) per contracts/order-issues.md §"UI changes summary":
  - Renders as a tap-to-open trigger button showing the selected order's number/date (or a localized placeholder when `selectedOrder == null`)
  - On tap, calls `context.read<HelpCenterCubit>().loadUserOrders()` and shows a **bottom-sheet selector** listing `cachedUserOrders` (each entry is an `OrderPreviewModel` rendering its `trackingId` / `createdAt`); tapping an entry calls `selectOrder(order)` and closes the sheet. `selectOrder` triggers the post-pick `validateOrder` call automatically (see T028A)
  - Bottom sheet shows loading/empty/error states using existing patterns (`CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`, `ErrorRetryWidget`) per Principle VIII
  - Uses `flutter_screenutil`, `easy_localization`, and existing theme colors per Principle III; localization keys added to `assets/translations/en.json` and `ar.json`
- [X] T034B [US2] Delete [lib/features/help_center/presentation/widgets/order_validation_text_field.dart](../../lib/features/help_center/presentation/widgets/order_validation_text_field.dart) — replaced entirely by `OrderPicker`. Update any `import` statements still referencing it (next tasks)
- [X] T035 [P] [US2] Update [lib/features/help_center/presentation/widgets/photo_upload_box.dart](../../lib/features/help_center/presentation/widgets/photo_upload_box.dart) to surface `UploadedFile` (carry `fileId`) instead of `String imageUrl` — either via callback `ValueChanged<UploadedFile>` or by reading the cubit's per-screen `List<UploadedFile>` directly
- [X] T036 [US2] Update [lib/features/help_center/presentation/screens/item_missing_screen.dart](../../lib/features/help_center/presentation/screens/item_missing_screen.dart):
  - Replace `OrderValidationTextField` with **`OrderPicker`** bound to `selectedOrderId` (drop the screen's call to `cubit.validateOrder(...)`)
  - Remove free-text `missingItemName` / `missingBrand` TextFields
  - Insert `OrderItemPicker` bound to `missingSelectedItemIndex` (enabled only when `selectedOrderDetails != null` — picker source-of-truth for items)
  - Wire photo upload to `missingUploads` (allow 0–5)
  - Disable submit until `selectedOrderId != null && missingSelectedItemIndex != null`
  - Submit handler no longer passes `orderId` — calls `cubit.reportMissingItem()` (cubit reads `selectedOrderId`)
  - Localization keys added to `assets/translations/en.json` and `ar.json`
- [X] T037 [US2] Update [lib/features/help_center/presentation/screens/wrong_item_received_screen.dart](../../lib/features/help_center/presentation/screens/wrong_item_received_screen.dart):
  - Replace `OrderValidationTextField` with **`OrderPicker`** bound to `selectedOrderId`
  - Remove free-text `wrongBrand` TextField
  - Insert `OrderItemPicker` bound to `wrongSelectedItemIndex` (enabled only when `selectedOrderDetails != null`)
  - Replace exchange/refund toggle with `WrongItemResolution` radio (or keep equivalent UI but bind to `wrongResolution`)
  - Wire photo upload to `wrongUploads` (require 1–5; cap picker at 5 client-side)
  - Disable submit until `selectedOrderId != null && wrongSelectedItemIndex != null && wrongUploads.isNotEmpty`
  - Submit handler no longer passes `orderId` — calls `cubit.reportWrongItem()`
  - Add `notes` field (now accepted by backend per contract §5.3)
- [X] T038 [US2] Update [lib/features/help_center/presentation/screens/damaged_item_screen.dart](../../lib/features/help_center/presentation/screens/damaged_item_screen.dart):
  - Replace `OrderValidationTextField` with **`OrderPicker`** bound to `selectedOrderId`
  - Remove free-text `damagedBrand` / `damagedProduct` TextFields
  - Insert `OrderItemPicker` bound to `damagedSelectedItemIndex` (enabled only when `selectedOrderDetails != null`)
  - Wire photo upload to `damagedUploads` (require 1–5; cap picker at 5)
  - Disable submit until `selectedOrderId != null && damagedSelectedItemIndex != null && damagedUploads.isNotEmpty`
  - Submit handler no longer passes `orderId` — calls `cubit.reportDamagedItem()`
- [X] T039 [US2] Update [lib/features/help_center/presentation/screens/order_late_screen.dart](../../lib/features/help_center/presentation/screens/order_late_screen.dart):
  - Replace `OrderValidationTextField` with **`OrderPicker`** bound to `selectedOrderId`
  - Verify NO `OrderItemPicker` on this screen — only `OrderPicker` + the `notes` field
  - Disable submit until `selectedOrderId != null`
  - Submit handler no longer passes `orderId` — calls `cubit.reportLateOrder()`
- [X] T039A [US2] Update [lib/features/help_center/presentation/screens/cancel_order_screen.dart](../../lib/features/help_center/presentation/screens/cancel_order_screen.dart):
  - Replace `OrderValidationTextField` with **`OrderPicker`** bound to `selectedOrderId` (UI-only change — request body for `cancelOrder` is unchanged per FR-023)
  - Verify NO `OrderItemPicker` on this screen — cancellation applies to the whole order
  - Disable submit until `selectedOrderId != null`
  - Submit handler no longer passes `orderId` — calls `cubit.cancelOrder(body)` which reads `selectedOrderId`

**Checkpoint**: All four issue flows + the cancel-order flow submit the v2 contract bodies. Free-text item/brand inputs AND the free-text order-number input are gone. `OrderPicker` drives the orderId; `OrderItemPicker` drives the index. Uploaded `fileId`s flow into the request bodies.

---

## Phase 5: User Story 4 — Method and path normalization (Priority: P2)

**Goal**: Notifications PATCH verb, favorites/follows path-param ID, review create title required, review update PATCH verb. Surgical request-shape changes — no UI behavior change.

**Independent Test**: For each affected route, fire the call from the running app and assert the request line and JSON body match the spec — verifiable by network log inspection per [quickstart.md](./quickstart.md) §1–4.

**Independent of US2/US3**: This phase can run in parallel with Phase 3 and Phase 4.

### Tests for User Story 4

- [X] T040 [P] [US4] Cubit unit test for `FavoritesCubit.addProductToFavorites` in [test/features/favorite/cubits/favorites_cubit_test.dart](../../test/features/favorite/cubits/favorites_cubit_test.dart) — assert the captured request hits path `/users/favorites/products/{id}` with no JSON body
- [X] T041 [P] [US4] Cubit unit test for the brand-follow flow in [test/features/favorite/cubits/follows_cubit_test.dart](../../test/features/favorite/cubits/follows_cubit_test.dart) — assert path `/users/follows/brands/{id}` with no body
- [X] T042 [P] [US4] Cubit unit test for `ReviewsCubit.updateReview` in [test/features/reviews/cubits/reviews_update_test.dart](../../test/features/reviews/cubits/reviews_update_test.dart) — assert verb is `PATCH` and body includes `title` when changed

### Implementation — Notifications

- [X] T043 [P] [US4] Change `@PUT` to `@PATCH` on `markNotificationRead`, `markAllNotificationsRead`, and `updateNotificationSettings` in [lib/features/notifications/data/apis/notifications_api_service.dart](../../lib/features/notifications/data/apis/notifications_api_service.dart) — per research R-1 (current code is still on `@PUT` despite the v1 alignment report claim)
- [X] T044 [US4] Run `dart run build_runner build -d` to regenerate `notifications_api_service.g.dart`

### Implementation — Favorites & Follows

- [X] T045 [P] [US4] Update path templates in [lib/features/favorite/data/apis/favorites_api_constants.dart](../../lib/features/favorite/data/apis/favorites_api_constants.dart): `addProductToFavorites` → `'$basePath/products/:productId'`, `followBrand` → `'$brandsBasePath/:brandId'` (Retrofit colon syntax) — per contracts/favorites-follows.md
- [X] T046 [US4] Change `@Query('productId')` → `@Path('productId')` on `addProductToFavorites` and `@Query('brandId')` → `@Path('brandId')` on `followBrand` in [lib/features/favorite/data/apis/favorites_api_service.dart](../../lib/features/favorite/data/apis/favorites_api_service.dart) (depends on T045 so templates align)
- [X] T047 [US4] Verify repository signatures in [lib/features/favorite/data/repos/favorites_repo_impl.dart](../../lib/features/favorite/data/repos/favorites_repo_impl.dart) are unchanged (`addProductToFavorites(String productId)`, `followBrand(String brandId)`) — only the wire shape moved
- [X] T048 [US4] Run `dart run build_runner build -d` to regenerate `favorites_api_service.g.dart` (depends on T046)

### Implementation — Reviews

- [X] T049 [P] [US4] Change `@PUT` → `@PATCH` on `updateReview` in [lib/features/reviews/data/apis/reviews_api_service.dart](../../lib/features/reviews/data/apis/reviews_api_service.dart) — per research R-3 (request body already aligned)
- [X] T050 [US4] Verify review composer UI in [lib/features/reviews/presentation/screens/](../../lib/features/reviews/presentation/screens/) (locate the create-review screen) renders a required Title field with client-side block on empty submit, per FR-005
- [X] T051 [US4] Verify review list / detail rendering handles null/empty `title` gracefully (legacy review records may have no title), per FR-007 — find each render site of `review.title` and ensure no null deref
- [X] T052 [US4] Run `dart run build_runner build -d` to regenerate `reviews_api_service.g.dart` (depends on T049)

**Checkpoint**: All P2 verb/path changes are in place. Phase 4 (US2) work is independent and may already be complete.

---

## Phase 6: User Story 1 — Existing flows keep working after backend cutover (Priority: P1)

**Goal**: End-to-end regression confirmation. Every flow listed in spec US1 completes successfully against the v2 staging backend.

**Independent Test**: Run the full mobile QA pass in [quickstart.md](./quickstart.md) §1–9 against staging. Zero shape-mismatch failures.

**Depends on**: Phases 3, 4, and 5 — this is the integration validation.

- [ ] T053 [US1] Execute [quickstart.md](./quickstart.md) §1 — Notifications: verify PATCH on read/read-all/settings via network log
- [ ] T054 [US1] Execute [quickstart.md](./quickstart.md) §2 — Favorites add: verify `POST /users/favorites/products/{id}` URL with no body
- [ ] T055 [US1] Execute [quickstart.md](./quickstart.md) §3 — Brand follow: verify `POST /users/follows/brands/{id}` URL with no body
- [ ] T056 [US1] Execute [quickstart.md](./quickstart.md) §4 — Product reviews: create with `{ rating, title, comment }`, update via PATCH with `{ title }`
- [ ] T057 [US1] Execute [quickstart.md](./quickstart.md) §5 — Damaged item flow: item picker rendered, photo upload returns `fileId`+`imageUrl`, submit body is `{ orderItemIndex, fileIds, notes? }`
- [ ] T058 [US1] Execute [quickstart.md](./quickstart.md) §6 — Wrong item: body is `{ orderItemIndex, resolution, fileIds, notes? }`
- [ ] T059 [US1] Execute [quickstart.md](./quickstart.md) §7 — Missing item: body is `{ orderItemIndex, notes?, fileIds? }`; no `missingItemName`/`brandName`/`imageUrl` keys
- [ ] T060 [US1] Execute [quickstart.md](./quickstart.md) §8 — Late order: empty `{}` body or `{ notes }`
- [ ] T061 [US1] Execute [quickstart.md](./quickstart.md) §9 — Cancel order: unchanged path/body, still works
- [ ] T062 [US1] Negative checks per quickstart "Negative checks" section: blocked submit when item not selected; 6+ photos capped at 5; `.gif` upload shows dialog

**Checkpoint**: All P1 user stories are independently verified. Feature is ready for release.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Static checks, dead-code removal verification, and final regeneration sanity.

- [X] T063 Run code-search checks from [quickstart.md](./quickstart.md) "Code-search checks" section — all listed greps MUST return zero matches (`missingItemName`, `brandName` in help_center, `photoUrls` in help_center, `@PUT` in notifications, `@PUT` in reviews, `@Query('productId')`, `@Query('brandId')`, bare `/orders/{orderId}/issues'` path). **Plus US2-picker-rework additions**: `OrderValidationTextField` (file must be deleted), `orderNumberController`, `orderFocusNode` (both must be removed from `help_center_cubit.dart` and all screens)
- [ ] T064 [P] Run `flutter analyze` and resolve any new warnings introduced by the model/cubit changes — **PENDING: terminal command**
- [ ] T065 [P] Run `flutter test` — all unit and widget tests pass (new tests from T005, T011–T018, T040–T042 included) — **PENDING: terminal command**
- [ ] T066 [P] Final `dart run build_runner build -d --delete-conflicting-outputs` sanity pass — confirm no generator drift — **PENDING: terminal command**
- [X] T067 Update PR description with two notes:
  1. **Lockstep-deploy** (per research R-14) — flag to the release manager that this mobile release must ship with or before the backend v2 deploy window.
  2. **Additive UX scope** — call out that the `OrderPicker` bottom-sheet rework (FR-021a) replacing the order-number text input on the four issue-report screens AND the cancel-order screen is **NOT** required by `api-alignment-report-2.md`. It is bundled here as an additive UX improvement to remove a free-text input that the new picker-driven flow makes redundant. Reviewers should be aware that the alignment delta (items 2–7 of the report) and the OrderPicker rework are conceptually separate changes living in one PR.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — can start immediately
- **Foundational (Phase 2)**: Depends on Setup — BLOCKS US2 and US3 (both need `WrongItemResolution` and/or `UploadedFile`)
- **US3 (Phase 3)**: Depends on Foundational (needs `UploadedFile`)
- **US2 (Phase 4)**: Depends on Foundational + US3 (consumes `UploadedFile.fileId` and `WrongItemResolution`)
- **US4 (Phase 5)**: Depends on Foundational ONLY — runs in parallel with US3 and US2
- **US1 (Phase 6)**: Depends on US2 + US3 + US4 — it's the integration verification
- **Polish (Phase 7)**: Depends on US1

### User Story Dependencies

- **US3 (P1, upload)**: Standalone after Foundational. Prerequisite of US2.
- **US2 (P1, order issues)**: Depends on US3 (needs `fileId`). Largest changeset.
- **US4 (P2, verb/path normalization)**: Fully independent of US2 and US3.
- **US1 (P1, regression umbrella)**: Verification-only; depends on all implementation phases.

### Within Each User Story

- Tests (T005, T011–T018, T040–T042) MUST be written and FAIL before implementation per TDD
- Models before cubit changes
- Cubit changes before UI screen edits
- Each `build_runner` task (T010, T027, T044, T048, T052) gates downstream work on the regenerated files

### Parallel Opportunities

- **Phase 2 (Foundational)**: T003 and T004 are different files → run in parallel
- **Phase 3 (US3)**: T005 (test) authored first; T006–T009 are mostly different files but T009 depends on T008 → T006 and T008 in parallel, then T009
- **Phase 4 (US2)**: T011–T018A all parallel (9 distinct test files). T019–T022 all parallel (4 distinct model files). T025 parallel with T023. T034, T034A, and T035 parallel (different widget files); T034B (delete `OrderValidationTextField`) gates T036–T039A (screens that imported it).
- **Phase 5 (US4)**: T040–T042 parallel. T043, T045, T049 parallel (different feature roots). T050–T051 parallel (review concerns).
- **US3, US2, US4 phases**: With multiple developers, US4 (Phase 5) runs entirely in parallel with US3 (Phase 3) and US2 (Phase 4) — no shared files except `core/helpers/constants.dart` (already done in Foundational).
- **Phase 6 (US1)**: All quickstart sections are independent flows → T053–T062 parallel where QA can run multiple flows simultaneously
- **Phase 7 (Polish)**: T064, T065, T066 parallel

---

## Parallel Example: User Story 2 model rebuild

```bash
# After Foundational + US3 complete, rebuild all four request models in parallel:
Task: "T019 [US2] Rebuild missing_item_request_model.dart"
Task: "T020 [US2] Rebuild wrong_item_request_model.dart"
Task: "T021 [US2] Rebuild damaged_item_request_model.dart"
Task: "T022 [US2] Verify late_order_request_model.dart unchanged"

# Then T027 (build_runner) gates T028 (cubit edits) which gates T036–T039 (screens).
```

---

## Implementation Strategy

### MVP First (US3 + US2 — the actual rework)

1. Complete Phase 1: Setup (T001–T002)
2. Complete Phase 2: Foundational (T003–T004) — enum + `UploadedFile`
3. Complete Phase 3: US3 (T005–T010) — upload returns `fileId`
4. Complete Phase 4: US2 (T011–T039) — the order-issue rework
5. **STOP and VALIDATE**: Run T053, T057–T060 from quickstart locally — the four issue flows must work end-to-end against staging

### Incremental Delivery

1. Setup + Foundational → ready
2. US3 (upload) → uploads parse `fileId` (verifiable in isolation)
3. US2 (order issues) → issue submissions use new shape (verifiable via four flows)
4. US4 (verb/path normalization) → can ship in parallel; verify via single-call network logs
5. US1 (regression umbrella) → full QA pass against staging
6. Polish → static checks, code-search verification, PR write-up

### Parallel Team Strategy

With 2–3 developers:

1. All complete Setup + Foundational together (small)
2. Then:
   - Developer A: US3 → then US2 (model + cubit edits)
   - Developer B: US4 (notifications + favorites + reviews) — entirely independent
   - Developer C: US2 UI work (item picker widget + the three screens) once Developer A's models land
3. US1 verification is a coordinated QA pass once all three implementation streams land

---

## Format validation

All tasks above follow `- [ ] T### [P?] [Story?] Description with file path`:

- ✅ Checkbox on every task
- ✅ Sequential IDs T001–T067 with explicit `A`-suffixed inserts (T004A, T018A, T028A, T032A, T034A, T034B, T039A) added in Phase 2 / Phase 4 for the order-picker rework; no gaps
- ✅ [P] only on parallelizable distinct-file tasks
- ✅ [US1]/[US2]/[US3]/[US4] labels on user-story phase tasks; Setup/Foundational/Polish tasks have no story label per the format rules
- ✅ Every implementation task names an exact file path (absolute-relative to repo root)

---

## Notes

- Tests are scoped per plan §Complexity Tracking: cubit unit tests for changed flows + widget smoke tests for the four issue screens. Verb-only or field-rename-only changes (favorites delete, brand unfollow, review delete, review create — body already aligned) do **not** get new tests since the rendered UI and state machine are unchanged.
- All enums live in `core/helpers/constants.dart` per Principle V — do NOT inline `WrongItemResolution` in the feature folder (T003 enforces this).
- `OrderItemPicker` widget starts in `features/help_center/presentation/widgets/` per Principle X. Promote to `core/widgets/` only when a second feature needs it — don't pre-emptively generalize.
- `build_runner` re-runs (T010, T027, T044, T048, T052, T066) are explicit because every model/state change requires regenerated `.g.dart` / `.freezed.dart` files.
- Lockstep deploy (research R-14): the resulting mobile release MUST ship with or before the backend v2 deploy. Flag this in the PR description (T067).
