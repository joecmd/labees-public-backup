import { logError, logInfo } from '@/lib/logger';
import {
  App,
  cert,
  getApps,
  initializeApp,
  ServiceAccount,
} from 'firebase-admin/app';
import { getMessaging, Messaging } from 'firebase-admin/messaging';
import fs from 'fs';
import path from 'path';

/**
 * FCM push sender behind a mock/real switch (mirrors the delivery seam). Real
 * mode initializes firebase-admin from a service-account key; when no key is
 * present the no-op sender logs and does nothing, so notifications degrade to
 * in-app only. Sending is ALWAYS fail-safe — a push error is logged, never
 * thrown, so it can't break the order flow that triggered it.
 */
export type FcmMessage = {
  title: string;
  body: string;
  data?: Record<string, string>;
};

export interface FcmSender {
  /** Send to a user's device tokens. Returns tokens that are now invalid
   * (unregistered) so the caller can prune them. Never throws. */
  sendToTokens(tokens: string[], message: FcmMessage): Promise<string[]>;
}

class NoopFcmSender implements FcmSender {
  async sendToTokens(): Promise<string[]> {
    logInfo('[FCM] no service account configured — push skipped (in-app only)');
    return [];
  }
}

class RealFcmSender implements FcmSender {
  constructor(app: App) {
    this._messaging = getMessaging(app);
  }
  private readonly _messaging: Messaging;

  async sendToTokens(tokens: string[], message: FcmMessage): Promise<string[]> {
    const valid = tokens.filter(Boolean);
    if (valid.length === 0) return [];
    try {
      const res = await this._messaging.sendEachForMulticast({
        tokens: valid,
        notification: { title: message.title, body: message.body },
        data: message.data ?? {},
        // Route to the app's HIGH-importance channel + HIGH priority so the
        // notification pops up as a heads-up banner (with sound) instead of
        // landing silently in the fallback channel.
        android: {
          priority: 'high',
          notification: {
            channelId: 'labees_orders',
            priority: 'high',
            defaultSound: true,
            defaultVibrateTimings: true,
          },
        },
      });
      // Collect tokens that are permanently invalid so the caller can prune.
      const dead: string[] = [];
      res.responses.forEach((r, i: number) => {
        if (!r.success) {
          const code = r.error?.code ?? '';
          if (
            code === 'messaging/registration-token-not-registered' ||
            code === 'messaging/invalid-registration-token'
          ) {
            dead.push(valid[i]);
          }
        }
      });
      return dead;
    } catch (error) {
      logError(error instanceof Error ? error : new Error(String(error)), {
        context: 'Fcm.sendToTokens',
      });
      return [];
    }
  }
}

/** Resolve the service-account key: explicit env path, inline JSON, or the
 * conventional file at backend/firebase-service-account.json. */
function loadServiceAccount(): ServiceAccount | null {
  const inline = process.env.FCM_SERVICE_ACCOUNT_JSON?.trim();
  if (inline && inline.startsWith('{')) {
    try {
      return JSON.parse(inline) as ServiceAccount;
    } catch {
      return null;
    }
  }
  const candidate =
    inline && inline.length > 0
      ? path.isAbsolute(inline)
        ? inline
        : path.resolve(process.cwd(), inline)
      : path.resolve(process.cwd(), 'firebase-service-account.json');
  try {
    if (!fs.existsSync(candidate)) return null;
    return JSON.parse(fs.readFileSync(candidate, 'utf8')) as ServiceAccount;
  } catch {
    return null;
  }
}

function makeSender(): FcmSender {
  const serviceAccount = loadServiceAccount();
  if (!serviceAccount) return new NoopFcmSender();
  try {
    const app = getApps().length
      ? getApps()[0]
      : initializeApp({ credential: cert(serviceAccount) });
    logInfo('[FCM] ready — real push enabled');
    return new RealFcmSender(app);
  } catch (error) {
    logError(error instanceof Error ? error : new Error(String(error)), {
      context: 'Fcm.init',
    });
    return new NoopFcmSender();
  }
}

export const fcmSender: FcmSender = makeSender();
