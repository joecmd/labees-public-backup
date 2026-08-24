# Quickstart: API Integration — Notifications, Favorites, Reviews, Help Center & Order Issues

**Feature**: `001-integrate-apis` | **Date**: 2026-04-09

---

## Prerequisites

- Flutter SDK matching `sdk: ^3.8.1`
- Dart 3 sound null safety
- All packages already in `pubspec.yaml` (no new dependencies required for this feature)

---

## Build Commands

Run after every change to any file annotated with `@RestApi`, `@freezed`, `@JsonSerializable`, or `@AutoRouterConfig`:

```sh
dart run build_runner build -d
```

The `-d` flag deletes conflicting outputs automatically.

---

## Localization Update

If any new user-facing strings are added to `assets/langs/ar.json` or `assets/langs/en.json`:

```sh
# Generate typed key constants
dart run easy_localization:generate \
  -f keys \
  -o locale_keys.g.dart \
  -S ./assets/langs \
  -O ./lib/core/localization

# Generate asset loader
dart run easy_localization:generate \
  -S ./assets/langs \
  -O ./lib/core/localization
```

---

## New Strings Required

The following keys need to be added to both `ar.json` and `en.json`:

| Key | English | Arabic |
|-----|---------|--------|
| `notifications.mark_all_read` | "Mark all as read" | "تعليم الكل كمقروء" |
| `notifications.settings_title` | "Notification Settings" | "إعدادات الإشعارات" |
| `notifications.empty` | "No notifications yet" | "لا توجد إشعارات حتى الآن" |
| `reviews.write_review` | "Write a Review" | "اكتب تقييمًا" |
| `reviews.edit_review` | "Edit Review" | "تعديل التقييم" |
| `reviews.sort.newest` | "Newest" | "الأحدث" |
| `reviews.sort.highest_rating` | "Highest Rating" | "أعلى تقييم" |
| `reviews.sort.lowest_rating` | "Lowest Rating" | "أقل تقييم" |
| `reviews.submit` | "Submit Review" | "إرسال التقييم" |
| `reviews.empty` | "No reviews yet" | "لا توجد تقييمات بعد" |
| `order_issues.validate_order` | "Validate Order" | "التحقق من الطلب" |
| `order_issues.order_not_found` | "Order not found" | "الطلب غير موجود" |
| `order_issues.submit_success` | "Your report has been submitted" | "تم إرسال تقريرك" |
| `order_issues.cancel_success` | "Cancellation request submitted" | "تم إرسال طلب الإلغاء" |
| `favorites.empty_products` | "No favorite products yet" | "لا توجد منتجات مفضلة بعد" |
| `favorites.empty_brands` | "No followed brands yet" | "لا توجد علامات تجارية متابعة بعد" |
| `help_center.contact_error` | "Could not load contact info" | "تعذر تحميل معلومات الاتصال" |
| `common.retry` | "Retry" | "إعادة المحاولة" |
| `common.loading_error` | "Something went wrong" | "حدث خطأ ما" |

---

## Verification Steps

After completing the implementation, run in order:

```sh
flutter pub get
dart run build_runner build -d
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization
flutter analyze
flutter test
```

All commands must exit with code 0 before the feature branch is considered ready for review.

---

## Manual Smoke-Test Checklist

After installation:

- [ ] Open Notifications → data loads, "New" badges visible → reopening shows read state
- [ ] Open Notification Settings → 4 toggles reflect server state → toggle one → reload → state persists
- [ ] Open Favorites → products list loads from server → scroll to bottom → next page loads
- [ ] Open Favorites → Brands tab loads → scroll to bottom → next page loads
- [ ] Open any product → favorite icon taps → shows spinner → updates
- [ ] Open any brand → Follow/Unfollow taps → shows spinner → updates
- [ ] Open product reviews → summary + list loads → submit new review → appears in list
- [ ] Open Help Center → Contact Support → phone/email/WhatsApp load from server
- [ ] Open Help Center → Missing Item → fill form → submit → success message
- [ ] Open Help Center → Wrong Item → enter valid order → brand auto-fills → submit → success
- [ ] Open Help Center → Wrong Item → enter invalid order → error message shown
- [ ] Open Help Center → Cancel Order → fill form → submit → status updates
