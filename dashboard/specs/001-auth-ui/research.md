# Research: Auth Screens UI

**Feature**: 001-auth-ui | **Date**: 2026-04-01

## 1. Existing Screen Status

| Screen | File | Status |
|--------|------|--------|
| Login | `lib/features/auth/presentation/screens/login_screen.dart` | ✅ Fully implemented — matches Figma |
| Create Account | `lib/features/auth/presentation/screens/create_account_screen.dart` | 🔧 Stub only (`Text('Create Account Screen')`) |
| Reset Password | `lib/features/auth/presentation/screens/reset_password_screen.dart` | 🔧 Stub only |
| OTP Verification | `lib/features/auth/presentation/screens/otp_verification_screen.dart` | 🔧 Stub only |
| New Password | `lib/features/auth/presentation/screens/new_password_screen.dart` | 🔧 Stub only |

**Decision**: Implement stubs 2–5 using the Login screen as the reference pattern.  
**Rationale**: The Login screen demonstrates the exact card layout, header pattern, spacing system, and state management approach. Following it ensures consistency.

---

## 2. Shared Card Layout Pattern

**Decision**: Extract `AuthCardHeader` widget shared by all screens.  
**Rationale**: All 5 Figma screens share an identical header: logo (left) + language toggle button (right) + horizontal divider. LoginScreen currently inlines this. Extracting it to `auth_card_header.dart` satisfies §VIII decomposition Rule 1 (self-contained section), reduces duplication, and makes language-switching a single change point.  
**Alternatives considered**: Keeping it inline per screen (rejected — duplicates ~20 lines across 5 screens).

Card container pattern (from LoginScreen):
```dart
Container(
  constraints: BoxConstraints(maxWidth: 597.w),
  margin: EdgeInsets.symmetric(vertical: 40.h),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(30.r),
    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 10, offset: Offset(0, 4))],
  ),
  child: Column(mainAxisSize: MainAxisSize.min, ...),
)
```

---

## 3. Missing TextStyles

**Decision**: Add `changa35DarkBlueBold` and `changa25WhiteBold` to `app_text_styles.dart`.  
**Rationale**: Screen titles (35sp Changa Bold dark blue) and primary button labels (25sp Changa Bold white) are used across all auth screens but are currently inlined in LoginScreen, violating §III ("One-off inline styles are forbidden"). They must be added to `TextStyles` first.  
**Alternatives considered**: Leave inline (rejected — constitution violation).

New entries to add:
```dart
static TextStyle changa35DarkBlueBold = TextStyle(
  fontFamily: FontFamilyHelper.changa,
  fontSize: 35.sp,
  fontWeight: FontWeightHelper.bold,
  color: AppColors.mainDarkBlueColor,
);

static TextStyle changa25WhiteBold = TextStyle(
  fontFamily: FontFamilyHelper.changa,
  fontSize: 25.sp,
  fontWeight: FontWeightHelper.bold,
  color: AppColors.whiteColor,
);
```

---

## 4. OTP Input Widget

**Decision**: Use `pinput` package for OTP verification screen.  
**Rationale**: `pinput` ^6.0.1 is already in `pubspec.yaml`. Figma shows a single text input for the code, but pinput provides a better UX with per-digit boxes. Since the Figma shows a plain input field with placeholder "please enter the code", we use `AppTextFormField` to match Figma precisely.  
**Alternatives considered**: `pinput` with 6 boxes (rejected — Figma shows a single input, not split boxes; use AppTextFormField to stay faithful to design).

---

## 5. Phone Number Input

**Decision**: Use `intl_phone_field` for the Reset Password phone number field.  
**Rationale**: `intl_phone_field` ^3.2.0 is in `pubspec.yaml`. The Reset Password Figma screen shows a phone number input. Using `intl_phone_field` provides country code picker + validation out of the box.  
**Alternatives considered**: Plain `AppTextFormField` with `TextInputType.phone` (acceptable fallback if intl_phone_field styling can't match Figma; use it if the phone field in Figma doesn't show a country code picker).  
**Note**: The Figma "Reset Password" screen (3001:11480) shows a plain text field labelled "Phone number" with no country picker visible. Use `AppTextFormField` with `keyboardType: TextInputType.phone` to match Figma exactly.

---

## 6. Gender Toggle

**Decision**: Custom `GenderToggle` widget with `StatefulWidget` local state.  
**Rationale**: Figma shows two bordered buttons (Male / Female) side-by-side with "Or" between them. Only one can be active at a time. The selected state needs visual distinction. The `Gender` enum already exists in `constants.dart`. `GenderToggle` takes a `Gender? selectedGender` and `ValueChanged<Gender>` callback; the selected value is stored in `AuthCubit` via a field, not in Cubit state (§VII-3 — simple local UI state).  
**Alternatives considered**: `ToggleButtons` widget (rejected — hard to style to match Figma); `ChoiceChip` (rejected — wrong visual shape).

---

## 7. Password Visibility Toggling

**Decision**: Each screen's password field group manages `_obscureXxx` booleans locally via `StatefulWidget`/`setState`.  
**Rationale**: Constitution §VII-3 mandates that simple local UI state (password visibility) must NOT cross widget boundaries or enter the Cubit. `LoginFormFields` already follows this pattern. `CreateAccountFormFields` and `NewPasswordFormFields` will follow the same pattern.

---

## 8. Navigation Flow

All routes are already registered in `AppRouter` (GoRouter ShellRoute). Navigation contracts:
- Login → Create Account: `context.go(CreateAccountScreen.routePath)`
- Login ← Create Account: `context.go(LoginScreen.routePath)` 
- Login → Reset Password: `context.push(ResetPasswordScreen.routePath)`
- Reset Password → OTP: `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.resetPassword)`
- Create Account → OTP: `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.createAccount)`
- OTP (resetPassword) → New Password: `context.push(NewPasswordScreen.routePath)`
- OTP (createAccount) → success dialog → Login: `context.go(LoginScreen.routePath)`
- New Password → Login: `context.go(LoginScreen.routePath)`

---

## 9. Responsive Strategy

**Decision**: Centered card with `maxWidth: 597.w` inside `SingleChildScrollView` + `Center`.  
**Rationale**: All Figma screens show a fixed-width card (597px) centered on a light grey background. On narrow viewports the card fills the width; on wide viewports it is constrained to 597dp. This matches the LoginScreen implementation exactly.  
**Alternatives considered**: `LayoutBuilder` breakpoints (not needed — card + scroll is sufficient for auth screens).

---

## 10. Localization

**Decision**: All user-facing strings must use `easy_localization` keys.  
**Rationale**: Constitution §III mandates RTL/LTR support and `easy_localization` for every user-facing string. Arabic locale data is in `assets/langs/ar.json`.  
**Action required**: Add new localization keys for all new screens to both `assets/langs/en.json` and `assets/langs/ar.json` before or during implementation.

**Keys needed** (new screens only — Login already done):
- `create_account_title`, `full_name`, `email`, `phone`, `license_number`, `what_is_your_gender`, `male`, `female`, `password`, `confirm_password`, `create_account_button`, `already_have_account`, `sign_in`
- `reset_password_title`, `reset_password_subtitle`, `phone_number`, `reset_password_button`
- `verification_title`, `verification_subtitle`, `please_enter_code`, `continue_button`, `didnt_receive_code`, `resend_code`
- `new_password_title`, `new_password_subtitle`, `new_password_button`
- `forgot_your_password`, `reset_password_link`
