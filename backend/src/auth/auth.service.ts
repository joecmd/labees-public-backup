import { UserModel } from '@/entities/user.entity';
import { PasswordResetModel } from '@/entities/password-reset.entity';
import { BrandModel } from '@/entities/brand.entity';
import { UserGender } from '@/shared/constants/user';
import ApiError from '@/shared/errors/api-error';
import bcrypt from 'bcrypt';
import { OAuth2Client, type TokenPayload } from 'google-auth-library';
import { Types } from 'mongoose';
import { IAuthService } from './auth.interfaces';
import {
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
} from './auth.models';
import {
  lookupFirebaseIdentity,
  normalizeIdentityPhone,
} from './firebase-identity.service';
import { JwtPayload } from './jwt.types';
import { tokenService } from './token.service';
import {
  OTP_MAX_ATTEMPTS,
  OTP_RESEND_COOLDOWN_MS,
  OTP_TTL_MS,
  RESET_TOKEN_TTL_MS,
  generateOtp,
  generateResetToken,
  hashRecoverySecret,
  isExpired,
} from './password-reset.policy';
import { smsService } from './sms.service';
import { emailService } from './email.service';
import { EmailVerificationModel } from '@/entities/email-verification.entity';

class AuthService implements IAuthService {
  async register(data: RegisterRequest): Promise<AuthResponse> {
    const { ...userData } = data;
    const existingUser = await UserModel.findOne({ email: userData.email });
    if (existingUser) throw new ApiError('User already exists', 409);
    // Stage 2.5: the simplified signup no longer collects gender/dob. The entity
    // still requires them at the DB layer, so default any omitted value here.
    const newUser = await UserModel.create({
      ...userData,
      gender: userData.gender ?? UserGender.MALE,
      dob: userData.dob ?? new Date('1990-01-01'),
    });
    await newUser.save();
    const payload: JwtPayload = {
      id: newUser.id,
      email: newUser.email,
      fullName: newUser.fullName,
      gender: newUser.gender,
      role: newUser.role,
    };
    const token = tokenService.generateToken(payload);
    const result: AuthResponse = {
      user: {
        id: newUser.id,
        fullName: newUser.fullName,
        email: newUser.email,
        gender: newUser.gender,
        phoneNumber: newUser.phoneNumber,
        dob: newUser.dob,
        role: newUser.role,
        createdAt: newUser.createdAt,
      },
      token,
    };
    return result;
  }

  async registerWithVerifiedPhone(
    data: RegisterPhoneRequest
  ): Promise<AuthResponse> {
    const identity = await lookupFirebaseIdentity(data.firebaseIdToken);
    const phoneNumber = normalizeIdentityPhone(data.phoneNumber);
    if (
      !identity.phoneNumber ||
      normalizeIdentityPhone(identity.phoneNumber) !== phoneNumber
    ) {
      throw new ApiError(
        'Verified phone number does not match this account',
        403
      );
    }

    const email = data.email.trim().toLowerCase();
    const duplicate = await UserModel.findOne({
      $or: [{ email }, { phoneNumber }],
    });
    if (duplicate) {
      const duplicateEmail = duplicate.email.trim().toLowerCase();
      const duplicatePhone = normalizeIdentityPhone(duplicate.phoneNumber);
      // A verified-phone signup may be retried after the API created the user
      // but the first client response was interrupted. Treat the exact same
      // email+phone as a successful login instead of trapping the customer on
      // the final form with a 409.
      if (duplicateEmail === email && duplicatePhone === phoneNumber) {
        const payload: JwtPayload = {
          id: duplicate.id,
          email: duplicate.email,
          fullName: duplicate.fullName,
          gender: duplicate.gender,
          role: duplicate.role,
        };
        return {
          user: {
            id: duplicate.id,
            fullName: duplicate.fullName,
            email: duplicate.email,
            gender: duplicate.gender,
            phoneNumber: duplicate.phoneNumber,
            dob: duplicate.dob,
            role: duplicate.role,
            createdAt: duplicate.createdAt,
          },
          token: tokenService.generateToken(payload),
        };
      }
      throw new ApiError(
        duplicateEmail === email
          ? 'An account already uses this email'
          : 'An account already uses this phone number',
        409
      );
    }

    const user = await UserModel.create({
      firstName: data.firstName.trim(),
      lastName: data.lastName.trim(),
      fullName: `${data.firstName.trim()} ${data.lastName.trim()}`,
      email,
      phoneNumber,
      password: data.password,
      gender: UserGender.MALE,
      dob: new Date('1990-01-01'),
    });
    const payload: JwtPayload = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      gender: user.gender,
      role: user.role,
    };
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        role: user.role,
        createdAt: user.createdAt,
      },
      token: tokenService.generateToken(payload),
    };
  }
  async login(data: LoginRequest): Promise<AuthResponse> {
    const user = await UserModel.findOne({ email: data.email });
    if (!user) throw new ApiError('Invalid email or password', 401);
    if (user.isSuspended) throw new ApiError('This account is suspended', 403);
    const isValidPassword = await bcrypt.compare(data.password, user.password);
    if (!isValidPassword) throw new ApiError('Invalid email or password', 401);
    if (user.accountStatus === 'pending') {
      throw new ApiError(
        'Your designer application is waiting for admin approval',
        403
      );
    }
    if (user.accountStatus === 'rejected') {
      throw new ApiError('Your designer application was not approved', 403);
    }

    const payload: JwtPayload = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      gender: user.gender,
      role: user.role,
    };
    const token = tokenService.generateToken(payload);
    const brand =
      user.role === 'brand_owner'
        ? await BrandModel.findOne({ owner: user._id })
            .select('onboardingComplete')
            .lean()
        : null;
    const result: AuthResponse = {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        role: user.role,
        createdAt: user.createdAt,
      },
      token,
      brandSetupRequired: brand?.onboardingComplete === false,
    };
    return result;
  }

  async loginWithVerifiedPhone(
    data: LoginPhoneRequest
  ): Promise<AuthResponse> {
    const identity = await lookupFirebaseIdentity(data.firebaseIdToken);
    const requestedPhone = normalizeIdentityPhone(data.phoneNumber);
    const verifiedPhone = normalizeIdentityPhone(identity.phoneNumber);
    if (!verifiedPhone || !requestedPhone || verifiedPhone !== requestedPhone) {
      throw new ApiError(
        'Verified phone number does not match this account',
        403
      );
    }

    const digits = requestedPhone.replace(/\D/g, '');
    const local = digits.slice(-8);
    const user = await UserModel.findOne({
      phoneNumber: {
        $in: [requestedPhone, digits, local, `0${local}`, `+974${local}`],
      },
    });
    if (!user) throw new ApiError('No account found for this phone number', 404);
    if (user.isSuspended) throw new ApiError('This account is suspended', 403);
    if (user.accountStatus === 'pending') {
      throw new ApiError(
        'Your designer application is waiting for admin approval',
        403
      );
    }
    if (user.accountStatus === 'rejected') {
      throw new ApiError('Your designer application was not approved', 403);
    }

    const payload: JwtPayload = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      gender: user.gender,
      role: user.role,
    };
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        role: user.role,
        createdAt: user.createdAt,
      },
      token: tokenService.generateToken(payload),
    };
  }

  /**
   * Google sign-in (Stage 2.5). Verifies the Google ID token against our Web
   * client ID, then finds-or-creates a user by email and issues our JWT. New
   * users get defaults for the fields Google doesn't provide (gender/dob and a
   * placeholder phone); a random password is set (never used — they sign in via
   * Google). Existing email → just logs them in.
   */
  async loginWithGoogle(idToken: string): Promise<AuthResponse> {
    let googleEmail: string | undefined;
    let googleName: string | undefined;
    let googlePicture: string | undefined;

    // Current apps exchange the native Google credential for a Firebase ID
    // token. This binds authentication to the same Firebase project used by
    // phone signup and avoids Android/Web OAuth audience drift.
    try {
      const identity = await lookupFirebaseIdentity(idToken);
      googleEmail = identity.email;
      googleName = identity.displayName;
      googlePicture = identity.photoUrl;
    } catch {
      // Backward compatibility for APKs that still send the raw Google token.
      const clientIds = [
        process.env.GOOGLE_WEB_CLIENT_ID?.trim(),
        process.env.GOOGLE_ANDROID_CLIENT_ID?.trim(),
      ].filter((value): value is string => Boolean(value));
      if (clientIds.length === 0) {
        throw new ApiError('Google sign-in is not configured', 500);
      }
      try {
        const client = new OAuth2Client(clientIds[0]);
        const ticket = await client.verifyIdToken({
          idToken,
          audience: clientIds,
        });
        const payload: TokenPayload | undefined = ticket.getPayload();
        googleEmail = payload?.email;
        googleName = payload?.name;
        googlePicture = payload?.picture;
      } catch (googleError) {
        console.error(
          '[auth/google] token verification failed:',
          googleError instanceof Error ? googleError.message : 'Unknown error'
        );
        throw new ApiError('Invalid Google token', 401);
      }
    }
    if (!googleEmail) {
      throw new ApiError('Google token missing email', 401);
    }

    let user = await UserModel.findOne({ email: googleEmail });
    if (user?.isSuspended) {
      throw new ApiError('This account is suspended', 403);
    }
    if (user?.accountStatus === 'pending') {
      throw new ApiError(
        'Your designer application is waiting for admin approval',
        403
      );
    }
    if (user?.accountStatus === 'rejected') {
      throw new ApiError('Your designer application was not approved', 403);
    }
    if (!user) {
      user = await UserModel.create({
        email: googleEmail,
        fullName: googleName ?? googleEmail.split('@')[0],
        // Google sign-in users have no password — set an unusable random one.
        password: `google_${new Types.ObjectId().toString()}`,
        gender: UserGender.MALE,
        dob: new Date('1990-01-01'),
        // phoneNumber is required by the schema; Google gives none, so use a
        // placeholder the user can replace in their profile later.
        phoneNumber: 'N/A',
        avatarUrl: googlePicture,
      });
    }

    const jwtPayload: JwtPayload = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      gender: user.gender,
      role: user.role,
    };
    const token = tokenService.generateToken(jwtPayload);
    const brand =
      user.role === 'brand_owner'
        ? await BrandModel.findOne({ owner: user._id })
            .select('onboardingComplete')
            .lean()
        : null;
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        role: user.role,
        createdAt: user.createdAt,
      },
      token,
      brandSetupRequired: brand?.onboardingComplete === false,
    };
  }

  async forgetPassword(
    data: ForgetPasswordRequest
  ): Promise<ForgetPasswordResponse> {
    const digits = data.phoneNumber.replace(/\D/g, '');
    const local = digits.slice(-8);
    const user = await UserModel.findOne({
      phoneNumber: {
        $in: [data.phoneNumber, digits, local, `0${local}`, `+974${local}`],
      },
    });
    const generic: ForgetPasswordResponse = {
      message: 'If the phone number exists, a verification code has been sent.',
      otpSent: true,
    };
    if (!user) {
      return generic;
    }

    const previous = await PasswordResetModel.findOne({
      user: user._id,
      consumedAt: { $exists: false },
    }).sort({ createdAt: -1 });
    if (
      previous &&
      Date.now() - previous.createdAt.getTime() < OTP_RESEND_COOLDOWN_MS
    ) {
      return generic;
    }

    const code = generateOtp();
    await PasswordResetModel.updateMany(
      { user: user._id, consumedAt: { $exists: false } },
      { $set: { consumedAt: new Date() } }
    );
    await PasswordResetModel.create({
      user: user._id,
      phoneNumber: user.phoneNumber,
      codeHash: hashRecoverySecret(code),
      expiresAt: new Date(Date.now() + OTP_TTL_MS),
    });
    try {
      await smsService.sendPasswordResetCode(user.phoneNumber, code);
    } catch (error) {
      await PasswordResetModel.deleteOne({
        user: user._id,
        codeHash: hashRecoverySecret(code),
      });
      throw error;
    }
    return generic;
  }

  async verifyOtp(data: VerifyOtpRequest): Promise<VerifyOtpResponse> {
    const digits = data.phoneNumber.replace(/\D/g, '');
    const local = digits.slice(-8);
    const user = await UserModel.findOne({
      phoneNumber: {
        $in: [data.phoneNumber, digits, local, `0${local}`, `+974${local}`],
      },
    }).select({ _id: 1 });
    if (!user) {
      throw new ApiError('Invalid or expired verification code', 400);
    }
    const reset = await PasswordResetModel.findOne({
      user: user._id,
      consumedAt: { $exists: false },
    }).sort({ createdAt: -1 });
    if (!reset || isExpired(reset.expiresAt)) {
      throw new ApiError('Invalid or expired verification code', 400);
    }
    if (reset.attempts >= OTP_MAX_ATTEMPTS) {
      throw new ApiError('Too many attempts. Request a new code.', 429);
    }
    if (reset.codeHash !== hashRecoverySecret(data.otp)) {
      reset.attempts += 1;
      await reset.save();
      throw new ApiError('Invalid or expired verification code', 400);
    }

    const resetToken = generateResetToken();
    reset.verifiedAt = new Date();
    reset.resetTokenHash = hashRecoverySecret(resetToken);
    reset.resetTokenExpiresAt = new Date(Date.now() + RESET_TOKEN_TTL_MS);
    await reset.save();

    return {
      message: 'OTP verified successfully.',
      verified: true,
      resetToken,
    };
  }

  async resetPassword(
    data: ResetPasswordRequest
  ): Promise<{ message: string }> {
    const reset = await PasswordResetModel.findOne({
      resetTokenHash: hashRecoverySecret(data.resetToken),
      verifiedAt: { $exists: true },
      consumedAt: { $exists: false },
    });
    if (
      !reset ||
      !reset.resetTokenExpiresAt ||
      isExpired(reset.resetTokenExpiresAt)
    ) {
      throw new ApiError('Invalid or expired reset session', 400);
    }
    const user = await UserModel.findById(reset.user);
    if (!user) throw new ApiError('Invalid or expired reset session', 400);

    user.password = data.newPassword;
    await user.save();
    reset.consumedAt = new Date();
    reset.resetTokenHash = undefined;
    await reset.save();

    return {
      message:
        'Password has been reset successfully. Please login with your new password.',
    };
  }

  async changePassword(
    userId: string,
    data: ChangePasswordRequest
  ): Promise<{ message: string }> {
    const user = await UserModel.findById(userId);
    if (!user) {
      throw new ApiError('User not found', 404);
    }

    // Verify current password
    const isValidCurrentPassword = await bcrypt.compare(
      data.currentPassword,
      user.password
    );
    if (!isValidCurrentPassword) {
      throw new ApiError('Current password is incorrect', 400);
    }

    // Set the new password (let Mongoose pre-save middleware handle hashing)
    user.password = data.newPassword;
    await user.save();

    return {
      message: 'Password has been changed successfully.',
    };
  }

  // ── Email-first signup (3-step) ─────────────────────────────────────

  async sendEmailCode(
    data: SendEmailCodeRequest
  ): Promise<SendEmailCodeResponse> {
    const email = data.email.trim().toLowerCase();
    const generic: SendEmailCodeResponse = {
      message: 'If the email is valid, a verification code has been sent.',
      codeSent: true,
    };

    // Rate-limit: one code per minute
    const previous = await EmailVerificationModel.findOne({
      email,
      consumedAt: { $exists: false },
    }).sort({ createdAt: -1 });
    if (
      previous &&
      Date.now() - previous.createdAt.getTime() < OTP_RESEND_COOLDOWN_MS
    ) {
      return generic;
    }

    const code = generateOtp();
    // Invalidate any previous unused codes
    await EmailVerificationModel.updateMany(
      { email, consumedAt: { $exists: false } },
      { $set: { consumedAt: new Date() } }
    );
    await EmailVerificationModel.create({
      email,
      codeHash: hashRecoverySecret(code),
      expiresAt: new Date(Date.now() + OTP_TTL_MS),
    });

    try {
      await emailService.sendVerificationCode(email, code);
    } catch (error) {
      // Clean up if send fails
      await EmailVerificationModel.deleteOne({
        email,
        codeHash: hashRecoverySecret(code),
      });
      throw error;
    }

    return generic;
  }

  async verifyEmailCode(
    data: VerifyEmailCodeRequest
  ): Promise<VerifyEmailCodeResponse> {
    const email = data.email.trim().toLowerCase();
    const verification = await EmailVerificationModel.findOne({
      email,
      consumedAt: { $exists: false },
    }).sort({ createdAt: -1 });

    if (!verification || isExpired(verification.expiresAt)) {
      throw new ApiError('Invalid or expired verification code', 400);
    }
    if (verification.attempts >= OTP_MAX_ATTEMPTS) {
      throw new ApiError('Too many attempts. Request a new code.', 429);
    }
    if (verification.codeHash !== hashRecoverySecret(data.code)) {
      verification.attempts += 1;
      await verification.save();
      throw new ApiError('Invalid or expired verification code', 400);
    }

    const verificationToken = generateResetToken();
    verification.verifiedAt = new Date();
    verification.verificationToken = hashRecoverySecret(verificationToken);
    verification.verificationTokenExpiresAt = new Date(
      Date.now() + RESET_TOKEN_TTL_MS
    );
    await verification.save();

    return {
      message: 'Email verified successfully.',
      verified: true,
      verificationToken,
    };
  }

  async registerWithVerifiedEmail(
    data: RegisterEmailRequest
  ): Promise<AuthResponse> {
    const verification = await EmailVerificationModel.findOne({
      verificationToken: hashRecoverySecret(data.verificationToken),
      verifiedAt: { $exists: true },
      consumedAt: { $exists: false },
    });
    if (
      !verification ||
      !verification.verificationTokenExpiresAt ||
      isExpired(verification.verificationTokenExpiresAt)
    ) {
      throw new ApiError('Invalid or expired verification session', 400);
    }

    const email = verification.email;
    const phoneNumber = data.phoneNumber;

    const duplicate = await UserModel.findOne({
      $or: [{ email }, { phoneNumber }],
    });
    if (duplicate) {
      // Same idempotent retry logic as phone registration
      const dup = duplicate;
      if (
        dup.email.trim().toLowerCase() === email &&
        dup.phoneNumber === phoneNumber
      ) {
        const payload: JwtPayload = {
          id: dup.id,
          email: dup.email,
          fullName: dup.fullName,
          gender: dup.gender,
          role: dup.role,
        };
        return {
          user: {
            id: dup.id,
            fullName: dup.fullName,
            email: dup.email,
            gender: dup.gender,
            phoneNumber: dup.phoneNumber,
            dob: dup.dob,
            role: dup.role,
            createdAt: dup.createdAt,
          },
          token: tokenService.generateToken(payload),
        };
      }
      throw new ApiError(
        dup.email.trim().toLowerCase() === email
          ? 'An account already uses this email'
          : 'An account already uses this phone number',
        409
      );
    }

    const user = await UserModel.create({
      firstName: data.firstName.trim(),
      lastName: data.lastName.trim(),
      fullName: `${data.firstName.trim()} ${data.lastName.trim()}`,
      email,
      phoneNumber,
      password: data.password,
      gender: UserGender.MALE,
      dob: new Date('1990-01-01'),
    });

    // Mark verification as consumed
    verification.consumedAt = new Date();
    await verification.save();

    const payload: JwtPayload = {
      id: user.id,
      email: user.email,
      fullName: user.fullName,
      gender: user.gender,
      role: user.role,
    };
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        gender: user.gender,
        phoneNumber: user.phoneNumber,
        dob: user.dob,
        role: user.role,
        createdAt: user.createdAt,
      },
      token: tokenService.generateToken(payload),
    };
  }
}

export const authService = new AuthService();
