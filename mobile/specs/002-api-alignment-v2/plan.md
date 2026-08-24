# Implementation Plan: API Alignment v2

**Branch**: `002-api-alignment-v2` | **Date**: 2026-05-15 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `specs/002-api-alignment-v2/spec.md`

## Summary

Align the Flutter app's API client with the final v2 contract documented in `api-alignment-report-2.md`. Touchpoints: Notifications (verb), Favorites/Follows (path-param IDs), Product Reviews (PATCH verb on update), Image Upload (multipart field name + return both `fileId` and `imageUrl`), and the four Order Issue submission endpoints (drop free-text item/brand fields and `photoUrls` strings; adopt `orderItemIndex` + `fileIds`). The biggest behavioral delta is on the issue-report screens, where free-text item inputs must be replaced with an item picker populated from the loaded order.

Technical approach: surgical updates to existing Retrofit services, request/response models, and the affected screens. Generated files (`*.g.dart`) are regenerated via `build_runner`. No new packages, no new architecture layers, no new feature folders. The cubit-state pattern (`@freezed` sealed unions, `Either<ApiErrorHandler, T>`) and the existing UI feedback patterns (`ErrorRetryWidget`, `AppDialogs.showDialogError`/`Success`) are reused as-is.

## Technical Context

**Language/Version**: Dart 3 (sound null safety, `sdk: ^3.8.1`)
**Primary Dependencies**: `flutter_bloc`, `freezed`, `retrofit 4.7.1`, `dio 5.9.0`, `dartz`, `get_it 9.2.0`, `json_serializable`, `infinite_scroll_pagination`, `image_picker`
**Storage**: `shared_preferences` (auth token via `DioClient` interceptor) — unchanged
**Testing**: `flutter_test`, `bloc_test`, `mockito` — `bloc_test` for cubit deltas where state changes; widget smoke tests for any rebuilt screen
**Target Platform**: iOS, Android, Web (Flutter mobile-app project)
**Project Type**: Flutter mobile app (single project, three-layer per feature: `data/` `domain/` `presentation/`)
**Performance Goals**: Maintain 60 fps on target tier (no change). Network timeouts unchanged (`connectTimeout` ≤ 10 s, `receiveTimeout` ≤ 15 s).
**Constraints**: Must coordinate cutover with backend deploy of v2 contract — old generic `POST /orders/:orderId/issues` will be removed in the same backend release.
**Scale/Scope**: 7 endpoint touchpoints, ~13 source files modified, 4 issue-report screens partially reworked for item-picker UX. No schema migrations on disk.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Evaluating each principle from constitution v1.6.0:

| Principle | Status | Notes |
|-----------|--------|-------|
| **I. Clean Architecture** | ✅ Pass | All changes stay within established `data/` and `presentation/` layers. Repository interfaces and use cases continue to return `Either<ApiErrorHandler, T>`. No cross-feature imports introduced. The Reviews and Favorites features already follow the standard 3-layer split — only request/response shapes change. |
| **II. SOLID** | ✅ Pass | Per-issue-type request models remain distinct (ISP). The `HelpCenterCubit` continues to own the four issue-report concern groups. No god-class growth — total cubit churn limited to 6 method bodies + a few new controllers. |
| **III. UX Consistency** | ✅ Pass | Item picker UI on issue screens MUST use existing app theme, `flutter_screenutil`, and `easy_localization` keys. `ErrorRetryWidget` for screen-level errors and `AppDialogs.showDialogError`/`Success` for item-level operations remain the only error/success surfaces (Principle VIII). Loading uses `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`. |
| **IV. Testing Standards** | ⚠️ Partial — see Complexity Tracking | Cubit-level tests for the changed flows are required. Widget tests for the new item-picker behavior on the four issue screens are required. We do not need to add tests where only field names changed and behavior is unchanged. |
| **V. Code Quality** | ✅ Pass | All updated request models stay `@JsonSerializable`. New `OrderItemRef`-style enums (e.g., `WrongItemResolution` with `exchange`/`refund`) MUST live in `core/helpers/constants.dart` per Principle V; do NOT inline them in feature folders. `build_runner build -d` re-runs are part of the task list. No file expected to exceed 300 lines after these edits. |
| **VI. Performance** | ✅ Pass | No timeout, pagination, image-loading, or memory implications. |
| **VIII. State UI Standards** | ✅ Pass | Issue-screen loading/error/success patterns already conform; the item picker is rendered inside the existing `BlocBuilder`/`BlocListener` scaffolding. |
| **IX. Cubit & State Conventions** | ✅ Pass | `HelpCenterCubit` already groups concerns with comment headers and uses `listenWhen`/`buildWhen` filters. We extend the existing concerns (e.g., add `selectedOrderItemIndex` per screen), no new cubit. |
| **X. Core Infrastructure Reuse** | ✅ Pass | Item picker widget will live first in `features/help_center/presentation/widgets/`. If a second feature needs it, it MUST be promoted to `core/widgets/` per the principle. Do not pre-emptively wrap any core widget. |

**Gate verdict**: PASS for Phase 0 with one tracked deviation (testing scope) — see Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/002-api-alignment-v2/
├── plan.md              # This file (/speckit.plan command output)
├── spec.md              # Feature spec (/speckit.specify output)
├── research.md          # Phase 0 — decisions on each contract delta
├── data-model.md        # Phase 1 — entity / model changes
├── quickstart.md        # Phase 1 — manual verification recipe
├── contracts/           # Phase 1 — agreed request/response shapes per endpoint
│   ├── notifications.md
│   ├── favorites-follows.md
│   ├── reviews.md
│   ├── uploads.md
│   └── order-issues.md
├── checklists/
│   └── requirements.md  # Spec quality checklist
└── tasks.md             # Phase 2 output (/speckit.tasks — NOT created here)
```

### Source Code (repository root)

This is a Flutter mobile app following the constitution's three-layer per-feature structure. Touched paths only:

```text
lib/
├── core/
│   └── helpers/
│       └── constants.dart                            # add WrongItemResolution enum (per Principle V)
└── features/
    ├── notifications/
    │   └── data/apis/
    │       └── notifications_api_service.dart        # PUT → PATCH on 3 routes
    ├── favorite/
    │   ├── data/
    │   │   ├── apis/
    │   │   │   ├── favorites_api_service.dart        # add/follow: @Query → @Path
    │   │   │   └── favorites_api_constants.dart      # path templates with {productId} / {brandId}
    │   │   └── repos/
    │   │       └── favorites_repo_impl.dart          # call-site signatures unchanged
    │   └── presentation/
    │       └── (no UI changes)
    ├── reviews/
    │   └── data/apis/
    │       └── reviews_api_service.dart              # updateReview: @PUT → @PATCH
    └── help_center/
        ├── data/
        │   ├── apis/
        │   │   └── order_issues_api_service.dart     # response shapes unchanged on call sites; no path edits
        │   └── models/
        │       ├── image_upload_response_model.dart  # add fileId
        │       ├── missing_item_request_model.dart   # rebuild fields
        │       ├── wrong_item_request_model.dart     # rebuild fields
        │       ├── damaged_item_request_model.dart   # rebuild fields
        │       ├── late_order_request_model.dart     # already aligned
        │       └── order_issue_model.dart            # response field set
        └── presentation/
            ├── cubits/
            │   ├── help_center_cubit.dart            # capture fileIds + selected order item index per screen
            │   └── help_center_state.dart            # imageUploadSuccess now carries (fileId, imageUrl)
            ├── screens/
            │   ├── damaged_item_screen.dart          # item picker; remove free-text product/brand
            │   ├── item_missing_screen.dart          # item picker; remove free-text item/brand
            │   └── wrong_item_received_screen.dart   # item picker; brand auto-derived from item
            └── widgets/
                ├── photo_upload_box.dart             # surface fileId via callback (or use cubit list of UploadedFile)
                └── order_item_picker.dart            # NEW — list-of-items picker widget

test/
└── features/
    ├── favorite/                                     # cubit/repo tests for new path-param call shape
    ├── reviews/                                      # cubit test for PATCH update
    └── help_center/                                  # cubit + screen widget tests for picker + new bodies
```

**Structure Decision**: Single Flutter mobile-app project. No new feature folders. All changes confined to four existing features (`notifications`, `favorite`, `reviews`, `help_center`) plus one shared enum addition in `core/helpers/constants.dart`. The constitution's three-layer rule is preserved — no presentation-layer code starts importing `data/` directly, and use cases continue returning `Either<ApiErrorHandler, T>`.

## Complexity Tracking

> Filled because Constitution Check flagged one deviation under Principle IV (Testing Standards).

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| **Limited test additions** — no widget tests for screens whose only change is request shape (e.g., favorites toggle, brand follow, review update method change). | These changes do not alter rendered UI states; the test would assert behavior that already passes against the old code. The cubit and repo layers ARE getting unit-test coverage for the new shapes, which is where the real risk lives. | Adding mirror widget tests for every touched screen would inflate the changeset for low signal. The constitution's 80% line-coverage target on `domain/` and `core/` is unaffected, since this work touches `data/` and `presentation/` only. |

The four issue-report screens DO get widget smoke tests because their rendered UI changes (item picker replaces free-text inputs).
