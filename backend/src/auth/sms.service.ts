export interface SmsService {
  sendPasswordResetCode(phoneNumber: string, code: string): Promise<void>;
}

class MockSmsService implements SmsService {
  async sendPasswordResetCode(phoneNumber: string, code: string) {
    // The mock is intentionally server-console only. API responses never expose
    // recovery codes, even outside production.
    console.info(`[SMS mock] password reset code for ${phoneNumber}: ${code}`);
  }
}

class UnconfiguredSmsService implements SmsService {
  async sendPasswordResetCode() {
    throw new Error('SMS delivery provider is not configured');
  }
}

const smsMode = (
  process.env.SMS_MODE ??
  (process.env.NODE_ENV === 'production' ? 'unconfigured' : 'mock')
).toLowerCase();

export const smsService: SmsService =
  smsMode === 'mock' ? new MockSmsService() : new UnconfiguredSmsService();
