# Implementation Plan: Auth Screens UI

**Branch**: `001-auth-ui` | **Date**: 2026-04-01 | **Spec**: [spec.md](../../.specify/features/001-auth-ui/spec.md)  
**Input**: Feature specification from `/specs/001-auth-ui/spec.md`

## Summary

Implement the full UI for all 5 authentication screens (Login, Create Account, Reset Password, OTP Verification, New Password) matching the Figma designs with pixel-accurate fidelity, full responsiveness via `flutter_screenutil`, and RTL/LTR support via `easy_localization`. The Login screen is already complete; the remaining 4 are stubs that need full implementation. All screens share a common card layout (white rounded card on `#f5f7fa` background) and a shared header widget (logo + language toggle). New `TextStyles` entries for Changa headings must be added to `app_text_styles.dart` before widget work begins.

## Technical Context

**Language/Version**: Dart 3.8+ / Flutter 3.x  
**Primary Dependencies**: flutter_bloc 9.1, get_it 9.2, go_router 17.1, flutter_screenutil 5.9, easy_localization 3.0, freezed 3.1, pinput 6.0, intl_phone_field 3.2, gap 3.0, flutter_svg 2.2  
**Storage**: shared_preferences (auth token only — already wired in `SharedPrefHelper`)  
**Testing**: flutter_test (widget tests); bloc_test/mockito unavailable due to analyzer conflict (tracked in pubspec comment)  
**Target Platform**: Flutter Web (browser viewport), also builds for mobile  
**Project Type**: Web dashboard / multi-platform Flutter app  
**Performance Goals**: 60 fps, card animations smooth on mid-range desktop  
**Constraints**: All dimensions via `screenutil`; all strings via `easy_localization`; all colors/text styles from `AppColors`/`TextStyles`; no inline literals; constitution §III applies fully  
**Scale/Scope**: 5 auth screens, 1 shared header widget, 4 new form-field widgets, 2 new TextStyle entries

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| §I Clean Architecture | ✅ PASS | Domain layer is **omitted** for all auth screens — pure UI pass-through. AuthCubit injects no repo yet (stubs). Comment `// Domain layer omitted: pure pass-through` is already present in AuthCubit. When real API wiring happens, domain layer must be introduced. |
| §II SOLID | ✅ PASS | Each widget has single responsibility; AuthCubit is the one Cubit for the feature. |
| §III UX Consistency | ✅ PASS | `flutter_screenutil` used throughout; `go_router` + `routePath` constants already in place; Changa styles will be added to `app_text_styles.dart` before use. |
| §IV Testing | ⚠️ PARTIAL | Widget tests required per §IV for each screen (happy-path). `bloc_test` unavailable — unit test workaround documented. Integration test required for P1 (Login). |
| §V Code Quality | ✅ PASS | `@freezed` states exist; `Gender` enum already in `constants.dart`; `OtpOrigin` enum already in `constants.dart`; no new enums needed. |
| §VII Cubit Conventions | ✅ PASS | `AuthCubit` is the single Cubit for the auth feature. States declared with `@freezed`. Password visibility managed via `StatefulWidget/setState` (§VII-3). |
| §VIII Decomposition | ✅ PASS | Each screen extracts sub-widgets per §VIII rules. Shared card header extracted as `AuthCardHeader`. Form field groups extracted per screen. |

**Post-design re-check**: All gates pass. No violations requiring justification in Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/001-auth-ui/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
│   └── navigation.md
└── tasks.md             # Phase 2 output (/speckit.tasks command)
```

### Source Code (repository root)

```text
lib/
├── core/
│   ├── themes/
│   │   ├── app_text_styles.dart     # ADD: changa35DarkBlueBold, changa25WhiteBold
│   │   ├── app_colors.dart          # No changes needed — all colors already present
│   │   └── font_helper.dart         # No changes needed
│   └── widgets/
│       └── app_text_form_field.dart # No changes needed
│
└── features/
    └── auth/
        └── presentation/
            ├── cubits/
            │   ├── auth_cubit.dart           # No changes for UI phase
            │   └── auth_state.dart           # No changes for UI phase
            ├── screens/
            │   ├── login_screen.dart          # ✅ DONE — no changes needed
            │   ├── create_account_screen.dart  # 🔧 REPLACE stub with full UI
            │   ├── reset_password_screen.dart  # 🔧 REPLACE stub with full UI
            │   ├── otp_verification_screen.dart # 🔧 REPLACE stub with full UI
            │   └── new_password_screen.dart    # 🔧 REPLACE stub with full UI
            └── widgets/
                ├── login_form_fields.dart       # ✅ DONE — no changes needed
                ├── create_account_text.dart     # ✅ DONE — no changes needed
                ├── auth_card_header.dart        # 🆕 NEW — shared logo + lang toggle
                ├── create_account_form_fields.dart # 🆕 NEW — all Create Account inputs
                ├── gender_toggle.dart           # 🆕 NEW — Male/Female mutually exclusive toggle
                ├── password_form_fields.dart    # 🆕 NEW — password + confirm password (reused in Create Account + New Password)
                └── otp_form_field.dart          # 🆕 NEW — OTP code input (wraps pinput or AppTextFormField)

test/
└── features/
    └── auth/
        └── presentation/
            └── screens/
                ├── create_account_screen_test.dart
                ├── reset_password_screen_test.dart
                ├── otp_verification_screen_test.dart
                └── new_password_screen_test.dart
```

**Structure Decision**: Single Flutter project (Option 1 adapted for Flutter). Auth feature follows the existing `lib/features/auth/presentation/` structure. No new feature folders needed — all work is within the existing auth feature. New widgets are added to `presentation/widgets/`. Core theme files are updated in `lib/core/themes/`.

## Complexity Tracking

> No constitution violations requiring justification.
