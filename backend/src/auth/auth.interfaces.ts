import {
  AuthResponse,
  ChangePasswordRequest,
  ForgetPasswordRequest,
  ForgetPasswordResponse,
  LoginRequest,
  LoginPhoneRequest,
  RegisterRequest,
  RegisterPhoneRequest,
  ResetPasswordRequest,
  VerifyOtpRequest,
  VerifyOtpResponse,
} from './auth.models';

export interface IAuthService {
  register(data: RegisterRequest): Promise<AuthResponse>;
  registerWithVerifiedPhone(data: RegisterPhoneRequest): Promise<AuthResponse>;
  login(data: LoginRequest): Promise<AuthResponse>;
  loginWithVerifiedPhone(data: LoginPhoneRequest): Promise<AuthResponse>;
  loginWithGoogle(idToken: string): Promise<AuthResponse>;
  forgetPassword(data: ForgetPasswordRequest): Promise<ForgetPasswordResponse>;
  verifyOtp(data: VerifyOtpRequest): Promise<VerifyOtpResponse>;
  resetPassword(data: ResetPasswordRequest): Promise<{ message: string }>;
  changePassword(
    userId: string,
    data: ChangePasswordRequest
  ): Promise<{ message: string }>;
}
