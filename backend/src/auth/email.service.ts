/**
 * Email delivery adapter for the legacy email-code auth flow.
 *
 * Firebase-native email verification is used by the portal's designer
 * application flow. This service is still used by the API email-code routes,
 * so it must never report success when a real provider is unavailable.
 */
import { logInfo, logError } from '@/lib/logger';
import ApiError from '@/shared/errors/api-error';

export interface IEmailService {
  sendVerificationCode(email: string, code: string): Promise<void>;
}

class EmailService implements IEmailService {
  async sendVerificationCode(email: string, code: string): Promise<void> {
    const configuredProvider = process.env.EMAIL_PROVIDER?.trim().toLowerCase();
    const provider =
      configuredProvider ||
      (process.env.NODE_ENV === 'development' || process.env.NODE_ENV === 'test'
        ? 'console'
        : 'unconfigured');

    if (provider === 'console') {
      // Console delivery is intentionally limited to local/test environments
      // or an explicit EMAIL_PROVIDER=console override.
      logInfo(`[email-verification] Code for ${email}: ${code}`);
      return;
    }

    if (provider !== 'resend') {
      throw new ApiError(
        'Email delivery is not configured. Set EMAIL_PROVIDER and EMAIL_FROM.',
        503
      );
    }

    const apiKey = process.env.RESEND_API_KEY?.trim();
    const from = process.env.EMAIL_FROM?.trim();
    if (!apiKey || !from) {
      throw new ApiError(
        'Email delivery is not configured. Set RESEND_API_KEY and EMAIL_FROM.',
        503
      );
    }

    const replyTo = process.env.EMAIL_REPLY_TO?.trim();
    const response = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from,
        to: [email],
        subject: 'Verify your Labees email',
        ...(replyTo ? { reply_to: replyTo } : {}),
        text: [
          'Verify your Labees email',
          '',
          `Your verification code is ${code}.`,
          'This code expires shortly. If you did not request it, you can ignore this message.',
        ].join('\n'),
        html: [
          '<!doctype html>',
          '<html><body>',
          '<p>Verify your Labees email</p>',
          `<p style="font-size:24px;letter-spacing:4px"><strong>${code}</strong></p>`,
          '<p>This code expires shortly. If you did not request it, you can ignore this message.</p>',
          '<p>Labees</p>',
          '</body></html>',
        ].join(''),
      }),
    });

    if (!response.ok) {
      logError(new Error(`Resend rejected email with HTTP ${response.status}`), {
        provider: 'resend',
        status: response.status,
      });
      throw new ApiError('Email delivery is temporarily unavailable.', 503);
    }
  }
}

export const emailService = new EmailService();
