import { Request as ExpressRequest } from 'express';

// Localization types
export type Locale = 'en' | 'ar';
export type TranslationFunction = (
  key: string,
  variables?: Record<string, string | number>
) => string;

// Extended Request interface
export interface LocalizedRequest extends ExpressRequest {
  locale: Locale;
  t: TranslationFunction;
}

// Module augmentation for Express
declare module 'express-serve-static-core' {
  interface Request {
    locale: Locale;
    t: TranslationFunction;
  }
}

// Global namespace augmentation (fallback for older setups)
declare global {
  namespace Express {
    interface Request {
      locale: Locale;
      t: TranslationFunction;
    }
  }
}
