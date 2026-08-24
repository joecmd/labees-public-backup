import { Request, Response } from 'express';
import { AuthenticatedRequest } from '@/middlewares/auth.middleware';
import {
  ChangePasswordRequest,
  ForgetPasswordRequest,
  LoginRequest,
  LoginPhoneRequest,
  RegisterRequest,
  RegisterPhoneRequest,
  RegisterEmailRequest,
  ResetPasswordRequest,
  SendEmailCodeRequest,
  VerifyEmailCodeRequest,
  VerifyOtpRequest,
} from './auth.models';
import { authService } from './auth.service';

class AuthController {
  async register(req: Request<object, object, RegisterRequest>, res: Response) {
    try {
      const result = await authService.register(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async registerPhone(
    req: Request<object, object, RegisterPhoneRequest>,
    res: Response
  ) {
    try {
      const result = await authService.registerWithVerifiedPhone(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number })?.statusCode || 500;
      res.status(status).json({ success: false, message });
    }
  }

  async login(req: Request<object, object, LoginRequest>, res: Response) {
    try {
      const result = await authService.login(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async loginPhone(
    req: Request<object, object, LoginPhoneRequest>,
    res: Response
  ) {
    try {
      const result = await authService.loginWithVerifiedPhone(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async googleLogin(
    req: Request<object, object, { idToken: string }>,
    res: Response
  ) {
    try {
      const result = await authService.loginWithGoogle(req.body.idToken);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      // Log the real cause — Google sign-in failures are otherwise opaque.
      console.error('[auth/google] failed:', errorMessage);
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async forgetPassword(
    req: Request<object, object, ForgetPasswordRequest>,
    res: Response
  ) {
    try {
      const result = await authService.forgetPassword(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async resetPassword(
    req: Request<object, object, ResetPasswordRequest>,
    res: Response
  ) {
    try {
      const result = await authService.resetPassword(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async verifyOtp(
    req: Request<object, object, VerifyOtpRequest>,
    res: Response
  ) {
    try {
      const result = await authService.verifyOtp(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  async changePassword(
    req: Request<object, object, ChangePasswordRequest> & AuthenticatedRequest,
    res: Response
  ) {
    try {
      const userId = req.user?.id;
      if (!userId) {
        return res
          .status(401)
          .json({ success: false, message: 'Unauthorized' });
      }

      const result = await authService.changePassword(userId, req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const errorMessage =
        error instanceof Error ? error.message : 'Unknown error';
      const statusCode = (error as { statusCode?: number })?.statusCode || 500;
      res.status(statusCode).json({ success: false, message: errorMessage });
    }
  }

  // ── Email-first signup ──────────────────────────────────────────────

  async sendEmailCode(
    req: Request<object, object, SendEmailCodeRequest>,
    res: Response
  ) {
    try {
      const result = await authService.sendEmailCode(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number })?.statusCode || 500;
      res.status(status).json({ success: false, message });
    }
  }

  async verifyEmailCode(
    req: Request<object, object, VerifyEmailCodeRequest>,
    res: Response
  ) {
    try {
      const result = await authService.verifyEmailCode(req.body);
      res.status(200).json({ success: true, data: result });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number })?.statusCode || 500;
      res.status(status).json({ success: false, message });
    }
  }

  async registerEmail(
    req: Request<object, object, RegisterEmailRequest>,
    res: Response
  ) {
    try {
      const result = await authService.registerWithVerifiedEmail(req.body);
      res.status(201).json({ success: true, data: result });
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : 'Unknown error';
      const status = (error as { statusCode?: number })?.statusCode || 500;
      res.status(status).json({ success: false, message });
    }
  }
}

export const authController = new AuthController();
