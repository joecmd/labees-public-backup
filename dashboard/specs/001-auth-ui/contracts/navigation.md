# Navigation Contract: Auth Screens

**Feature**: 001-auth-ui | **Date**: 2026-04-01

All routes are registered in `lib/core/routing/app_router.dart` under a `ShellRoute` that provides a shared `AuthCubit` instance.

## Route Table

| Screen | routePath constant | Value | Navigator call |
|--------|--------------------|-------|----------------|
| LoginScreen | `LoginScreen.routePath` | `/login` | `context.go(LoginScreen.routePath)` |
| CreateAccountScreen | `CreateAccountScreen.routePath` | `/login/create-account` | `context.go(CreateAccountScreen.routePath)` |
| ResetPasswordScreen | `ResetPasswordScreen.routePath` | `/login/reset-password` | `context.push(ResetPasswordScreen.routePath)` |
| OtpVerificationScreen | `OtpVerificationScreen.routePath` | `/login/otp-verification` | `context.push(OtpVerificationScreen.routePath, extra: OtpOrigin.xxx)` |
| NewPasswordScreen | `NewPasswordScreen.routePath` | `/login/new-password` | `context.push(NewPasswordScreen.routePath)` |

## Navigation Rules

1. **Login ↔ Create Account**: `go()` — replaces stack (no back button expected).
2. **Login → Reset Password**: `push()` — back button returns to Login.
3. **Reset Password → OTP Verification**: `push(extra: OtpOrigin.resetPassword)` — back button returns to Reset Password.
4. **Create Account → OTP Verification**: `push(extra: OtpOrigin.createAccount)` — back button returns to Create Account.
5. **OTP (resetPassword) → New Password**: `push()` — back button returns to OTP screen.
6. **OTP (createAccount) success**: Show Lottie success dialog (`material_dialogs`) → `go(LoginScreen.routePath)` on dismiss.
7. **New Password success**: `go(LoginScreen.routePath)` — clears the password-reset back stack.

## OtpVerificationScreen Extra Parameter

The `OtpVerificationScreen` requires an `OtpOrigin` value passed via `GoRouter.extra`:

```dart
// In app_router.dart (already wired):
GoRoute(
  path: OtpVerificationScreen.routePath,
  builder: (context, state) {
    final origin = state.extra as OtpOrigin;
    return OtpVerificationScreen(origin: origin);
  },
),
```

Navigation call site:
```dart
context.push(
  OtpVerificationScreen.routePath,
  extra: OtpOrigin.resetPassword, // or OtpOrigin.createAccount
);
```

## Back-Stack Behaviour

- Pressing the browser back button from Reset Password → returns to Login.
- Pressing the browser back button from OTP Verification → returns to the originating screen.
- Pressing the browser back button from New Password → returns to OTP Verification.
- Create Account ↔ Login use `go()` so the back button does NOT go to Login from Create Account (and vice versa) — they replace each other in the stack.
