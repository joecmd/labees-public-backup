# Phase 1 Data Model: API Alignment v2

**Date**: 2026-05-15
**Scope**: Dart-side request/response models that change shape. Pure verb/path changes (no model impact) are excluded.

All models below are `@JsonSerializable` data-layer models (no Freezed). Validation rules listed are the ones the **client** enforces before send; backend validation is documented in the contracts files.

---

## 1. `ImageUploadDataModel` — `lib/features/help_center/data/models/image_upload_response_model.dart`

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `fileId` | `String` | ✅ | **NEW.** ObjectId returned by the backend; passed to issue-report `fileIds` arrays. |
| `imageUrl` | `String` | ✅ | Existing. Used for in-app preview rendering. |

**Migration**: existing field stays. Add `fileId` as a required positional/named param. Regenerate `*.g.dart` via build_runner.

**Consumers that must be updated** to surface `fileId`:
- `HelpCenterCubit.uploadImage(...)` — currently appends `data.imageUrl` to a `List<String>`. Must switch to a richer per-screen list of `(fileId, imageUrl)` pairs (see model below).

---

## 2. `UploadedFile` (NEW conceptual entity — implementation detail)

A small client-side value object held in `HelpCenterCubit` per issue screen. NOT a `@JsonSerializable` (never crosses the wire — it's a UI/cubit concern only).

| Field | Type | Notes |
|-------|------|-------|
| `fileId` | `String` | Used in `fileIds` request bodies. |
| `imageUrl` | `String` | Used to render the preview thumbnail. |

Implementation may be a `record` (`(String fileId, String imageUrl)`) or a tiny named class — either is acceptable per Principle V. Prefer a `record` for terseness given there is no JSON mapping.

**State fan-out**: `imageUploadSuccess` state variant changes from `imageUploadSuccess(String imageUrl)` to `imageUploadSuccess(UploadedFile file)`. Listeners on the issue screens update accordingly.

---

## 3. `MissingItemRequestModel` — full rebuild

`lib/features/help_center/data/models/missing_item_request_model.dart`

| Field | Type | Required | Validation | Notes |
|-------|------|----------|------------|-------|
| `orderItemIndex` | `int` | ✅ | `>= 0`, `< order.items.length` (client-enforced) | Replaces `missingItemName` + `brandName`. |
| `notes` | `String?` | optional | `<= 2000` chars | Existing field stays. |
| `fileIds` | `List<String>?` | optional | `0–5` items | Replaces single `imageUrl`. May be `null` or empty. |

**Removed fields**: `missingItemName`, `brandName`, `imageUrl`.

---

## 4. `WrongItemRequestModel` — full rebuild

`lib/features/help_center/data/models/wrong_item_request_model.dart`

| Field | Type | Required | Validation | Notes |
|-------|------|----------|------------|-------|
| `orderItemIndex` | `int` | ✅ | `>= 0`, `< order.items.length` | Replaces `brandId`. |
| `resolution` | `WrongItemResolution` (enum) | ✅ | One of `exchange`, `refund` | Was `String`. |
| `fileIds` | `List<String>` | ✅ | `1–5` items | Replaces `photoUrls`. |
| `notes` | `String?` | optional | `<= 2000` chars | **NEW** — accepted by backend per v2 §5.3. |

**Removed fields**: `brandId`, `photoUrls` (string array).

---

## 5. `DamagedItemRequestModel` — full rebuild

`lib/features/help_center/data/models/damaged_item_request_model.dart`

| Field | Type | Required | Validation | Notes |
|-------|------|----------|------------|-------|
| `orderItemIndex` | `int` | ✅ | `>= 0`, `< order.items.length` | Replaces `brandId` + `productId`. |
| `fileIds` | `List<String>` | ✅ | `1–5` items | Replaces `photoUrls`. |
| `notes` | `String?` | optional | `<= 2000` chars | Existing field stays. |

**Removed fields**: `brandId`, `productId`, `photoUrls`.

---

## 6. `LateOrderRequestModel` — no change

`lib/features/help_center/data/models/late_order_request_model.dart`

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `notes` | `String?` | optional | Already aligned. |

---

## 7. `WrongItemResolution` enum (NEW — declared in `core/helpers/constants.dart`)

```dart
enum WrongItemResolution {
  @JsonValue('exchange')
  exchange,
  @JsonValue('refund')
  refund,
}
```

Per Principle V: ALL enums live in `core/helpers/constants.dart`; `@JsonValue('...')` is mandatory.

---

## 8. `OrderIssueModel` — field set change

`lib/features/help_center/data/models/order_issue_model.dart`

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `id` | `String` | ✅ | Unchanged. |
| `type` | `String` | ✅ | Unchanged on the wire. (Promoting to enum is a follow-up; see research R-10.) |
| `orderItemIndex` | `int?` | optional | **NEW.** Absent for `late_order`. |
| `notes` | `String?` | optional | **NEW.** |
| `fileIds` | `List<String>?` | optional | **NEW.** Absent for `late_order`. |
| `createdAt` | `String` | ✅ | Unchanged. |
| `status` | `String?` | optional | **CHANGED** — was required. Only present in GET-list response (v2 §5.1), not in create responses (§5.2–5.5). Make nullable. |

**Removed**: nothing strictly removed — `status` becomes nullable to accommodate both shapes.

---

## 9. `OrderIssueResponseModel` (create wrapper) — flatten `data.issue` → `data`

`lib/features/help_center/data/models/order_issue_response_model.dart`

**Before:**

```dart
@JsonSerializable()
class OrderIssueResponseModel {
  final bool success;
  final OrderIssueDataModel data;     // wraps { issue: OrderIssueModel }
}

@JsonSerializable()
class OrderIssueDataModel {
  final OrderIssueModel issue;
}
```

**After:**

```dart
@JsonSerializable()
class OrderIssueResponseModel {
  final bool success;
  final OrderIssueModel data;         // OrderIssueModel directly
}
```

The intermediate `OrderIssueDataModel` class is deleted. Cubit call sites that read `data.issue` switch to `data`.

---

## 10. `OrderIssuesListResponseModel` (NEW) — for `GET /orders/{orderId}/issues`

```dart
@JsonSerializable()
class OrderIssuesListResponseModel {
  final bool success;
  final List<OrderIssueModel> data;
}
```

This is needed only when the GET-list endpoint is actually consumed by the app. As of this branch the GET-list endpoint is wired in the API service but not yet used in any screen — define the model now so future use doesn't require a separate alignment round.

---

## State entity changes (`HelpCenterState`)

`lib/features/help_center/presentation/cubits/help_center_state.dart`

- `imageUploadSuccess(String imageUrl)` → `imageUploadSuccess(UploadedFile file)`
- `issueSubmitSuccess(OrderIssueModel issue)` — **payload type stays the same**; the issue model itself changes shape per §8 above.
- **NEW concern group — order picker / details**:
  - `userOrdersLoadLoading()`
  - `userOrdersLoadSuccess(List<OrderPreviewModel> orders)`
  - `userOrdersLoadError({required String message})`
  - `orderSelected(OrderPreviewModel order)`
  - `orderDetailsLoading()`
  - `orderDetailsSuccess(OrderValidationModel details)`
  - `orderDetailsError({required String message})`

The four issue screens' existing concerns are reused; the picker concern group is shared across all five screens (four issue + cancel) that drive the cubit.

---

## Cubit-side per-screen state (private to `HelpCenterCubit`)

In addition to existing controllers, the cubit needs:

| Field | Purpose |
|-------|---------|
| `String? selectedOrderId` | The orderId of the currently-picked order (drives all issue/cancel requests). |
| `OrderPreviewModel? selectedOrder` | The user's chosen entry from `GET /orders`. Carries `id`/`trackingId`/`createdAt` for display in the `OrderPicker` trigger. **Does NOT carry `items[]`** — see `selectedOrderDetails` below. |
| `OrderValidationModel? selectedOrderDetails` | Full order details (including `items[]`) loaded via a follow-up `validateOrder(selectedOrderId!)` call triggered automatically by `selectOrder`. Drives the `OrderItemPicker`. Null while loading or when no order is selected. |
| `List<OrderPreviewModel>? cachedUserOrders` | Lazily-populated cache from `GET /orders`. Loaded the first time the order picker is opened; reused thereafter for the session. |
| `int? missingSelectedItemIndex` | Bound to picker selection on the missing-item screen. |
| `int? wrongSelectedItemIndex` | Same for wrong-item. |
| `int? damagedSelectedItemIndex` | Same for damaged-item. |
| `WrongItemResolution wrongResolution = WrongItemResolution.exchange` | Replaces the existing `bool wrongIsExchangeSelected`. |
| `List<UploadedFile> missingUploads` | Replaces `String? missingUploadedImageUrl` so the missing-item screen can attach 0–5 photos per v2 §5.2. |
| `List<UploadedFile> wrongUploads` | Replaces `wrongUploadedImageUrls` (was `List<String>` of URLs). |
| `List<UploadedFile> damagedUploads` | Replaces `damagedUploadedImageUrls` (was `List<String>` of URLs). |

The free-text controllers (`damagedBrandController`, `damagedProductController`, `missingItemNameController`, `missingBrandController`, `wrongBrandController`) are **deleted** — there's nothing on the screens that needs their input anymore. Also **deleted**: `orderNumberController`, `orderFocusNode` — the order-number text input is replaced by the bottom-sheet order picker driven by `selectedOrderId` / `selectedOrder`. The `validateOrder(orderId)` cubit method, its use case, and its repo method are **retained** — they are repurposed from being the text-field validator to being the post-pick details fetch that populates `selectedOrderDetails` (and thus `items[]`) for the `OrderItemPicker`. Only the old call site (the order-number text field's onSubmit) is removed. `commentsController`, `reasonController`, `lateNotesController`, `missingNotesController` stay.

### Cubit methods added

| Method | Purpose |
|--------|---------|
| `loadUserOrders()` | Calls `OrdersRepo.getUserOrders()` and emits a state variant carrying `List<OrderPreviewModel>`. Skipped if `cachedUserOrders` is already populated. |
| `selectOrder(OrderPreviewModel order)` | Sets `selectedOrderId` and `selectedOrder`; clears `selectedOrderDetails`; resets per-screen `*SelectedItemIndex` and `*Uploads` so a freshly-picked order starts clean. Then immediately invokes `validateOrder(order.id!)` to load the order's items into `selectedOrderDetails` (emits `orderDetailsLoading` → `orderDetailsSuccess(OrderValidationModel)` or `orderDetailsError`). |
| `validateOrder(String orderId)` | **Retained, repurposed.** Calls `_orderIssuesRepo.validateOrder(orderId)`. On success, sets `selectedOrderDetails` and emits `orderDetailsSuccess(details)`. On failure, emits `orderDetailsError(message: ...)`. No longer reads from `orderNumberController.text` — the `orderId` is passed explicitly (now sourced from `selectOrder`). |

---

## Validation rules summary (client-side)

These are the rules the issue-report screens MUST enforce before allowing submit (so the user gets fast feedback instead of waiting for a 422):

| Endpoint | Required selections |
|----------|--------------------|
| Missing item | `orderItemIndex` chosen; `fileIds` count `0–5` |
| Wrong item | `orderItemIndex` chosen; `resolution` chosen; `fileIds` count `1–5` |
| Damaged item | `orderItemIndex` chosen; `fileIds` count `1–5` |
| Late order | (none — `notes` is optional and the body may be `{}`) |
