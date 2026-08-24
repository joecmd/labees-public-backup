# Research: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Feature**: `001-integrate-apis` | **Date**: 2026-04-09 | **Phase**: 0

---

## Technology Decisions

### Decision 1 — HTTP Client & Code Generation

**Chosen**: Retrofit 4.7.1 + Dio 5.9.0 (existing, already wired)

**Rationale**: Every existing feature (Orders, Products, Brands, Cart, etc.) uses this exact stack. Retrofit `@RestApi` generates the HTTP implementation from an abstract class; Dio handles timeouts, auth headers, and logging. Deviating for new features would create inconsistency.

**Alternatives considered**: Direct `Dio` calls without Retrofit — rejected because they require manual JSON parsing and produce more boilerplate.

---

### Decision 2 — State Management

**Chosen**: flutter_bloc Cubit + `@freezed` sealed unions (existing pattern)

**Rationale**: All 12+ existing features use this exact pattern. Each async operation gets a `Loading / Success / Error` triad as a Freezed variant. `BlocBuilder` / `BlocListener` / `BlocConsumer` with `buildWhen` / `listenWhen` guards prevent unnecessary rebuilds.

**Alternatives considered**: `ChangeNotifier` / `ValueNotifier` — rejected; breaks the established architecture and violates Principle VII.

---

### Decision 3 — Loading State for Action Buttons (Favorite / Follow)

**Chosen**: Inline Cubit state variant carrying item context (`favoriteLoading`, `followLoading`), consumed by the button widget via `BlocBuilder` with a tight `buildWhen` guard.

**Pattern reference**: `CartState.itemUpdating(String itemId)` in `lib/features/cart/presentation/cubits/cart_state.dart` — shows the established precedent for per-item loading state in a list/detail context.

**UI impact**: The favorite icon and follow button switch to a `CircularProgressIndicator` (sized to match the icon) while the server call is in flight. No new widget is introduced; the existing button widget adds a `state is ProductFavoriteLoading` conditional.

**Alternatives considered**: Optimistic update — rejected by spec (SC-004); separate loading overlay — rejected as visually invasive; Toast/Snackbar only — rejected as it gives no feedback during the wait.

---

### Decision 4 — Pagination

**Chosen**: `infinite_scroll_pagination` `PagingController` (already used in `lib/features/home/`)

**Coverage**:
- Favorite products list (horizontal scroll, `PagedListView`)
- Followed brands list (horizontal scroll, `PagedListView`)
- Product reviews list (vertical scroll, `PagedSliverList` within the product's `CustomScrollView`)

**Alternatives considered**: Manual "load more" button — rejected; full-collection fetch — rejected (forbidden by Principle VI for unbounded data).

---

### Decision 5 — Cross-Feature Dependency (Favorites ↔ Product / Brands)

**Problem**: The product detail screen needs add/remove favorite logic; the brand detail screen needs follow/unfollow logic. Both endpoints live under `/users/favorites/` and `/users/follows/`. However, the constitution forbids cross-feature imports.

**Chosen**: Each feature defines its own scoped API constants and methods:
- `product` feature: adds `ToggleFavoriteApiService` (POST/DELETE `/users/favorites/products/{productId}`)
- `brands` feature: adds `FollowBrandApiService` (POST/DELETE `/users/follows/brands/{brandId}`)
- `favorite` feature: its `FavoritesApiService` handles the GET list endpoints plus its own add/remove methods

The same HTTP endpoint is declared in more than one API service. This is intentional — each feature is self-contained. The duplication is at the declaration level only; Retrofit generates separate service classes.

**Alternatives considered**: Move to `lib/core/` — over-engineering for endpoints used in limited contexts; shared `FavoritesRepo` across features — requires cross-feature import, violates constitution.

---

### Decision 6 — Reviews Feature Placement

**Chosen**: Reviews data and domain layers added to the **`product` feature** (under `lib/features/product/`).

**Rationale**: Reviews are only ever accessed via a product's detail screen. There is no standalone reviews screen. The existing `ProductScreen` already has `product_reviews.dart` and `add_review_bottom_sheet.dart` widgets. Making reviews a separate feature would require the product screen to import `ReviewsCubit` from a `reviews` feature — a cross-feature import violation. Hosting everything in the product feature keeps the dependency direction clean.

**Impact**: A second Cubit (`ReviewsCubit`) is added to the product screen via `MultiBlocProvider`. This is explicitly supported by Principle VII.

---

### Decision 7 — Order Issues Feature Placement

**Chosen**: Order issues data and domain layers added to the **`help_center` feature** (under `lib/features/help_center/`).

**Rationale**: All order issue screens (cancel, damaged item, missing item, late order, wrong item) are already inside `lib/features/help_center/presentation/screens/`. Adding the data/domain layers to the same feature avoids cross-feature imports.

**Order validation (GET `/orders/{orderId}`)**: For `WrongItemReceivedScreen` and `DamagedItemScreen`, the app must validate an order number and read the brand name. The existing `GetOrderDetailsUsecase` lives in the `orders` feature — importing it in `help_center` is a cross-feature violation. Solution: `help_center` defines its own `OrderValidationApiService` that calls the same `GET /orders/{orderId}` endpoint independently. This keeps the features decoupled.

---

### Decision 8 — Notification Settings Screen Architecture

**Problem**: `notifications_settings_screen.dart` is currently a `StatefulWidget` storing toggle state locally. The API has 4 server-backed settings; the UI currently shows 6 toggles.

**Chosen**:
1. Convert to a stateless screen driven by `NotificationsCubit` (Principle VII compliance).
2. Show only the 4 API-supported preferences: General, Order Updates, New Product Alerts, Delivery Updates. Remove "Promotions & Offers" and "Feedback Requests" (no server backing).
3. Each toggle tap calls `updateNotificationSettings(...)` and emits a loading/success/error cycle.

**UI change impact**: Two toggles removed; screen converted from StatefulWidget to a BlocConsumer-driven layout. This is a necessary, minimal change.

---

### Decision 9 — Loading & Error State UI Patterns

**Chosen**: Reuse existing patterns (no new loading widgets):

| Pattern | Reused from | Usage |
|---------|-------------|-------|
| `CircularProgressIndicator` centered | `my_orders_screen.dart` | Initial screen load |
| Error text + retry button | `my_orders_screen.dart` | Network/server errors |
| `PagingController` error indicators | Home explore grid | Paginated list errors |
| Inline `CircularProgressIndicator` (12px) | Cart item update widget | Favorite/follow button loading |

No shimmer/skeleton widgets are introduced (none exist in the app currently).

---

### Decision 10 — Image Upload Strategy (Order Issues)

**Chosen**: Sequential upload — upload each image to `POST /uploads/images` individually, collect URLs, then submit the issue report in a single API call.

**Cubit responsibility**: `OrderIssuesCubit.uploadImage(File file)` emits `imageUploadLoading`, then `imageUploadSuccess(String imageUrl)` or `imageUploadError`. Collected URLs are stored in the cubit as a list. The submit button is disabled until all in-progress uploads complete.

**Alternatives considered**: Bundle all images in the issue-report multipart body — not supported by the API spec; parallel upload — simpler but `OrderIssuesCubit` manages them sequentially to keep state predictable.

---

## Resolved Clarifications

All NEEDS CLARIFICATION items from the spec have been resolved. No outstanding unknowns.

| Topic | Resolution | Source |
|-------|-----------|--------|
| Mark notifications as read | Auto-call `PUT /notifications/read-all` on screen open | Spec clarification session 1 |
| Favorites list editability | Read-only list; add/remove from product detail only | Spec clarification session 1 |
| Review deletion | Not supported; server-side delete endpoint exists but not exposed in the app | Spec clarification session 1 |
| Order validation for issue forms | Call existing `GET /orders/{orderId}` to validate and resolve brand name | Spec clarification session 2 |
| Duplicate review handling | "Write a Review" always shown; server rejects duplicate; app surfaces error | Spec clarification session 2 |
| Favorite/follow button feedback | Loading spinner in button; update on server response; no optimistic update | Spec clarification session 2 |
