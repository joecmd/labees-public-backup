# Quickstart — Verifying the v2 alignment

**Branch**: `002-api-alignment-v2`
**Goal**: After all code changes land, run this end-to-end against the staging backend (which must already be on v2) to confirm the alignment holds.

---

## Pre-flight

1. Backend deploy of `api-alignment-report-2.md` is live on staging (confirm with backend team).
2. App built from this branch:
   ```sh
   flutter pub get
   dart run build_runner build -d
   flutter run --flavor development
   ```
3. Logged in with a user account that has at least one in-progress order containing 2+ items.

---

## 1. Notifications

- Open Notifications screen → list loads.
- Tap a single notification's "Mark as read" action → unread count decrements. (Verify request in network log: `PATCH /notifications/{id}/read`.)
- Tap "Mark all as read" → all unread badges clear. (Network log: `PATCH /notifications/read-all`.)
- Open Notification Settings → toggle one switch → confirm persists on reopen. (Network log: `PATCH /notifications/settings` with single-key body.)

## 2. Favorites

- Open a product → tap the heart icon → confirm filled state and a success toast/dialog. (Network log: `POST /users/favorites/products/{productId}` — id in URL, no JSON body.)
- Tap heart again → unfavorite. (Network log: `DELETE /users/favorites/products/{productId}` — unchanged.)
- Open Favorites screen → product appears.

## 3. Brand follow

- Open a brand page → tap "Follow" → button updates to "Following". (Network log: `POST /users/follows/brands/{brandId}` — id in URL.)
- Tap "Following" again → unfollows. (Network log: `DELETE /users/follows/brands/{brandId}`.)

## 4. Product reviews

- Open product reviews → tap "Write a review" → enter title + comment + 5 stars → submit.
  - Title field MUST be visibly required (red error if empty).
  - Comment MUST be required.
  - Network log: `POST /products/{id}/reviews` body `{ rating, title, comment }`.
- Find your own review → "Edit" → change title only → save.
  - Network log: `PATCH /products/{id}/reviews/{reviewId}` body `{ title: "..." }`.
- Verify review with new title persists on screen reopen.

## 5. Image upload + Damaged item

- Open Order Issues → "Damaged Item" → enter order number → order details load.
- Confirm the item picker (NOT free-text fields) lists the order's items. Pick one.
- Tap "Upload" → pick a JPG.
  - Network log: `POST /uploads/images` with multipart field named `file`.
  - Response should contain both `fileId` and `imageUrl`.
  - Preview thumbnail should render (proves `imageUrl` was captured).
- Tap "Submit Report".
  - Network log: `POST /orders/{orderId}/issues/damaged-item` body `{ orderItemIndex, fileIds: [...], notes? }`.
  - NO `brandId`, NO `productId`, NO `photoUrls`.
- Confirm the success dialog appears.

## 6. Wrong item

- Order Issues → "Wrong Item Received" → load order → pick an item.
- Pick `exchange` or `refund`.
- Upload at least one photo.
- Submit.
  - Network log: `POST /orders/{orderId}/issues/wrong-item` body `{ orderItemIndex, resolution, fileIds, notes? }`.

## 7. Missing item

- Order Issues → "Item Missing" → load order → pick an item.
- Optionally add a note + 0–5 photos.
- Submit.
  - Network log: `POST /orders/{orderId}/issues/missing-item` body `{ orderItemIndex, notes?, fileIds? }`.
  - NO `missingItemName`, NO `brandName`, NO `imageUrl`.

## 8. Late order

- Order Issues → "Order is Late" → load order (no item picker on this screen).
- Optional: enter notes.
- Submit.
  - Network log: `POST /orders/{orderId}/issues/late-order` body `{}` or `{ "notes": "..." }`.

## 9. Cancel order

- Order Issues → "Cancel Order" → load order → pick a reason → submit.
- Network log: `POST /orders/{orderId}/cancel` — unchanged from v1.

---

## Negative checks

- Try submitting any of the four issue forms with no item selected (where required) → submit MUST be blocked client-side; no network call fires.
- Try uploading a `.gif` → backend should 400; app shows a dialog.
- Try attaching 6+ photos to wrong-item or damaged-item → picker should cap at 5.

## Code-search checks (no network needed)

```sh
# These should all return zero matches in the lib/ tree:
grep -rn 'missingItemName' lib/
grep -rn 'brandName' lib/features/help_center/
grep -rn 'photoUrls' lib/features/help_center/
grep -rn '@PUT' lib/features/notifications/
grep -rn '@PUT' lib/features/reviews/
grep -rn "@Query('productId')" lib/features/favorite/
grep -rn "@Query('brandId')" lib/features/favorite/
# This generic endpoint should also have zero remaining call sites:
grep -rn "/orders/{orderId}/issues'" lib/   # the bare path, not the sub-paths
```

If any of those returns a hit, the alignment is incomplete.

## Build / generated-code checks

```sh
dart run build_runner build -d
flutter analyze
flutter test
```

All three MUST exit clean.
