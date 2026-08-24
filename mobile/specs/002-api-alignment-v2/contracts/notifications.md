# Contract — Notifications (verb-only changes)

Source: `api-alignment-report-2.md` §1.

## `PATCH /notifications/{notificationId}/read`

- App change: `@PUT` → `@PATCH` in [notifications_api_service.dart](../../../lib/features/notifications/data/apis/notifications_api_service.dart#L18)
- No body. Auth required.
- 200 response: `{ "success": true, "message": "..." }`

## `PATCH /notifications/read-all`

- App change: `@PUT` → `@PATCH` in [notifications_api_service.dart](../../../lib/features/notifications/data/apis/notifications_api_service.dart#L23)
- No body. Auth required.
- 200 response: `{ "success": true, "message": "..." }`

## `PATCH /notifications/settings`

- App change: `@PUT` → `@PATCH` in [notifications_api_service.dart](../../../lib/features/notifications/data/apis/notifications_api_service.dart#L29)
- Body: any subset of `{ general, orderUpdates, newProductAlerts, deliveryUpdates }` (booleans). At least one MUST be present.
- 200 response: `{ "success": true, "data": { general, orderUpdates, newProductAlerts, deliveryUpdates } }`

## `GET /notifications` and `GET /notifications/settings` — unchanged

No client-side change.
