import {
  GeminiService,
  NoopGeminiService,
  RealGeminiService,
} from './gemini.service';

/**
 * Gemini provider selection. Uses the real REST client when GEMINI_API_KEY is
 * set (real from day one per product spec); otherwise a no-op so the app runs
 * without a key. Model defaults to gemini-3.1-flash-lite (vision-capable).
 */
function createGeminiService(): GeminiService {
  const apiKey = process.env.GEMINI_API_KEY;
  const model = process.env.GEMINI_MODEL || 'gemini-3.1-flash-lite';
  if (apiKey && apiKey.trim()) {
    return new RealGeminiService(apiKey, model);
  }
  return new NoopGeminiService();
}

export const geminiService: GeminiService = createGeminiService();
export type { GeminiService, ProductAutofill } from './gemini.service';
