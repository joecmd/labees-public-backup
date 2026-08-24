# Data Model: Auth Screens UI

**Feature**: 001-auth-ui | **Date**: 2026-04-01

> This feature is **UI-only** in this phase. No new data models or API contracts are introduced. The domain layer is intentionally omitted (see AuthCubit comment: `// Domain layer omitted: pure pass-through`). The entities below describe the logical data shapes that flow through the UI.

---

## Entities

### 1. LoginCredentials (UI form data — not persisted)

| Field | Type | Validation |
|-------|------|-----------|
| `email` | `String` | Required; must match email regex (`AppRegex.isEmailValid`) |
| `password` | `String` | Required; non-empty |

**Controller**: `AuthCubit.emailController`, `AuthCubit.loginPasswordController`  
**Form key**: `AuthCubit.loginFormKey`

---

### 2. CreateAccountData (UI form data — not persisted in this phase)

| Field | Type | Validation |
|-------|------|-----------|
| `fullName` | `String` | Required; non-empty |
| `email` | `String` | Required; must match email regex |
| `phone` | `String` | Required; non-empty; numeric |
| `licenseNumber` | `String` | Required; non-empty |
| `gender` | `Gender` | Required; must be `Gender.male` or `Gender.female` (enum in `constants.dart`) |
| `password` | `String` | Required; min 8 characters |
| `confirmPassword` | `String` | Required; must equal `password` |

**Controllers**: `AuthCubit.fullNameController`, `AuthCubit.createEmailController`, `AuthCubit.phoneController`, `AuthCubit.licenseNumberController`, `AuthCubit.createPasswordController`, `AuthCubit.createConfirmPasswordController`  
**Form key**: `AuthCubit.createAccountFormKey`  
**Gender field**: Managed as a local `Gender?` variable in `CreateAccountScreen` (§VII-3 — not Cubit state).

---

### 3. ResetPasswordRequest (UI form data)

| Field | Type | Validation |
|-------|------|-----------|
| `phone` | `String` | Required; non-empty; numeric |

**Controller**: `AuthCubit.resetEmailController` (repurposed for phone — see note)  
**Note**: The existing controller is named `resetEmailController` but the Figma Reset Password screen collects a phone number. The controller is already allocated; its name reflects the original spec intention and can be renamed in a future cleanup task.  
**Form key**: `AuthCubit.resetPasswordFormKey`

---

### 4. OtpVerificationData (UI form data)

| Field | Type | Validation |
|-------|------|-----------|
| `code` | `String` | Required; non-empty |
| `origin` | `OtpOrigin` | Required; passed via `GoRouter` `extra` parameter |

**Controller**: `AuthCubit.otpController`  
**Origin enum**: `OtpOrigin.createAccount` or `OtpOrigin.resetPassword` (in `constants.dart`)

---

### 5. NewPasswordData (UI form data)

| Field | Type | Validation |
|-------|------|-----------|
| `newPassword` | `String` | Required; min 8 characters |
| `confirmPassword` | `String` | Required; must equal `newPassword` |

**Controllers**: `AuthCubit.newPasswordController`, `AuthCubit.newConfirmPasswordController`  
**Form key**: `AuthCubit.newPasswordFormKey`

---

## State Transitions

All auth states are declared in `auth_state.dart` as a `@freezed` sealed union:

```
AuthState.initial
  │
  ├─[login]──→ loginLoading ──→ loginSuccess(UserRole) ──→ [navigate to dashboard]
  │                          └─→ loginError(message)
  │
  ├─[createAccount]──→ createAccountLoading ──→ createAccountSuccess ──→ [push OTP, origin=createAccount]
  │                                          └─→ createAccountError(message)
  │
  ├─[resetPassword]──→ resetPasswordLoading ──→ resetPasswordSuccess ──→ [push OTP, origin=resetPassword]
  │                                          └─→ resetPasswordError(message)
  │
  ├─[otpVerification]──→ otpVerificationLoading ──→ otpVerificationSuccess(OtpOrigin)
  │                                              │     ├─ createAccount → show success dialog → go Login
  │                                              │     └─ resetPassword → push NewPassword
  │                                              └─→ otpVerificationError(message)
  │
  └─[newPassword]──→ newPasswordLoading ──→ newPasswordSuccess ──→ [go Login]
                                         └─→ newPasswordError(message)
```

---

## Existing Enums (no changes needed)

| Enum | Location | Values |
|------|----------|--------|
| `UserRole` | `constants.dart` | `admin`, `brandOwner`, `member` |
| `Gender` | `constants.dart` | `male`, `female` |
| `OtpOrigin` | `constants.dart` | `createAccount`, `resetPassword` |
| `OrderStatus` | `constants.dart` | `pending`, `preparing`, `outForDelivery`, `delivered`, `cancelled` |
