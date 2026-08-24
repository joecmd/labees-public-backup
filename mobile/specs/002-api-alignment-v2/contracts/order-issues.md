# Contract — Order Issues

Source: `api-alignment-report-2.md` §5. Four POST sub-paths, each with its own body. No `type` discriminator on the wire.

## `GET /orders/{orderId}/issues` — list

Used by [order_issues_api_service.dart](../../../lib/features/help_center/data/apis/order_issues_api_service.dart) — wire model needed:

```dart
@JsonSerializable()
class OrderIssuesListResponseModel {
  final bool success;
  final List<OrderIssueModel> data;
  // ...
}
```

Each `OrderIssueModel` element: `{ id, type, orderItemIndex?, notes?, fileIds?, status?, createdAt }`. The `data` field is the array directly — no `{ issues: [...] }` wrapper.

## `POST /orders/{orderId}/issues/missing-item`

App change: rebuild [missing_item_request_model.dart](../../../lib/features/help_center/data/models/missing_item_request_model.dart).

Body:

```json
{
  "orderItemIndex": 0,
  "notes": "Optional",
  "fileIds": ["<ObjectId>"]
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | int | ✅ | Index into `order.items[]` |
| `notes` | string | optional | ≤ 2000 chars |
| `fileIds` | string[] | optional | 0–5 items, all from `/uploads/images` |

## `POST /orders/{orderId}/issues/wrong-item`

App change: rebuild [wrong_item_request_model.dart](../../../lib/features/help_center/data/models/wrong_item_request_model.dart).

Body:

```json
{
  "orderItemIndex": 1,
  "resolution": "exchange",
  "fileIds": ["<ObjectId>", "<ObjectId>"]
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | int | ✅ | Index into `order.items[]` |
| `resolution` | enum (`WrongItemResolution`) | ✅ | `exchange` \| `refund` |
| `fileIds` | string[] | ✅ | 1–5 items |
| `notes` | string | optional | ≤ 2000 chars |

## `POST /orders/{orderId}/issues/damaged-item`

App change: rebuild [damaged_item_request_model.dart](../../../lib/features/help_center/data/models/damaged_item_request_model.dart).

Body:

```json
{
  "orderItemIndex": 0,
  "fileIds": ["<ObjectId>"],
  "notes": "Optional"
}
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `orderItemIndex` | int | ✅ | Index into `order.items[]` |
| `fileIds` | string[] | ✅ | 1–5 items |
| `notes` | string | optional | ≤ 2000 chars |

## `POST /orders/{orderId}/issues/late-order`

[late_order_request_model.dart](../../../lib/features/help_center/data/models/late_order_request_model.dart) — already aligned.

Body:

```json
{ "notes": "Optional" }
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `notes` | string | optional | ≤ 2000 chars |

No `orderItemIndex` or `fileIds` — late-order is per-order, not per-item.

## Common create-response shape

Each POST returns:

```json
{
  "success": true,
  "data": {
    "id": "...",
    "type": "missing_item" | "wrong_item" | "damaged_item" | "late_order",
    "orderItemIndex": 0,
    "notes": "...",
    "fileIds": ["..."]
  }
}
```

The existing `OrderIssueDataModel` wrapper (`data: { issue: ... }`) MUST be removed; `OrderIssueResponseModel.data` becomes `OrderIssueModel` directly.

## `POST /orders/{orderId}/cancel` — unchanged

Already aligned. Verified.

## UI changes summary

Two picker controls replace the current free-text inputs across the four issue-report screens AND the cancel-order screen:

### 1. `OrderPicker` widget (NEW) — lives at `lib/features/help_center/presentation/widgets/order_picker.dart`

Replaces the existing `OrderValidationTextField` on **all five screens** (missing-item, wrong-item, damaged-item, late-order, cancel-order).

1. Renders as a tap-to-open trigger button (showing the currently selected order's number/date, or a placeholder) followed by a **bottom-sheet selector** listing the user's orders from `GET /orders`.
2. Lazily loads the orders list on first open via `HelpCenterCubit.loadUserOrders()`; subsequent opens reuse the cached list for the session.
3. Binds selection back to the cubit's `selectedOrderId` / `selectedOrder` fields.
4. Disables the submit button until an order is selected.
5. Deletes the old `OrderValidationTextField` widget file and removes the `validateOrder` text-field validation flow from the issue/cancel screens.

### 2. `OrderItemPicker` widget (NEW) — lives at `lib/features/help_center/presentation/widgets/order_item_picker.dart`

Applies only to **missing-item, wrong-item, damaged-item** (not late-order, not cancel-order).

1. Renders the loaded `selectedOrder.items` as a **bottom-sheet selector** (locked to bottom-sheet for consistency with `OrderPicker`).
2. Binds selection back to the cubit's per-screen `*SelectedItemIndex` field.
3. Disables the submit button until an item is selected.
4. Only enabled once `selectedOrderId != null` (so the items list is loaded).

Late-order screen does NOT use the item picker (no `orderItemIndex` in body). Cancel-order screen does NOT use the item picker (cancels apply to the whole order).
