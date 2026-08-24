# Contract — Product Reviews

Source: `api-alignment-report-2.md` §3.

## `POST /products/{productId}/reviews` — unchanged (verify)

Body (already aligned in [submit_review_request_model.dart](../../../lib/features/reviews/data/models/submit_review_request_model.dart)):

```json
{ "rating": 5, "title": "...", "comment": "..." }
```

| Field | Type | Required | Constraints |
|-------|------|----------|-------------|
| `rating` | int | ✅ | 1–5 |
| `title` | string | ✅ | 1–120 chars (UI enforces) |
| `comment` | string | ✅ | 1–2000 chars (UI enforces) |

UI verification: confirm the review composer enforces title required and comment required client-side; both blocking submit when empty.

## `PATCH /products/{productId}/reviews/{reviewId}` — verb change

- App change: `@PUT` → `@PATCH` in [reviews_api_service.dart](../../../lib/features/reviews/data/apis/reviews_api_service.dart#L33)
- Body unchanged (already has optional `rating`, `title`, `comment`).

```json
{ "rating": 4, "title": "...", "comment": "..." }
```

At least one field MUST be present.

## `GET /products/{productId}/reviews` and `DELETE` — unchanged

No client-side change.

## Read-side resilience

The review list/detail rendering MUST handle reviews where `title` is null or empty (legacy data — see [spec.md](../spec.md) FR-007).
