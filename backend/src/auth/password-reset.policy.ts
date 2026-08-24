import { createHash, randomBytes, randomInt } from 'node:crypto';

export const OTP_TTL_MS = 10 * 60 * 1000;
export const RESET_TOKEN_TTL_MS = 10 * 60 * 1000;
export const OTP_RESEND_COOLDOWN_MS = 60 * 1000;
export const OTP_MAX_ATTEMPTS = 5;

export const generateOtp = () =>
  randomInt(0, 1_000_000).toString().padStart(6, '0');
export const generateResetToken = () => randomBytes(32).toString('base64url');
export const hashRecoverySecret = (value: string) =>
  createHash('sha256').update(value).digest('hex');

export const isExpired = (date: Date, now = new Date()) => date <= now;
