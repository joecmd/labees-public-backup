import { authController } from '@/auth/auth.controller';
import {
  changePasswordSchema,
  forgetPasswordSchema,
  googleLoginSchema,
  loginSchema,
  loginPhoneSchema,
  registerPhoneSchema,
  registerEmailSchema,
  resetPasswordSchema,
  sendEmailCodeSchema,
  verifyEmailCodeSchema,
  verifyOtpSchema,
} from '@/auth/auth.validations';
import { registry } from '@/lib/swagger';
import { authenticate } from '@/middlewares/auth.middleware';
import { validateBody } from '@/middlewares/validation.middleware';
import { Router } from 'express';
import { z } from 'zod';

const authRoutes = Router();

// Define reusable response components
const ErrorResponse = z.object({
  status: z.string(),
  message: z.string(),
});
const LoginResponse = z.object({
  status: z.string(),
  data: z.object({
    token: z.string(),
    user: z.object({
      id: z.string(),
      email: z.string(),
      fullName: z.string(),
      role: z.string(),
    }),
  }),
});

registry.registerPath({
  method: 'post',
  path: '/auth/register',
  tags: ['Auth'],
  summary: 'Register a new user',
  description: 'Creates a new user account',
  request: {
    body: {
      content: {
        'application/json': {
          schema: registerPhoneSchema,
        },
      },
    },
  },
  responses: {
    201: {
      description: 'User registered successfully',
      content: {
        'application/json': {
          schema: LoginResponse,
        },
      },
    },
    400: {
      description: 'Validation Error',
      content: { 'application/json': { schema: ErrorResponse } },
    },
  },
});
authRoutes.post(
  '/register',
  validateBody(registerPhoneSchema),
  authController.registerPhone.bind(authController)
);
authRoutes.post(
  '/register-phone',
  validateBody(registerPhoneSchema),
  authController.registerPhone.bind(authController)
);

registry.registerPath({
  method: 'post',
  path: '/auth/login',
  tags: ['Auth'],
  summary: 'User login',
  description: 'Authenticates a user and returns a JWT token',
  request: {
    body: {
      content: {
        'application/json': {
          schema: loginSchema,
        },
      },
    },
  },
  responses: {
    200: {
      description: 'Login successful',
      content: {
        'application/json': {
          schema: LoginResponse,
        },
      },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ErrorResponse } },
    },
  },
});
authRoutes.post('/login', validateBody(loginSchema), authController.login);

registry.registerPath({
  method: 'post',
  path: '/auth/login-phone',
  tags: ['Auth'],
  summary: 'Sign in with a verified phone number',
  description:
    'Verifies a Firebase phone identity and returns a Labees JWT for the existing account',
  request: {
    body: {
      content: { 'application/json': { schema: loginPhoneSchema } },
    },
  },
  responses: {
    200: { description: 'Login successful' },
    401: { description: 'Invalid phone verification' },
    404: { description: 'No account found for phone number' },
  },
});
authRoutes.post(
  '/login-phone',
  validateBody(loginPhoneSchema),
  authController.loginPhone.bind(authController)
);

// Google sign-in (Stage 2.5): the app sends a Google ID token; backend verifies
// it and issues our JWT (creating the user if new).
registry.registerPath({
  method: 'post',
  path: '/auth/google',
  tags: ['Auth'],
  summary: 'Google sign-in',
  request: {
    body: {
      content: { 'application/json': { schema: googleLoginSchema } },
    },
  },
  responses: {
    200: { description: 'Login successful' },
    401: { description: 'Invalid Google token' },
  },
});
authRoutes.post(
  '/google',
  validateBody(googleLoginSchema),
  authController.googleLogin
);

registry.registerPath({
  method: 'post',
  path: '/auth/forget-password',
  tags: ['Auth'],
  summary: 'Forget password',
  description: 'Initiates password recovery process via phone number',
  request: {
    body: {
      content: {
        'application/json': {
          schema: forgetPasswordSchema,
        },
      },
    },
  },
  responses: {
    200: {
      description: 'OTP sent successfully',
      content: {
        'application/json': { schema: z.object({ message: z.string() }) },
      },
    },
  },
});
authRoutes.post(
  '/forget-password',
  validateBody(forgetPasswordSchema),
  authController.forgetPassword
);

registry.registerPath({
  method: 'post',
  path: '/auth/verify-otp',
  tags: ['Auth'],
  summary: 'Verify OTP',
  description: 'Verifies OTP for a phone number',
  request: {
    body: {
      content: {
        'application/json': {
          schema: verifyOtpSchema,
        },
      },
    },
  },
  responses: {
    200: {
      description: 'OTP verified successfully',
      content: {
        'application/json': { schema: z.object({ message: z.string() }) },
      },
    },
  },
});
authRoutes.post(
  '/verify-otp',
  validateBody(verifyOtpSchema),
  authController.verifyOtp
);

registry.registerPath({
  method: 'post',
  path: '/auth/reset-password',
  tags: ['Auth'],
  summary: 'Reset password',
  description: 'Resets the user password using a one-time verified reset token',
  request: {
    body: {
      content: {
        'application/json': {
          schema: resetPasswordSchema,
        },
      },
    },
  },
  responses: {
    200: {
      description: 'Password reset successfully',
      content: {
        'application/json': { schema: z.object({ message: z.string() }) },
      },
    },
  },
});
authRoutes.post(
  '/reset-password',
  validateBody(resetPasswordSchema),
  authController.resetPassword
);

registry.registerPath({
  method: 'post',
  path: '/auth/change-password',
  tags: ['Auth'],
  summary: 'Change password',
  description: 'Changes the authenticated user password',
  security: [{ bearerAuth: [] }],
  request: {
    body: {
      content: {
        'application/json': {
          schema: changePasswordSchema,
        },
      },
    },
  },
  responses: {
    200: {
      description: 'Password changed successfully',
      content: {
        'application/json': { schema: z.object({ message: z.string() }) },
      },
    },
    401: { description: 'Unauthorized' },
  },
});
authRoutes.post(
  '/change-password',
  authenticate,
  validateBody(changePasswordSchema),
  authController.changePassword
);

// ── Email-first signup (3-step) ─────────────────────────────────────

registry.registerPath({
  method: 'post',
  path: '/auth/send-email-code',
  tags: ['Auth'],
  summary: 'Send email verification code',
  description: 'Sends a 6-digit code to the provided email address',
  request: {
    body: {
      content: { 'application/json': { schema: sendEmailCodeSchema } },
    },
  },
  responses: {
    200: { description: 'Code sent (or rate-limited silently)' },
  },
});
authRoutes.post(
  '/send-email-code',
  validateBody(sendEmailCodeSchema),
  authController.sendEmailCode.bind(authController)
);

registry.registerPath({
  method: 'post',
  path: '/auth/verify-email-code',
  tags: ['Auth'],
  summary: 'Verify email code',
  description: 'Verifies the 6-digit code and returns a verification token',
  request: {
    body: {
      content: { 'application/json': { schema: verifyEmailCodeSchema } },
    },
  },
  responses: {
    200: { description: 'Email verified, verification token returned' },
    400: { description: 'Invalid or expired code' },
  },
});
authRoutes.post(
  '/verify-email-code',
  validateBody(verifyEmailCodeSchema),
  authController.verifyEmailCode.bind(authController)
);

registry.registerPath({
  method: 'post',
  path: '/auth/register-email',
  tags: ['Auth'],
  summary: 'Register with verified email',
  description:
    'Creates a new user account using a verified email token + profile info',
  request: {
    body: {
      content: { 'application/json': { schema: registerEmailSchema } },
    },
  },
  responses: {
    201: { description: 'User registered successfully' },
    400: { description: 'Invalid verification token' },
    409: { description: 'Email or phone already in use' },
  },
});
authRoutes.post(
  '/register-email',
  validateBody(registerEmailSchema),
  authController.registerEmail.bind(authController)
);

export default authRoutes;
