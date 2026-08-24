# Tasks: Auth Screens UI

**Input**: Design documents from `/specs/001-auth-ui/`
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/navigation.md ✅, quickstart.md ✅

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3)
- Exact file paths are included in every task description

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Verify environment is ready before any implementation begins.

- [X] T001 Verify all pubspec.yaml dependencies resolve cleanly by running `flutter pub get` and confirming no version conflicts in pubspec.lock

**Checkpoint**: All packages available — foundational work can begin.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core theme and widget infrastructure that ALL auth screens depend on. No user story screen work can begin until this phase is complete.

**⚠️ CRITICAL**: T002 (TextStyles) must complete before T004 (AuthCardHeader) since the header references new style constants.

- [X] T002 Add `changa35DarkBlueBold` and `changa25WhiteBold` static TextStyle entries to `lib/core/themes/app_text_styles.dart` — `changa35DarkBlueBold`: fontFamily `FontFamilyHelper.changa`, fontSize `35.sp`, fontWeight `FontWeightHelper.bold`, color `AppColors.mainDarkBlueColor`; `changa25WhiteBold`: same font/weight, fontSize `25.sp`, color `AppColors.whiteColor`
- [X] T003 [P] Add all new auth localization keys to `assets/langs/en.json` and `assets/langs/ar.json` — keys: `create_account_title`, `full_name`, `email`, `phone`, `license_number`, `what_is_your_gender`, `male`, `female`, `password`, `confirm_password`, `create_account_button`, `already_have_account`, `sign_in`, `reset_password_title`, `reset_password_subtitle`, `phone_number`, `reset_password_button`, `verification_title`, `verification_subtitle`, `please_enter_code`, `continue_button`, `didnt_receive_code`, `resend_code`, `new_password_title`, `new_password_subtitle`, `new_password_button`, `forgot_your_password`, `reset_password_link`
- [X] T004 Create `AuthCardHeader` stateless widget in `lib/features/auth/presentation/widgets/auth_card_header.dart` — displays Labees SVG logo (left), language toggle button (right, dark navy bg, "English" text, `8.r` border radius, `34.h` × `91.w`), and `Divider` below; reference `login_screen.dart` lines 104–145 for the existing inline pattern
- [X] T005 [P] Create `PasswordFormFields` stateful widget in `lib/features/auth/presentation/widgets/password_form_fields.dart` — constructor params: `TextEditingController passwordController`, `TextEditingController confirmPasswordController`, `bool showConfirmPassword = true`; owns `_obscurePassword` and `_obscureConfirm` booleans via `setState`; renders two `AppTextFormField`s with visibility-toggle suffix icons; confirm field hidden when `showConfirmPassword` is false

**Checkpoint**: Foundation ready — all user story screens can now be implemented.

---

## Phase 3: User Story 1 — Vendor Login (Priority: P1) 🎯 MVP

**Goal**: Login screen is verified functional with a widget test confirming all required UI elements render.

**Independent Test**: Run `flutter test test/features/auth/presentation/screens/login_screen_test.dart` — test pumps `LoginScreen` inside `BlocProvider<AuthCubit>`, asserts email field, password field, Login button, "Create an account" link, and "Forgot your password?" link are all present.

> **Note**: `LoginScreen` implementation is already complete (`login_screen.dart` ✅). This phase adds the required widget test per constitution §IV.

- [X] T006 [US1] Write happy-path widget test for `LoginScreen` in `test/features/auth/presentation/screens/login_screen_test.dart` — pump `LoginScreen` wrapped in `BlocProvider<AuthCubit>` + `ScreenUtilInit` + `EasyLocalization`, then `find.byType(AppTextFormField)` to assert email and password fields render, `find.byType(AppTextButton)` to assert Login button renders, and `find.text` to assert "Create an account" and "Forgot your password?" links are visible

**Checkpoint**: User Story 1 fully verified — Login flow independently testable.

---

## Phase 4: User Story 2 — Create Account (Priority: P2)

**Goal**: Create Account screen fully implemented with all 7 input fields, gender toggle, form validation, and a passing widget test.

**Independent Test**: Navigate to `/login/create-account` — full form renders with all fields. Submit empty form and confirm validation errors appear. Select a gender and confirm it appears visually active. Tap "Already have an account? Sign In" and confirm navigation to Login.

- [X] T007 [P] [US2] Create `GenderToggle` stateless widget in `lib/features/auth/presentation/widgets/gender_toggle.dart` — constructor params: `Gender? selected`, `ValueChanged<Gender> onSelected`; renders `Row` with Male `OutlinedButton` (`150.w` × `54.h`, `8.r` border, `AppColors.mainDarkBlueColor` border color, filled dark-navy background when `selected == Gender.male`), a "Or" `Text` label, and Female `OutlinedButton` (same sizing, filled when `selected == Gender.female`)
- [X] T008 [US2] Implement `CreateAccountScreen` full UI replacing the current stub in `lib/features/auth/presentation/screens/create_account_screen.dart` — `StatefulWidget` with `Gender? _selectedGender` local state; card layout (`maxWidth: 597.w`, `borderRadius: 30.r`, shadow) containing `AuthCardHeader`, then in `SingleChildScrollView`: title "Create Account" (`TextStyles.changa35DarkBlueBold`, centered), Full Name `AppTextFormField` (person icon suffix, `AuthCubit.fullNameController`), Email `AppTextFormField` (email icon suffix, `AuthCubit.createEmailController`), Phone `AppTextFormField` (`keyboardType: TextInputType.phone`, phone icon suffix, `AuthCubit.phoneController`), License Number `AppTextFormField` (`AuthCubit.licenseNumberController`), "What's Your Gender?" label (`TextStyles.cairo18DarkBlueBold`, right-aligned), `GenderToggle(selected: _selectedGender, onSelected: (g) => setState(() => _selectedGender = g))`, `PasswordFormFields(passwordController: AuthCubit.createPasswordController, confirmPasswordController: AuthCubit.createConfirmPasswordController)`, "Create Account" `AppTextButton` (`TextStyles.changa25WhiteBold`, full width, `60.h`), "Already have an account? Sign In" `RichText` link (`context.go(LoginScreen.routePath)`), "Forgot your password? Reset password" `RichText` link; `BlocConsumer` listens for `createAccountSuccess` → `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.createAccount)` and `createAccountError` → show `SnackBar`
- [X] T009 [US2] Write happy-path widget test for `CreateAccountScreen` in `test/features/auth/presentation/screens/create_account_screen_test.dart` — pump `CreateAccountScreen` wrapped in `BlocProvider<AuthCubit>` + `ScreenUtilInit` + `EasyLocalization`, assert Full Name / Email / Phone / License Number `AppTextFormField`s render, `GenderToggle` widget renders, Create Account `AppTextButton` renders, and "Already have an account? Sign In" text is visible

**Checkpoint**: User Stories 1 AND 2 independently functional and test-validated.

---

## Phase 5: User Story 3 — Password Reset Flow (Priority: P3)

**Goal**: All three password-reset screens (Reset Password → OTP Verification → New Password) fully implemented with correct navigation wiring and widget tests.

**Independent Test**: From Login tap "Forgot your password?" → Reset Password screen appears. Enter phone number and tap "Reset password" → OTP Verification screen appears with `OtpOrigin.resetPassword`. Enter code and tap "Continue" → New Password screen appears. Enter matching passwords and tap "Reset password" → navigates to Login. Each screen independently verifiable via direct route navigation.

- [X] T010 [P] [US3] Implement `ResetPasswordScreen` full UI replacing current stub in `lib/features/auth/presentation/screens/reset_password_screen.dart` — card layout with `AuthCardHeader`, title "Reset password" (`TextStyles.changa35DarkBlueBold`, centered), subtitle (`TextStyles.cairo16GreyBlueRegular`, centered, `cairo16GreyBlueRegular`), phone number `AppTextFormField` (`keyboardType: TextInputType.phone`, `AuthCubit.resetEmailController`, form key `AuthCubit.resetPasswordFormKey`), "Reset password" `AppTextButton` (`TextStyles.changa25WhiteBold`), "Already have an account? Sign In" `RichText` link; `BlocConsumer` on `resetPasswordSuccess` → `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.resetPassword)`, on `resetPasswordError` → show `SnackBar`
- [X] T011 [P] [US3] Implement `OtpVerificationScreen` full UI replacing current stub in `lib/features/auth/presentation/screens/otp_verification_screen.dart` — accepts `OtpOrigin origin` constructor param (passed by router via `state.extra`); add `static const routePath = '/login/otp-verification'`; card layout with `AuthCardHeader`, title "Verification" (`TextStyles.changa35DarkBlueBold`, centered), subtitle "We have sent a code to your Phone" (`TextStyles.cairo16GreyBlueRegular`, centered), OTP `AppTextFormField` (`keyboardType: TextInputType.number`, placeholder key `please_enter_code`, `AuthCubit.otpController`, form key `AuthCubit.otpFormKey`), "Continue" `AppTextButton` (`TextStyles.changa25WhiteBold`), "Didn't receive your code? Resend code" `RichText` link; `BlocConsumer` on `otpVerificationSuccess`: if `origin == OtpOrigin.createAccount` show Lottie success dialog then `context.go(LoginScreen.routePath)`, else `context.push(NewPasswordScreen.routePath)`; on `otpVerificationError` → show `SnackBar`
- [X] T012 [US3] Implement `NewPasswordScreen` full UI replacing current stub in `lib/features/auth/presentation/screens/new_password_screen.dart` — card layout with `AuthCardHeader`, title "Reset password" (`TextStyles.changa35DarkBlueBold`, centered), subtitle (`TextStyles.cairo16GreyBlueRegular`, centered), `PasswordFormFields(passwordController: AuthCubit.newPasswordController, confirmPasswordController: AuthCubit.newConfirmPasswordController)` (reuses T005 widget), "Reset password" `AppTextButton` (`TextStyles.changa25WhiteBold`), form key `AuthCubit.newPasswordFormKey`; `BlocConsumer` on `newPasswordSuccess` → `context.go(LoginScreen.routePath)`, on `newPasswordError` → show `SnackBar`
- [X] T013 [P] [US3] Write happy-path widget test for `ResetPasswordScreen` in `test/features/auth/presentation/screens/reset_password_screen_test.dart` — pump `ResetPasswordScreen` wrapped in `BlocProvider<AuthCubit>` + `ScreenUtilInit` + `EasyLocalization`, assert phone `AppTextFormField` renders, "Reset password" `AppTextButton` renders, and "Already have an account? Sign In" text is visible
- [X] T014 [P] [US3] Write happy-path widget test for `OtpVerificationScreen` in `test/features/auth/presentation/screens/otp_verification_screen_test.dart` — pump `OtpVerificationScreen(origin: OtpOrigin.resetPassword)` wrapped in `BlocProvider<AuthCubit>` + `ScreenUtilInit` + `EasyLocalization`, assert OTP `AppTextFormField` renders, "Continue" `AppTextButton` renders, and "Resend code" text is visible
- [X] T015 [P] [US3] Write happy-path widget test for `NewPasswordScreen` in `test/features/auth/presentation/screens/new_password_screen_test.dart` — pump `NewPasswordScreen` wrapped in `BlocProvider<AuthCubit>` + `ScreenUtilInit` + `EasyLocalization`, assert two `AppTextFormField`s (password + confirm password) render and "Reset password" `AppTextButton` renders

**Checkpoint**: All three user stories independently functional — full auth flow complete.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: RTL verification and end-to-end validation across all auth screens.

- [X] T016 Verify all 5 auth screens render without layout overflow in Arabic (RTL) mode — toggle language in running app, confirm all `easy_localization` keys in `ar.json` resolve, and confirm no LTR-only layout breaks (reversed Row children, correct `TextAlign`) across `login_screen.dart`, `create_account_screen.dart`, `reset_password_screen.dart`, `otp_verification_screen.dart`, `new_password_screen.dart`
- [X] T017 Run end-to-end quickstart.md validation — manually walk all three flows (Login, Create Account, Password Reset) confirming routing uses `ScreenClass.routePath` constants per `contracts/navigation.md`, form validation blocks empty-field submission, BlocConsumer state transitions display errors via SnackBar, and `context.go`/`context.push` calls match the navigation rules in `specs/001-auth-ui/contracts/navigation.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — **BLOCKS all user story screens**
  - T003 can run in parallel with T002 (different files — `en.json`/`ar.json` vs `app_text_styles.dart`)
  - T004 depends on T002 (references `TextStyles.changa35DarkBlueBold`)
  - T005 can run in parallel with T004 (different file, no TextStyle dependency)
- **Phase 3 (US1)**: Depends on Phase 2 — T006 only; no screen changes needed
- **Phase 4 (US2)**: Depends on Phase 2 (T004 + T005) — T007 and T008 use `AuthCardHeader` and `PasswordFormFields`
  - T007 can run in parallel with Phase 3 (different file)
  - T008 depends on T007 (uses `GenderToggle`)
  - T009 depends on T008
- **Phase 5 (US3)**: Depends on Phase 2 (T005 `PasswordFormFields` needed by T012)
  - T010 and T011 can run fully in parallel (different files, no cross-dependencies)
  - T012 depends on T005 from Phase 2 (uses `PasswordFormFields`)
  - T013/T014/T015 each depend on T010/T011/T012 respectively; can run in parallel with each other
- **Phase 6 (Polish)**: Depends on Phases 3–5 completion

### User Story Cross-Dependencies

- **US1**: Depends only on Phase 2 — no US2/US3 dependencies
- **US2**: Depends only on Phase 2 — no US1/US3 dependencies
- **US3**: Depends on Phase 2 (T005) — no US1/US2 dependencies

---

## Parallel Execution Examples

### Phase 2 (Foundational)

```
Batch 1 (parallel):
  T002 — Add changa TextStyles to lib/core/themes/app_text_styles.dart
  T003 — Add localization keys to assets/langs/en.json + assets/langs/ar.json

Batch 2 (after T002, parallel):
  T004 — Create AuthCardHeader in lib/features/auth/presentation/widgets/auth_card_header.dart
  T005 — Create PasswordFormFields in lib/features/auth/presentation/widgets/password_form_fields.dart
```

### Phase 4 (User Story 2)

```
Batch 1: T007 — Create GenderToggle widget
Batch 2: T008 — Implement CreateAccountScreen (depends on T007)
Batch 3: T009 — Widget test for CreateAccountScreen
```

### Phase 5 (User Story 3)

```
Batch 1 (parallel):
  T010 — Implement ResetPasswordScreen
  T011 — Implement OtpVerificationScreen

Batch 2: T012 — Implement NewPasswordScreen (depends on T005 from Phase 2)

Batch 3 (parallel):
  T013 — Widget test for ResetPasswordScreen
  T014 — Widget test for OtpVerificationScreen
  T015 — Widget test for NewPasswordScreen
```

---

## Implementation Strategy

### MVP First (User Story 1 — Login Verified)

1. Complete Phase 1 (T001)
2. Complete Phase 2 (T002 → T003+T004 → T005)
3. Complete Phase 3 (T006)
4. **STOP and VALIDATE**: `flutter test test/features/auth/presentation/screens/login_screen_test.dart`
5. Login flow is verified — demo-ready

### Incremental Delivery

1. Setup + Foundational → shared infrastructure ready
2. US1 (T006) → Login verified ✅ (screen was pre-built)
3. US2 (T007 → T008 → T009) → Create Account live ✅
4. US3 (T010+T011 → T012 → T013+T014+T015) → Full password reset flow live ✅
5. Polish (T016 → T017) → RTL verified, all flows end-to-end validated ✅

### Parallel Team Strategy

After Phase 2 completes, two developers can work simultaneously:
- **Developer A**: Phase 4 US2 (T007 → T008 → T009)
- **Developer B**: Phase 5 US3 (T010+T011 → T012 → T013+T014+T015)

---

## Notes

- [P] tasks = different files, no dependencies on incomplete work in the same phase
- [Story] label maps each task to a specific user story for traceability
- `LoginScreen` is already complete — US1 only requires the §IV widget test (T006)
- `PasswordFormFields` (T005, Phase 2) is foundational because it is shared by both `CreateAccountScreen` (US2) and `NewPasswordScreen` (US3)
- No new Cubit or state changes needed — `auth_cubit.dart` and `auth_state.dart` are already fully stubbed per plan.md
- All dimensions must use `flutter_screenutil` (`.w`, `.h`, `.sp`, `.r`) — no hard-coded pixels
- All colors via `AppColors.xxx`, all text styles via `TextStyles.xxx`, all strings via `easy_localization` keys
- Navigation calls must use `ScreenClass.routePath` constants as defined in `specs/001-auth-ui/contracts/navigation.md`
