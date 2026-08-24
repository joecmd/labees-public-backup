# Feature Specification: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Feature Branch**: `001-integrate-apis`  
**Created**: 2026-04-09  
**Status**: Draft  
**Input**: User description: "Integrate the APIs using the provided endpoints for notifications, favorites, product reviews, help center, and order issues. The UI is already created."

---

## Clarifications

### Session 2026-04-09

- Q: How should notifications be marked as read? → A: Automatically mark ALL notifications as read when the Notifications screen is opened — no manual per-notification or "mark all" user action.
- Q: Can users remove a product from favorites directly from the Favorites list? → A: No — removal from favorites (and unfollowing a brand) is only possible from the product/brand detail screen. The Favorites list is read-only.
- Q: Can a user delete their own review? → A: No — users can only edit their own review. Deletion is not supported.
- Q: How is the brand determined when reporting a wrong item or damaged item? → A: Issue report screens are accessed from the Help Center. The user manually enters their order number; the app calls the existing order-details endpoint to validate it. If a matching order is found, the brand name from that order is displayed read-only. The user does not manually enter or select the brand.
- Q: When a user who already has a review opens the product's review section, should the app proactively hide the "Write a review" button? → A: No — the "Write a review" button remains visible. The server rejects the duplicate submission and the app surfaces the server's error message to the user.
- Q: If a favorite/follow action fails on the server, should the UI revert? → A: No optimistic update — tapping a favorite or follow/unfollow button shows a loading indicator in the button while the server call is in progress. The button updates to the correct state only after the server responds (success or failure).

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — View Notifications (Priority: P1)

A logged-in user opens the Notifications screen. The app fetches real notification data from the server and displays it in two sections: "Followed Brands" and "System Updates". Each notification shows its read/unread badge, title, body, and a call-to-action button when applicable. Upon opening the screen, all notifications are automatically marked as read on the server — there is no manual mark-as-read action. The user can tap a notification's CTA to navigate to the relevant screen (brand, product, or order). The unread count badge on the app's tab reflects live data.

**Why this priority**: Notifications are a primary engagement driver. Without real data the screen is a shell with no user value.

**Independent Test**: Navigate to Notifications screen — data loads, two sections display correctly, and all notifications are automatically marked as read when the screen opens.

**Acceptance Scenarios**:

1. **Given** a user with unread notifications, **When** the Notifications screen loads, **Then** all unread notifications appear under the appropriate section, each marked "New", and the app immediately triggers a mark-all-as-read call to the server.
2. **Given** a section where all notifications are read, **When** the screen loads, **Then** only the last 3 read notifications are shown for that section.
3. **Given** a notification with a CTA of type `brand`, **When** the user taps "View Collection", **Then** the app navigates to the brand's detail screen.
4. **Given** a notification with a CTA of type `order`, **When** the user taps "Track Order", **Then** the app navigates to the order's detail screen.
5. **Given** the user has no internet connection, **When** the screen loads, **Then** a user-friendly error is shown with an option to retry.

---

### User Story 2 — Manage Notification Settings (Priority: P2)

A logged-in user navigates to Notification Settings. The app loads their current preferences (general, order updates, new product alerts, delivery updates) from the server and reflects them as toggle states. The user can toggle any preference on or off, and the change is saved to the server immediately.

**Why this priority**: Settings must reflect server state — showing incorrect toggles degrades trust.

**Independent Test**: Open Notification Settings — toggles reflect server state; toggling one saves successfully and persists after re-opening the screen.

**Acceptance Scenarios**:

1. **Given** a user opens Notification Settings, **When** the screen loads, **Then** each toggle reflects the server-stored preference.
2. **Given** a toggle is switched off, **When** the user saves, **Then** the updated preference is persisted on the server and confirmed with a success indicator.
3. **Given** a network error on save, **When** the save fails, **Then** the toggle reverts to its previous state and an error message is shown.

---

### User Story 3 — View & Manage Favorite Products (Priority: P2)

A logged-in user opens the Favorites screen and views their saved products loaded from the server. Paginated results load as the user scrolls. The Favorites list is read-only — products cannot be removed directly from the list. To add or remove a product from favorites, the user navigates to the product detail screen and taps the favorite icon there.

**Why this priority**: Favorites are a core retention feature and must be backed by persistent server data.

**Independent Test**: Open Favorites screen — products load from the server with pagination; navigating to a product detail and unfavoriting it causes the product to no longer appear on the Favorites screen upon returning.

**Acceptance Scenarios**:

1. **Given** a user with saved products, **When** the Favorites screen loads, **Then** the product list is fetched from the server and displayed.
2. **Given** a list longer than one page, **When** the user scrolls to the bottom, **Then** the next page of products is loaded.
3. **Given** a product detail screen, **When** the user taps the favorite icon, **Then** the icon shows a loading state; upon server success the icon updates to reflect the new state; upon server failure the icon reverts and an error message is shown.
5. **Given** no saved products, **When** the Favorites screen loads, **Then** an empty-state message is shown.

---

### User Story 4 — View & Manage Followed Brands (Priority: P2)

A logged-in user views their followed brands on the Favorites screen (Brands tab). The list is loaded from the server with pagination. The Brands tab list is read-only — the user cannot follow or unfollow brands directly from the list. To follow or unfollow a brand, the user navigates to the brand detail screen.

**Why this priority**: Follow state needs to be consistent across all screens where a brand appears.

**Independent Test**: Open Favorites → Brands tab — list loads from server; navigating to a brand detail and unfollowing removes it from the list upon returning.

**Acceptance Scenarios**:

1. **Given** a user who follows brands, **When** the Brands tab on Favorites loads, **Then** followed brands are fetched from the server and displayed.
2. **Given** a brand detail screen, **When** the user taps Follow or Unfollow, **Then** the button shows a loading state; upon server success the button updates to reflect the new follow state; upon server failure the button reverts and an error message is shown.

---

### User Story 5 — View & Submit Product Reviews (Priority: P3)

A logged-in user on a product detail screen views real reviews fetched from the server, including the aggregate rating summary and individual review cards. The user can sort reviews (newest, highest rating, lowest rating). Paginated results load as they scroll. The user can submit a new review, and their own review is flagged so they can edit it. Deletion of reviews is not supported.

**Why this priority**: Reviews are supporting context for purchase decisions; important but not blocking core commerce flows.

**Independent Test**: Open product detail — review section loads with summary and list; submitting a new review adds it to the list immediately; the user can edit their own review.

**Acceptance Scenarios**:

1. **Given** a product with reviews, **When** the product detail screen loads, **Then** the rating summary (average, breakdown) and review list are fetched and displayed.
2. **Given** reviews exceed one page, **When** the user scrolls down, **Then** additional reviews load.
3. **Given** a sort option selected, **When** the user changes the sort, **Then** reviews reload in the selected order.
4. **Given** a logged-in user, **When** they submit a review (rating, title, comment), **Then** the review is saved on the server and appears in the list marked as their own.
5. **Given** a logged-in user who has already reviewed this product, **When** they attempt to submit a new review, **Then** the server rejects the submission and the app displays the server's error message.
6. **Given** the user's own review is visible, **When** they edit it, **Then** the updated review is saved on the server and reflected in the list.

---

### User Story 6 — View Contact Support Info (Priority: P3)

Any user (authenticated or not) opens the Help Center → Contact Support screen. The screen fetches live contact details (phone, email, WhatsApp, working hours) from the server so that changes to contact info do not require an app update.

**Why this priority**: Static fallback values can be shipped as a default; live data is a reliability improvement.

**Independent Test**: Open Contact Support — phone, email, and WhatsApp are loaded from the server; values differ from any hardcoded defaults when changed.

**Acceptance Scenarios**:

1. **Given** any user opens Contact Support, **When** the screen loads, **Then** contact details are fetched from the server and displayed.
2. **Given** a network error, **When** the screen loads, **Then** a friendly error message is shown with a retry option.

---

### User Story 7 — Report Order Issues (Priority: P1)

A logged-in user navigates to Help Center and selects an issue type (missing item, wrong item received, damaged item, late order, or cancellation). Where required, the user manually enters their order number; the app calls the existing order-details endpoint to validate the order ID and, if valid, displays the order's brand name read-only. Each issue type collects the relevant details, optionally uploads photos, and submits a structured report to the server. The user receives confirmation that their issue was submitted.

**Why this priority**: Order issue reporting is a critical post-purchase trust feature; failure here causes direct customer dissatisfaction and support escalation.

**Independent Test**: Open Help Center → select "Missing Item" → enter a valid order number to validate the order (brand name auto-fills) → fill in item name, optional photo → submit — the server responds with a submitted issue ID and a success confirmation is shown.

**Acceptance Scenarios**:

1. **Given** the user opens "Report Missing Item" from Help Center and enters a valid order number, **When** the app validates the order, **Then** the order's brand name is displayed read-only; the user submits (item name, optional photo, optional notes), and the issue is created on the server.
2. **Given** the user opens "Wrong Item Received" from Help Center and enters a valid order number, **When** the app validates the order via the order-details endpoint, **Then** the order's brand name is displayed read-only; the user selects their preferred resolution (exchange or refund) and uploads required photos; upon submit, the issue is created on the server and confirmed.
3. **Given** the user opens any issue report and enters an order number that does not exist or does not belong to them, **When** the app calls the order-details endpoint, **Then** an error message is shown and the user cannot proceed to submit.
4. **Given** the user opens "Damaged Item" from Help Center and enters a valid order number, **When** the app validates the order via the order-details endpoint, **Then** the order's brand name is displayed read-only; the user selects or enters a valid product name from the order; the user provides optional notes and uploads required photos; upon submit, the issue is created on the server and confirmed.
5. **Given** the user opens "Late Order", enters a valid order number, and the order delivery date has passed, **When** the user submits with optional notes, **Then** the issue is created on the server and confirmed.
6. **Given** the user opens "Cancel Order" and enters a valid order number for an order that has not yet shipped, **When** the app validates the order and confirms its status permits cancellation, **Then** the user submits a cancellation request with a reason, the order updates, and a confirmation is shown.
7. **Given** the user opens "Cancel Order" and enters a valid order number for an order that has already shipped, **When** the app validates the order, **Then** a clear error message explains cancellation is no longer possible and submission is blocked.
8. **Given** an issue type that requires photo upload, **When** the user attaches an image, **Then** the image is uploaded first to the image upload endpoint and the returned URL is included in the issue report.
9. **Given** a server error on submission, **When** the submit fails, **Then** the user is shown an error message and can retry without losing their entered data.

---

### Edge Cases

- What happens when the auth token expires mid-session while fetching notifications?
- How does the app handle empty states for each list (no favorites, no brands followed, no reviews)?
- If a user tries to submit a review for a product they've already reviewed, the server rejects the request and the app displays the error. The "Write a review" button remains visible — no client-side guard.
- What if the photo upload succeeds but the subsequent issue submission fails — is the orphaned upload handled gracefully?
- What if cancellation eligibility cannot be determined (e.g. order status is unknown)?

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The app MUST fetch and display real notification data from the server, organized into "Followed Brands" and "System Updates" sections.
- **FR-002**: The app MUST display all unread notifications for each section; when a section has zero unread, it MUST display only the last 3 read notifications for that section.
- **FR-003**: The app MUST automatically call the mark-all-as-read endpoint when the Notifications screen is opened — there is no manual mark-as-read action available to the user.
- **FR-004**: Notification CTAs with `targetType` of `brand`, `product`, or `order` MUST navigate the user to the corresponding detail screen.
- **FR-005**: The app MUST fetch and display the user's notification preference settings from the server.
- **FR-006**: Changes to notification settings MUST be persisted to the server immediately upon toggle.
- **FR-007**: The app MUST fetch and display the user's favorite products from the server with pagination.
- **FR-008**: Users MUST be able to add or remove a product from favorites exclusively from the product detail screen; the Favorites list is read-only and does not expose a remove action. The favorite icon MUST show a loading state while the server call is in progress and update to reflect the server's response on completion.
- **FR-009**: The app MUST fetch and display the user's followed brands from the server with pagination.
- **FR-010**: Users MUST be able to follow or unfollow a brand exclusively from the brand detail screen; the Favorites Brands list is read-only and does not expose a follow/unfollow action. The Follow/Unfollow button MUST show a loading state while the server call is in progress and update to reflect the server's response on completion. The follow state MUST be consistent between the brand detail screen and the Favorites list.
- **FR-011**: The app MUST fetch and display product reviews including the aggregate rating summary and individual review cards, with support for pagination.
- **FR-012**: Users MUST be able to sort reviews by newest, highest rating, or lowest rating.
- **FR-013**: Authenticated users MUST be able to submit a new product review (rating, title, comment). The "Write a review" button is always shown; the server rejects duplicate reviews and the app surfaces the server's error message.
- **FR-014**: Users MUST be able to edit their own review only — deletion of reviews is not supported. The server's `isOwnReview` flag MUST be used to determine ownership and display the edit option.
- **FR-015**: The app MUST fetch live contact support details (phone, email, WhatsApp, working hours) from the server on the Contact Support screen.
- **FR-016**: Users MUST be able to upload images before submitting an issue report; the upload MUST complete before the issue is submitted.
- **FR-017**: Users MUST be able to report a missing item by entering an order number manually; the app MUST validate the order and display the brand name read-only. The user MUST provide the item name, an optional photo, and optional notes.
- **FR-018**: Users MUST be able to report a wrong item received by entering an order number manually; the app MUST call the existing order-details endpoint to validate the order and resolve the brand name, which is then displayed read-only. If the order number is invalid or not found, an error MUST be shown and submission blocked. The user selects their preferred resolution (exchange or refund) and uploads required photos.
- **FR-019**: Users MUST be able to report a damaged item by entering an order number manually; the app MUST validate the order as above. The user MUST enter a product name, matched against the resolved order items to fix the `productId`. The user provides optional notes and uploads required photos.
- **FR-020**: Users MUST be able to report a late order by entering an order number manually; the app MUST validate the order. The user provides optional notes.
- **FR-021**: Users MUST be able to request order cancellation with a reason by entering an order number manually; the app MUST validate the order and its status to prevent cancellation requests for orders that have already shipped.
- **FR-022**: All data-loading screens MUST display a loading indicator while fetching and a user-friendly error state with a retry action on failure.
- **FR-023**: All list screens MUST display an appropriate empty-state when the server returns no results.

### Key Entities

- **Notification**: Has id, badge (New/Read), title, body, CTA (label, targetType, targetId), imageUrl, isRead, createdAt. Belongs to a section (followed_brands or system_updates).
- **NotificationSettings**: Four boolean flags — general, orderUpdates, newProductAlerts, deliveryUpdates.
- **FavoriteProduct**: A product snapshot with id, name, pricing, discountType, imagePaths, and brand reference.
- **FollowedBrand**: A brand snapshot with id, name, logoUrl, coverImageUrl, isFollowing flag.
- **ProductReview**: Has id, rating (1–5), title, comment, user reference (name, avatar), isOwnReview flag, createdAt.
- **ReviewSummary**: averageRating, totalReviews, ratingBreakdown (counts per star level 1–5).
- **OrderIssue**: Has id, type (missing_item, wrong_item, damaged_item, late_order, cancellation), status (submitted, under_review, resolved, rejected), createdAt.
- **ContactInfo**: phone, phoneWorkingHours, email, emailResponseTime, whatsapp, whatsappAvailability.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: All 5 feature areas (notifications, favorites, reviews, help center, order issues) display live server data — zero screens left with placeholder or hardcoded content.
- **SC-002**: Users can complete an order issue report (any type) from start to submission confirmation in under 3 minutes.
- **SC-003**: All notifications are automatically marked as read on the server each time the Notifications screen is opened, with no manual user action required.
- **SC-004**: Follow/unfollow and favorite/unfavorite buttons show a loading state while the server call is in progress; the button reflects the correct state (success or failure) only after the server responds — no optimistic update.
- **SC-005**: All list screens handle pagination — subsequent pages load correctly when the user scrolls to the bottom.
- **SC-006**: All screens display a meaningful error message and a retry action when the network is unavailable or the server returns an error.
- **SC-007**: Contact support details on the Help Center screen reflect the server's current values without requiring an app update.
- **SC-008**: The app does not allow submitting an issue report if a required photo upload has not yet completed successfully.

---

## Assumptions

- The existing Dio client, GetIt DI container, BLoC/Cubit pattern, and Retrofit code generation are used for all new API integrations (consistent with the Orders feature implementation).
- FAQ content and Help Center menu structure remain hardcoded in localization files — only the Contact Support screen fetches live data.
- A single image upload endpoint (`POST /uploads/images`) is shared across all issue report types.
- The server enforces business rules (e.g. cancellation eligibility, duplicate reviews) and returns clear error messages; the app surfaces these errors to the user without re-implementing the logic client-side.
- The `isOwnReview` flag returned by the server is the authoritative source for determining review ownership (not a client-side user ID comparison).
- Pagination defaults used: products and brands — 20 per page; reviews — 10 per page, consistent with the API spec.
- The notification unread count badge shown elsewhere in the app (e.g. tab bar) is driven by `totalUnreadCount` from the notifications response.
