# Quickstart: Auth Screens UI Implementation

**Feature**: 001-auth-ui | **Date**: 2026-04-01

## Prerequisites

- Flutter SDK ≥ 3.8 with Dart ≥ 3.8
- Branch `001-auth-ui` checked out
- `flutter pub get` run successfully

## Implementation Order

Follow this order — later steps depend on earlier ones:

### Step 1: Add missing TextStyles (required by all screens)

File: `lib/core/themes/app_text_styles.dart`

Add these two entries to the `TextStyles` class (after the existing `tajawal30DarkBlueBold`):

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

### Step 2: Create AuthCardHeader widget

File: `lib/features/auth/presentation/widgets/auth_card_header.dart`

Shared header used by all auth screens. Displays:
- Labees SVG logo (left)
- Language toggle button (right): dark navy background, "English" text, 8r border radius, 34h × 91w

```dart
// Displays logo left + language toggle right + divider below
class AuthCardHeader extends StatelessWidget {
  // No constructor params needed for now — language toggle is static "English"
  // Will accept a callback when localization is wired (future task)
}
```

**Reference**: See the header section in `login_screen.dart` lines 104–145.

### Step 3: Create GenderToggle widget

File: `lib/features/auth/presentation/widgets/gender_toggle.dart`

```dart
class GenderToggle extends StatelessWidget {
  const GenderToggle({
    super.key,
    required this.selected,       // null = nothing selected
    required this.onSelected,     // ValueChanged<Gender>
  });
  final Gender? selected;
  final ValueChanged<Gender> onSelected;
}
```

Figma layout: `[Male button] [Or text] [Female button]`  
Each button: 150w × 54h, 8r border, `AppColors.mainDarkBlueColor` border, selected state = filled dark navy background.

### Step 4: Create PasswordFormFields widget

File: `lib/features/auth/presentation/widgets/password_form_fields.dart`

Reusable widget for Password + Confirm Password pair. Used in both `CreateAccountScreen` and `NewPasswordScreen`.

```dart
class PasswordFormFields extends StatefulWidget {
  const PasswordFormFields({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    this.showConfirmPassword = true,
  });
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool showConfirmPassword;
}
```

Password visibility state (`_obscurePassword`, `_obscureConfirm`) owned here via `setState` (§VII-3).

### Step 5: Implement CreateAccountScreen

File: `lib/features/auth/presentation/screens/create_account_screen.dart`

**Figma reference**: Node 3001:11527 (Create Account)

Key layout (top to bottom in card body):
1. Title: "Create Account" (changa35DarkBlueBold, centered)
2. Full Name field (AppTextFormField, person icon suffix)
3. Email field (AppTextFormField, email icon suffix)
4. Phone field (AppTextFormField, phone icon suffix, `keyboardType: TextInputType.phone`)
5. License Number field (AppTextFormField, no icon)
6. "What's Your Gender?" label (Cairo Bold, 25sp, right-aligned)
7. GenderToggle widget
8. PasswordFormFields widget (password + confirm password)
9. "Create Account" button (AppTextButton, changa25WhiteBold, full width, 60h)
10. "Already have an account? Sign In" link (RichText, similar to CreateAccountText pattern)
11. "Forgot your password? Reset password" link

**BlocConsumer listenWhen**: `createAccountSuccess`, `createAccountError`  
**On success**: `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.createAccount)`

### Step 6: Implement ResetPasswordScreen

File: `lib/features/auth/presentation/screens/reset_password_screen.dart`

**Figma reference**: Node 3001:11480 (New Password / Reset Password — phone entry step)

Key layout:
1. Title: "Reset password" (changa35DarkBlueBold, centered)
2. Subtitle: "Please enter a new password below to restore access to your account." (Cairo Medium 16sp, greyBlueColor, centered)
3. Phone number field (AppTextFormField, `keyboardType: TextInputType.phone`)
4. "Reset password" button (AppTextButton, changa25WhiteBold)
5. "Already have an account? Sign In" link

**BlocConsumer listenWhen**: `resetPasswordSuccess`, `resetPasswordError`  
**On success**: `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.resetPassword)`

### Step 7: Implement OtpVerificationScreen

File: `lib/features/auth/presentation/screens/otp_verification_screen.dart`

**Figma reference**: Node 3001:11502 (Verification)

Key layout:
1. Title: "Verification" (changa35DarkBlueBold, centered)
2. Subtitle: "We have sent a code to your Phone" (Cairo Medium 16sp, greyBlueColor, centered)
3. OTP code input (AppTextFormField, `keyboardType: TextInputType.number`, placeholder "please enter the code")
4. "Continue" button (AppTextButton, changa25WhiteBold)
5. "Didn't receive your code? Resend code" link (RichText)

**BlocConsumer listenWhen**: `otpVerificationSuccess`, `otpVerificationError`  
**On success**:
- `OtpOrigin.createAccount` → show Lottie success dialog → `context.go(LoginScreen.routePath)`
- `OtpOrigin.resetPassword` → `context.push(NewPasswordScreen.routePath)`

### Step 8: Implement NewPasswordScreen

File: `lib/features/auth/presentation/screens/new_password_screen.dart`

**Figma reference**: Node 3001:11446 (Reset password — new password entry step)

Key layout:
1. Title: "Reset password" (changa35DarkBlueBold, centered)
2. Subtitle: "Please enter your email address to search for your account" (Cairo Medium 16sp, greyBlueColor, centered)
3. PasswordFormFields widget (password + confirm password)
4. "Reset password" button (AppTextButton, changa25WhiteBold)

**BlocConsumer listenWhen**: `newPasswordSuccess`, `newPasswordError`  
**On success**: `context.go(LoginScreen.routePath)`

### Step 9: Add localization keys

Files: `assets/langs/en.json`, `assets/langs/ar.json`

Add all new string keys identified in `research.md §10`.

### Step 10: Write widget tests

Per §IV, each screen needs at least one happy-path widget test.  
Test files in `test/features/auth/presentation/screens/`.

## Design Reference

| Screen | Figma Node ID | URL |
|--------|---------------|-----|
| Login | 3001:11419 | Already implemented |
| Create Account | 3001:11527 | [Figma](https://www.figma.com/design/BfhRbA8IXjO6NqB6hc7xSN/labees--Copy-?node-id=3001-11527) |
| Reset Password | 3001:11480 | [Figma](https://www.figma.com/design/BfhRbA8IXjO6NqB6hc7xSN/labees--Copy-?node-id=3001-11480) |
| Verification | 3001:11502 | [Figma](https://www.figma.com/design/BfhRbA8IXjO6NqB6hc7xSN/labees--Copy-?node-id=3001-11502) |
| New Password | 3001:11446 | [Figma](https://www.figma.com/design/BfhRbA8IXjO6NqB6hc7xSN/labees--Copy-?node-id=3001-11446) |

## Design Tokens Reference

| Token | Value | AppColors/TextStyles constant |
|-------|-------|-------------------------------|
| Primary (dark navy) | #263141 | `AppColors.mainDarkBlueColor` |
| Secondary (blue-grey) | #597298 | `AppColors.greyBlueColor` |
| Background | #f5f7fa | `AppColors.whiteColor` |
| Screen title font | Changa Bold 35sp dark navy | `TextStyles.changa35DarkBlueBold` (ADD) |
| Button label font | Changa Bold 25sp white | `TextStyles.changa25WhiteBold` (ADD) |
| Input label/hint font | Cairo Bold 18sp dark navy | `TextStyles.cairo18DarkBlueBold` |
| Subtitle/secondary font | Cairo Medium 16sp greyBlue | `TextStyles.cairo16GreyBlueRegular` |
| Link text | Cairo SemiBold 16sp greyBlue | `TextStyles.cairo16GreyBlueRegular` |
| Card border radius | 30r | — |
| Input border radius | 8r | — |
| Input height | 60h | — |
| Card max width | 597w | — |
| Card horizontal padding | 49w | — |
