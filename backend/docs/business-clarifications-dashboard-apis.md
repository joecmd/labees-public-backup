# Business Clarification Sheet: Dashboard APIs (Admin + Vendor)

## Why this document

This sheet captures business decisions needed to finalize dashboard-related APIs for admin and vendor panels.

Goal: avoid mismatched numbers between business reports, mobile app, and dashboard cards/charts.

## Current implementation scope (backend)

The team is implementing these endpoints now:

- `GET /api/v1/admin/dashboard/stats`
- `GET /api/v1/admin/dashboard/sales-chart?period=daily|weekly|monthly`
- `GET /api/v1/admin/orders`
- `GET /api/v1/admin/orders/:orderId`
- `PATCH /api/v1/admin/orders/:orderId/status`
- `GET /api/v1/admin/settings`
- `PATCH /api/v1/admin/settings`
- `GET /api/v1/vendor/dashboard/stats`
- `GET /api/v1/vendor/dashboard/sales-chart?period=daily|weekly|monthly`

Deferred (not in this milestone unless business asks):

- Admin customer management APIs (`/api/v1/admin/users` list/detail/update/delete)

---

## Decisions from business (confirmed)

Business answers have been filled and approved.

| ID  | Decision needed                                                           | Why needed                                          | Recommended default (if no answer)                                                                                        | Business answer                                                                  |
| --- | ------------------------------------------------------------------------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| B1  | How is `totalRevenue` defined? (gross vs net)                             | Dashboard and chart values depend on formula        | **Net realized revenue** = item totals after discounts + shipping + tax - refunds; count only delivered orders            | Accepted default                                                                 |
| B2  | Which order statuses count in KPI totals (`totalOrders`, `totalRevenue`)? | Prevents reporting mismatch                         | Count `delivered` for revenue; count all except `cancelled` for operational order volume                                  | Accepted default                                                                 |
| B3  | How is `activeVendors` defined?                                           | KPI meaning is ambiguous                            | Vendors with at least 1 delivered order in the selected window                                                            | Any vendor with at least 1 order in any status during selected period            |
| B4  | What must appear in `statusBreakdown`?                                    | Card/table needs exact statuses                     | Include `pending`, `preparing`, `outForDelivery`, `delivered`, `cancelled`                                                | Always show all 5 statuses and include zero counts                               |
| B5  | Sales chart period windows: what does `daily`, `weekly`, `monthly` mean?  | Required to build chart buckets                     | `daily` = last 30 days (day buckets), `weekly` = last 12 weeks (week buckets), `monthly` = last 12 months (month buckets) | Accepted default                                                                 |
| B6  | What timezone should all dashboard metrics use?                           | Date grouping changes counts and revenue            | `Asia/Riyadh` (or product official timezone)                                                                              | Accepted default (`Asia/Riyadh`)                                                 |
| B7  | What is the week start day for weekly charts?                             | Impacts weekly totals                               | Saturday (regional default)                                                                                               | Sunday                                                                           |
| B8  | Allowed admin order status transitions?                                   | Needed for status update validation                 | Enforce strict flow: `pending -> preparing -> outForDelivery -> delivered`; allow cancel only before delivered            | Accepted default                                                                 |
| B9  | On admin status update, what side effects are required?                   | Determines background logic                         | Create audit log + send push notification; no stock adjustment unless explicitly requested                                | Accepted default                                                                 |
| B10 | Which admin roles can update order status and settings?                   | Security and RBAC requirement                       | `super_admin` only for settings; `admin` + `super_admin` for order status                                                 | Accepted default                                                                 |
| B11 | Which settings keys should be exposed in `/admin/settings`?               | Backend contract cannot be finalized without schema | Start with `shippingFee`, `freeShippingThreshold`, `taxPercent`, `supportPhone`, `supportEmail`                           | Accepted default                                                                 |
| B12 | For vendor stats, how to calculate `avgRating`?                           | Vendor KPI can vary by method                       | Weighted average of all published product reviews (1-5), rounded to 1 decimal                                             | Simple average of all star ratings, rounded to 1 decimal                         |
| B13 | For vendor stats, what does `returnCount` mean?                           | Needs clear source data                             | Number of order issues created in selected period for that vendor                                                         | Count complaints, return requests, and refund requests opened in selected period |
| B14 | Issues endpoint strategy for vendor panel                                 | Endpoint contract consistency                       | Keep existing `GET /api/v1/orders/:orderId/issues` with strict auth filtering to vendor-owned orders only                 | Accepted default                                                                 |
| B15 | Confirm customer management is out of current milestone                   | Protects timeline and scope                         | Confirm deferred to next phase                                                                                            | Accepted default                                                                 |

---

## Additional optional decisions (nice to have now)

| ID  | Decision needed                                                    | Recommended default                 | Business answer  |
| --- | ------------------------------------------------------------------ | ----------------------------------- | ---------------- |
| O1  | Should dashboard expose comparison vs previous period (% up/down)? | Not in current milestone            | Accepted default |
| O2  | Should cancelled orders appear in chart tooltip/legend?            | Show as separate count, not revenue | Accepted default |
| O3  | Should admin be allowed to edit delivered orders?                  | No (read-only after delivered)      | Accepted default |

---

## Engineering handoff (final rules)

- `totalRevenue`: net realized revenue, delivered orders only.
- `totalOrders`: all non-cancelled orders.
- `activeVendors`: any vendor with >= 1 order in any status within selected period.
- `statusBreakdown`: always return all statuses (`pending`, `preparing`, `outForDelivery`, `delivered`, `cancelled`) including zero counts.
- Chart windows: `daily` last 30 days, `weekly` last 12 weeks, `monthly` last 12 months.
- Timezone: `Asia/Riyadh`.
- Weekly buckets start on Sunday.
- Order transitions: `pending -> preparing -> outForDelivery -> delivered`; cancellation allowed only before delivered.
- Status update side effects: audit log + push notification; no stock adjustment.
- RBAC: `super_admin` can edit settings; `admin` and `super_admin` can update order status.
- Settings keys: `shippingFee`, `freeShippingThreshold`, `taxPercent`, `supportPhone`, `supportEmail`.
- Vendor `avgRating`: simple average of all stars, rounded to 1 decimal.
- Vendor `returnCount`: count opened complaints, return requests, and refund requests in selected period.
- Vendor issues endpoint: keep `GET /api/v1/orders/:orderId/issues` with strict ownership filtering.
- Admin customer management endpoints remain deferred.

---

## Acceptance criteria for business sign-off

Business sign-off is considered complete when:

- All B1-B15 rows are answered.
- Any deviation from recommended defaults is explicitly written.
- A single business owner approves the final rules.

## Sign-off

- Business owner name: Youssef Soliman
- Team/department: Business
- Date: 2026-04-17
- Notes: Approved business rules for dashboard APIs.
