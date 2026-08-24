# Feature Specification: Auth Screens UI

**Feature Branch**: `001-auth-ui`  
**Created**: 2026-04-01  
**Status**: Draft  
**Input**: User description: "I want to create the auth screens from the figma links provided. The design should be responsive and follow the figma design."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Vendor Login (Priority: P1)

A vendor visits the dashboard and sees the Login screen. They enter their registered email and password, then click "Login" to access their account. If credentials are incorrect, they see a clear error message. If they succeed, they are directed to their dashboard.

**Why this priority**: Login is the gateway to all other features. Without it, no other screen is reachable. It is the most frequently used auth screen.

**Independent Test**: Open the app without an active session — the Login screen appears. Enter valid credentials and confirm the user is redirected to their dashboard. Enter invalid credentials and confirm an error is shown.

**Acceptance Scenarios**:

1. **Given** a user on the Login screen, **When** they enter a valid email and password and tap Login, **Then** they are redirected to their role-appropriate dashboard
2. **Given** a user on the Login screen, **When** they enter an invalid email or password, **Then** an inline error message is displayed and the user remains on the Login screen
3. **Given** a user on the Login screen, **When** they tap "Create an account", **Then** they are taken to the Create Account screen
4. **Given** a user on the Login screen, **When** they tap "Forgot your password?", **Then** they are taken to the Reset Password screen
5. **Given** a user on the Login screen, **When** they tap the language toggle ("English"), **Then** the interface language switches accordingly

---

### User Story 2 - Create Account (Priority: P2)

A new user wants to register. They fill in their Full Name, Email, Phone, License Number, select their gender (Male or Female), and enter a Password plus Confirm Password. They tap "Create Account" to submit the form.

**Why this priority**: New user onboarding is essential for growth. Without registration, the platform cannot expand its user base.

**Independent Test**: Navigate to the Create Account screen, fill all fields with valid data, tap "Create Account", and confirm the user is either redirected or shown a success confirmation. Attempt to submit with empty required fields and confirm validation errors appear.

**Acceptance Scenarios**:

1. **Given** a new user on the Create Account screen, **When** they fill all required fields correctly and tap "Create Account", **Then** their account is created and they are progressed to the next step (e.g., verification or dashboard)
2. **Given** a user on the Create Account screen, **When** they leave a required field empty and tap "Create Account", **Then** validation errors are shown next to the relevant fields
3. **Given** a user on the Create Account screen, **When** Password and Confirm Password do not match, **Then** an error is shown before the form can be submitted
4. **Given** a user on the Create Account screen, **When** they tap "Already have an account? Sign In", **Then** they are taken to the Login screen
5. **Given** a user on the Create Account screen, **When** they select a gender (Male or Female), **Then** the selected button is visually distinguished from the unselected one

---

### User Story 3 - Password Reset Flow (Priority: P3)

A user who has forgotten their password can initiate a reset by entering their phone number. They then receive a verification code, enter it, and finally set a new password.

**Why this priority**: Password recovery is critical for user retention. It unblocks locked-out users and is legally expected for user accounts. It follows after login and registration in urgency.

**Independent Test**: From Login, tap "Forgot your password?" — the Reset Password screen appears. Enter a phone number and tap "Reset password" — the Verification screen appears. Enter the code and tap "Continue" — the New Password screen appears. Enter and confirm a new password, tap "Reset password" — success state is reached.

**Acceptance Scenarios**:

1. **Given** a user on the Reset Password screen, **When** they enter a valid phone number and tap "Reset password", **Then** they are taken to the Verification screen and a code is sent to their phone
2. **Given** a user on the Reset Password screen, **When** they enter an invalid or unregistered phone number, **Then** an error message is displayed
3. **Given** a user on the Verification screen, **When** they enter the correct code and tap "Continue", **Then** they are taken to the New Password screen
4. **Given** a user on the Verification screen, **When** they tap "Resend code", **Then** a new code is sent and a confirmation is shown
5. **Given** a user on the New Password screen, **When** they enter matching passwords and tap "Reset password", **Then** their password is updated and they are redirected to the Login screen
6. **Given** a user on the New Password screen, **When** Password and Confirm Password do not match, **Then** an error is shown and the form is not submitted

---

### Edge Cases

- What happens when the user submits a login form with an empty email or password field?
- What happens when the network is unavailable during any auth action (login, register, reset)?
- What happens when the user enters an OTP code that has expired?
- What happens when the user taps "Resend code" multiple times in quick succession?
- How does the screen layout adapt on very small screens vs. large desktop viewports?
- What happens when the user navigates back from the Verification screen — does it cancel the reset flow?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The Login screen MUST display fields for email and password, a "Login" button, a "Forgot your password?" link, and a "Create an account" link
- **FR-002**: The Create Account screen MUST display fields for Full Name, Email, Phone, License Number, gender selection (Male/Female toggle), Password, and Confirm Password, plus a "Create Account" button and a "Already have an account? Sign In" link
- **FR-003**: The Reset Password screen MUST display a phone number input field and a "Reset password" button, with a subtitle instructing the user to enter their phone number
- **FR-004**: The Verification screen MUST display an OTP code input field, a "Continue" button, an instruction subtitle ("We have sent a code to your Phone"), and a "Didn't receive your code? Resend code" link
- **FR-005**: The New Password screen MUST display a Password field, a Confirm Password field, a "Reset password" button, and a subtitle instructing the user to enter a new password
- **FR-006**: All five screens MUST display the Labees logo and brand name in the top-left corner
- **FR-007**: All five screens MUST display a language toggle button ("English") in the top-right corner that switches the app language
- **FR-008**: All screens MUST apply form validation before submission — empty required fields and mismatched passwords must be flagged with user-friendly inline messages
- **FR-009**: Password fields on Create Account and New Password screens MUST have a show/hide password toggle icon
- **FR-010**: All screens MUST be responsive — the centered card layout must adapt gracefully to different viewport widths (desktop, tablet, and mobile)
- **FR-011**: All screens MUST support both Left-to-Right (English) and Right-to-Left (Arabic) text directions
- **FR-012**: The gender selection on Create Account MUST show only one selected state at a time (mutually exclusive)
- **FR-013**: The screens MUST follow the Figma color system: primary color #263141 (dark navy), secondary color #597298 (blue-grey), background color #f5f7fa (light grey)
- **FR-014**: The screens MUST use the Figma typography system: Changa Bold for headings, Cairo Bold for input labels, Cairo Medium for body/secondary text

### Key Entities

- **User**: A person attempting to authenticate; has email, phone number, full name, license number, gender, and password attributes
- **Auth Session**: The active session created upon successful login; grants access to role-specific dashboards (vendor or admin)
- **OTP Code**: A time-limited numeric code sent to the user's phone during the password reset flow

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A returning user can complete the login flow (from landing on Login screen to reaching the dashboard) in under 30 seconds with valid credentials
- **SC-002**: A new user can complete the full registration flow (from Create Account screen to confirmation) in under 2 minutes
- **SC-003**: A user can complete the full password reset flow (Reset Password → Verification → New Password → Login) in under 3 minutes
- **SC-004**: All 5 auth screens render correctly and are fully usable on viewport widths from 320px (mobile) to 1440px (desktop) with no horizontal scrolling or clipped content
- **SC-005**: 100% of required form fields show validation errors when submitted empty, with no silent failures
- **SC-006**: All screens render correctly in both English (LTR) and Arabic (RTL) mode with no layout breakage
- **SC-007**: Visual design fidelity — all screens match the Figma designs with correct colors, typography, spacing, and component appearance

## Assumptions

- The app is a web-based Flutter dashboard (not a mobile app), so screens are displayed in a browser viewport
- The centered card layout seen in Figma (white card on a light grey background) is the intended design pattern for all auth screens
- The "License number" field on the Create Account screen is specific to vendor accounts (e.g., a business or trade license)
- The language toggle switches between Arabic and English; Arabic triggers RTL layout for all auth screens
- Password reset is phone-number based (not email-based), as shown in the Figma Reset Password screen
- The OTP code is a single text input (not individual digit boxes), as shown in the Figma Verification screen
- Navigation between screens follows the flow: Login ↔ Create Account, Login → Reset Password → Verification → New Password → Login
- The app already has a routing system and dependency injection in place; this feature focuses on the UI layer of the auth screens
- Existing reusable widgets (e.g., `AppTextFormField`, `AppTextButton`) in the codebase should be used where applicable
