import { i18next, i18nnHttp } from '@lib/i18n';
import type { NextFunction, Response } from 'express';
import type {
  Locale,
  LocalizedRequest,
  TranslationFunction,
} from '../types/express';

// Lazy middleware that ensures i18next is initialized
const lazyI18nMiddleware = (
  req: LocalizedRequest,
  res: Response,
  next: NextFunction
) => {
  if (!i18next.isInitialized) {
    return res.status(500).json({ error: 'i18n not initialized' });
  }
  return i18nnHttp.handle(i18next)(req, res, next);
};

export const localizationMiddleware = [
  lazyI18nMiddleware,
  (req: LocalizedRequest, _res: Response, next: NextFunction) => {
    // Get language from i18next middleware
    const requestWithI18n = req as LocalizedRequest & {
      language?: string;
      i18n?: {
        changeLanguage: (lng: string) => void;
        t: (key: string, options?: Record<string, unknown>) => string;
      };
    };

    const detected = (requestWithI18n.language ?? 'en').split('-')[0];
    const locale: Locale = detected === 'ar' ? 'ar' : 'en';

    // Change language in i18next
    requestWithI18n.i18n?.changeLanguage(locale);

    // Properly type and assign localization properties
    req.locale = locale;
    req.t = ((key: string, variables?: Record<string, string | number>) => {
      const options = variables
        ? { lng: locale, ...variables }
        : { lng: locale };
      return requestWithI18n.i18n?.t(key, options) ?? key;
    }) as TranslationFunction;

    next();
  },
];
