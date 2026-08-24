import { UserGender } from '@/shared/constants/user';
import { extendZodWithOpenApi } from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';

extendZodWithOpenApi(z);

const registerSchema = z
  .object({
    fullName: z.string().min(2).max(100).openapi({ example: 'John Doe' }),
    email: z.string().email().openapi({ example: 'john.doe@example.com' }),
    password: z.string().min(6).max(100).openapi({ example: 'password123' }),
    confirmPassword: z
      .string()
      .min(6)
      .max(100)
      .openapi({ example: 'password123' }),
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      )
      .openapi({ example: '+1234567890' }),
    // gender + dob are OPTIONAL as of Stage 2.5 (the simplified signup form only
    // asks Email/Name/Password/Confirm/Phone). Kept accepted for older clients.
    gender: z
      .enum(Object.values(UserGender) as [string, ...string[]])
      .optional()
      .openapi({ example: UserGender.MALE }),
    dob: z
      .string()
      .regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be in YYYY-MM-DD format')
      .transform(dateStr => {
        const date = new Date(dateStr);
        if (isNaN(date.getTime())) {
          throw new Error('Invalid date');
        }
        return date;
      })
      .optional()
      .openapi({ example: '1990-01-01', type: 'string', format: 'date' }),
  })
  .superRefine((data, ctx) => {
    if (data.confirmPassword !== data.password) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }

    // Age check only applies when a DOB was provided.
    if (data.dob) {
      const today = new Date();
      const eighteenYearsAgo = new Date(
        today.getFullYear() - 18,
        today.getMonth(),
        today.getDate()
      );
      if (data.dob > eighteenYearsAgo) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: 'You must be at least 18 years old to register',
          path: ['dob'],
        });
      }
    }
  })
  .openapi('RegisterRequest');

const registerPhoneSchema = z
  .object({
    firstName: z.string().trim().min(1).max(50),
    lastName: z.string().trim().min(1).max(50),
    email: z.string().trim().email(),
    phoneNumber: z
      .string()
      .regex(/^\+974[0-9]{8}$/, 'Use a valid Qatar phone number'),
    password: z.string().min(8).max(100),
    confirmPassword: z.string().min(8).max(100),
    firebaseIdToken: z.string().min(100, 'Phone verification is required'),
  })
  .superRefine((data, ctx) => {
    if (data.confirmPassword !== data.password) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }
  })
  .openapi('RegisterPhoneRequest');

const loginSchema = z
  .object({
    email: z.string().email().openapi({ example: 'john.doe@example.com' }),
    password: z.string().min(6).max(100).openapi({ example: 'password123' }),
  })
  .openapi('LoginRequest');

const loginPhoneSchema = z
  .object({
    phoneNumber: z
      .string()
      .regex(/^\+974[0-9]{8}$/, 'Use a valid Qatar phone number'),
    firebaseIdToken: z.string().min(100, 'Phone verification is required'),
  })
  .openapi('LoginPhoneRequest');

const googleLoginSchema = z
  .object({
    idToken: z.string().min(10, 'idToken is required'),
  })
  .openapi('GoogleLoginRequest');

const forgetPasswordSchema = z
  .object({
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      )
      .openapi({ example: '+1234567890' }),
  })
  .openapi('ForgetPasswordRequest');

const resetPasswordSchema = z
  .object({
    resetToken: z.string().min(32, 'Reset token is invalid').max(200),
    newPassword: z
      .string()
      .min(6)
      .max(100)
      .openapi({ example: 'newpassword123' }),
    confirmPassword: z
      .string()
      .min(6)
      .max(100)
      .openapi({ example: 'newpassword123' }),
  })
  .superRefine((data, ctx) => {
    if (data.confirmPassword !== data.newPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }
  })
  .openapi('ResetPasswordRequest');

const verifyOtpSchema = z
  .object({
    phoneNumber: z
      .string()
      .regex(
        /^\+?[0-9]{10,15}$/,
        'Phone number must contain only digits and optional + prefix'
      )
      .openapi({ example: '+1234567890' }),
    otp: z
      .string()
      .length(6, 'OTP must be exactly 6 digits')
      .openapi({ example: '123456' }),
  })
  .openapi('VerifyOtpRequest');

const changePasswordSchema = z
  .object({
    currentPassword: z
      .string()
      .min(6)
      .max(100)
      .openapi({ example: 'oldpassword123' }),
    newPassword: z
      .string()
      .min(6)
      .max(100)
      .openapi({ example: 'newpassword123' }),
  })
  .superRefine((data, ctx) => {
    if (data.currentPassword === data.newPassword) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'New password must be different from current password',
        path: ['newPassword'],
      });
    }
  })
  .openapi('ChangePasswordRequest');

const sendEmailCodeSchema = z
  .object({
    email: z.string().trim().email().openapi({ example: 'user@example.com' }),
  })
  .openapi('SendEmailCodeRequest');

const verifyEmailCodeSchema = z
  .object({
    email: z.string().trim().email(),
    code: z
      .string()
      .length(6, 'Code must be exactly 6 digits')
      .openapi({ example: '123456' }),
  })
  .openapi('VerifyEmailCodeRequest');

const registerEmailSchema = z
  .object({
    verificationToken: z.string().min(32, 'Verification token is required'),
    firstName: z.string().trim().min(1).max(50),
    lastName: z.string().trim().min(1).max(50),
    phoneNumber: z
      .string()
      .regex(/^\+974[0-9]{8}$/, 'Use a valid Qatar phone number'),
    password: z.string().min(8).max(100),
    confirmPassword: z.string().min(8).max(100),
  })
  .superRefine((data, ctx) => {
    if (data.confirmPassword !== data.password) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        message: 'Passwords must match',
        path: ['confirmPassword'],
      });
    }
  })
  .openapi('RegisterEmailRequest');

export {
  changePasswordSchema,
  forgetPasswordSchema,
  googleLoginSchema,
  loginSchema,
  loginPhoneSchema,
  registerSchema,
  registerPhoneSchema,
  registerEmailSchema,
  resetPasswordSchema,
  sendEmailCodeSchema,
  verifyEmailCodeSchema,
  verifyOtpSchema,
};
