import { User } from '@/entities/user.entity';

type RegisterRequest = Pick<
  User,
  'fullName' | 'email' | 'password' | 'gender' | 'dob' | 'phoneNumber'
> & { confirmPassword: string };

type RegisterPhoneRequest = {
  firstName: string;
  lastName: string;
  email: string;
  phoneNumber: string;
  password: string;
  confirmPassword: string;
  firebaseIdToken: string;
};

type LoginRequest = {
  email: string;
  password: string;
};

type LoginPhoneRequest = {
  phoneNumber: string;
  firebaseIdToken: string;
};

type ForgetPasswordRequest = {
  phoneNumber: string;
};

type VerifyOtpRequest = {
  phoneNumber: string;
  otp: string;
};

type ResetPasswordRequest = {
  resetToken: string;
  newPassword: string;
  confirmPassword: string;
};

type ChangePasswordRequest = {
  currentPassword: string;
  newPassword: string;
};

type SendEmailCodeRequest = {
  email: string;
};

type VerifyEmailCodeRequest = {
  email: string;
  code: string;
};

type RegisterEmailRequest = {
  verificationToken: string;
  firstName: string;
  lastName: string;
  phoneNumber: string;
  password: string;
  confirmPassword: string;
};

type SendEmailCodeResponse = {
  message: string;
  codeSent: boolean;
};

type VerifyEmailCodeResponse = {
  message: string;
  verified: boolean;
  verificationToken: string;
};

type ForgetPasswordResponse = {
  message: string;
  otpSent: boolean;
};

type VerifyOtpResponse = {
  message: string;
  verified: boolean;
  resetToken: string;
};

type UserResponse = Pick<
  User,
  | 'id'
  | 'fullName'
  | 'email'
  | 'gender'
  | 'phoneNumber'
  | 'createdAt'
  | 'dob'
  | 'role'
>;

type AuthResponse = {
  user: UserResponse;
  token: string;
  brandSetupRequired?: boolean;
};

export type {
  AuthResponse,
  ChangePasswordRequest,
  ForgetPasswordRequest,
  ForgetPasswordResponse,
  LoginRequest,
  LoginPhoneRequest,
  RegisterRequest,
  RegisterPhoneRequest,
  RegisterEmailRequest,
  ResetPasswordRequest,
  SendEmailCodeRequest,
  SendEmailCodeResponse,
  VerifyEmailCodeRequest,
  VerifyEmailCodeResponse,
  VerifyOtpRequest,
  VerifyOtpResponse,
  UserResponse,
};
