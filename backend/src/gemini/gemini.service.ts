import { FileModel } from '@/entities';
import { logError, logInfo } from '@/lib/logger';
import fs from 'fs/promises';
import path from 'path';

const UPLOAD_DIR = path.resolve(__dirname, '../../uploads');

/**
 * Gemini product-enrichment seam. Real impl calls the Gemini REST
 * generateContent endpoint (native fetch, no SDK); the no-op impl returns
 * empty results so the app works with no key (local dev) and so any failure is
 * fail-safe — product creation never depends on Gemini succeeding.
 */
/** Structured one-tap autofill drafted from product photo(s) (+ optional title). */
export type ProductAutofill = {
  nameEn: string;
  nameAr: string;
  descriptionEn: string;
  descriptionAr: string;
  colors: { name: string; hex: string }[];
  sizes: string[];
  categoryHint: string;
  labels: string[];
};

export const EMPTY_AUTOFILL: ProductAutofill = {
  nameEn: '',
  nameAr: '',
  descriptionEn: '',
  descriptionAr: '',
  colors: [],
  sizes: [],
  categoryHint: '',
  labels: [],
};

export interface GeminiService {
  /** A vendor-editable DESCRIPTION draft from the product image + title. */
  generateDescription(imageUrl: string, title: string): Promise<string>;
  /** >=~60 normalized-later English tags from the image + title. */
  generateTags(imageUrl: string, title: string): Promise<string[]>;
  /**
   * One-tap autofill: infer name/description/colors/sizes/category/labels from
   * the product photo(s). Title is optional — inferred from the image when
   * absent. Best-effort: returns partial/empty fields rather than throwing.
   */
  generateProductAutofill(
    imageUrls: string[],
    title?: string
  ): Promise<ProductAutofill>;
}

type InlineImage = { mimeType: string; dataBase64: string };

/**
 * Resolve an image reference to inline base64 bytes for Gemini vision. Accepts
 * either an inline `data:<mime>;base64,<payload>` URL (create form — nothing is
 * uploaded to storage) or an uploaded `/files/serve/...` URL (edit mode / Save).
 */
async function loadImageInline(imageUrl: string): Promise<InlineImage | null> {
  try {
    // Inline data URL — decode directly, no DB/disk. e.g. data:image/webp;base64,XXXX
    if (imageUrl.startsWith('data:')) {
      const match = /^data:(image\/[a-z.+-]+);base64,(.+)$/i.exec(imageUrl);
      if (!match) return null;
      return { mimeType: match[1], dataBase64: match[2] };
    }

    // Prefer the FileModel record (has mimetype + absolute disk path).
    const doc = await FileModel.findOne({ url: imageUrl }).lean<{
      path: string;
      mimetype: string;
    } | null>();

    let filePath = doc?.path;
    let mimeType = doc?.mimetype;

    // Fallback: derive the on-disk path from the `/files/serve/<rel>` URL tail
    // (covers images not tracked in FileModel).
    if (!filePath) {
      const marker = '/files/serve/';
      const idx = imageUrl.indexOf(marker);
      if (idx === -1) return null;
      const rel = imageUrl.slice(idx + marker.length);
      filePath = path.join(UPLOAD_DIR, rel);
      const ext = path.extname(rel).toLowerCase();
      mimeType =
        ext === '.png'
          ? 'image/png'
          : ext === '.webp'
            ? 'image/webp'
            : 'image/jpeg';
    }

    const buf = await fs.readFile(filePath);
    return { mimeType: mimeType || 'image/jpeg', dataBase64: buf.toString('base64') };
  } catch {
    // Missing/unreadable image (e.g. seed placeholder) — enrich from text only.
    return null;
  }
}

export class RealGeminiService implements GeminiService {
  constructor(
    private readonly apiKey: string,
    private readonly model: string
  ) {}

  private async call(promptText: string, imageUrl: string): Promise<string> {
    const image = await loadImageInline(imageUrl);
    const parts: Array<Record<string, unknown>> = [{ text: promptText }];
    if (image) {
      parts.push({
        inlineData: { mimeType: image.mimeType, data: image.dataBase64 },
      });
    }

    const url = `https://generativelanguage.googleapis.com/v1beta/models/${this.model}:generateContent?key=${this.apiKey}`;
    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ contents: [{ parts }] }),
    });

    if (!res.ok) {
      const body = await res.text().catch(() => '');
      throw new Error(`Gemini ${res.status}: ${body.slice(0, 300)}`);
    }

    const json = (await res.json()) as {
      candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
    };
    return (
      json.candidates?.[0]?.content?.parts
        ?.map(p => p.text || '')
        .join('')
        .trim() || ''
    );
  }

  async generateDescription(imageUrl: string, title: string): Promise<string> {
    const prompt =
      `You are writing an e-commerce product description for a Qatar fashion/lifestyle marketplace. ` +
      `Product title: "${title}". ` +
      `Using the title and the image, write ONE concise, appealing description of 2-4 sentences. ` +
      `No markdown, no bullet points, no title — just the description text.`;
    return this.call(prompt, imageUrl);
  }

  async generateTags(imageUrl: string, title: string): Promise<string[]> {
    const prompt =
      `Generate at least 60 short ENGLISH search/recommendation tags for this product. ` +
      `Product title: "${title}". Use the image and title. ` +
      `Cover: category, sub-category, color(s), material, pattern, style, occasion, ` +
      `season, gender/age target, and notable attributes. ` +
      `Return ONLY a JSON array of lowercase strings, e.g. ["dress","silk","burgundy",...]. No prose.`;
    const raw = await this.call(prompt, imageUrl);
    return parseTagArray(raw);
  }

  async generateProductAutofill(
    imageUrls: string[],
    title?: string
  ): Promise<ProductAutofill> {
    const titleLine = title?.trim()
      ? `The vendor typed this title (use as a hint, refine it): "${title.trim()}".`
      : `No title was provided — infer a good product name from the image.`;
    const prompt =
      `You are cataloguing a product for a Qatar fashion/lifestyle marketplace from its photo. ` +
      `${titleLine} ` +
      `Return ONLY a JSON object (no prose, no markdown) with EXACTLY these keys:\n` +
      `{"nameEn": string, "nameAr": string (Arabic translation of the name), ` +
      `"descriptionEn": string (2-4 sentence appealing description), ` +
      `"descriptionAr": string (Arabic translation of descriptionEn), ` +
      `"colors": [{"name": string, "hex": "#RRGGBB"}] (dominant colours visible), ` +
      `"sizes": string[] (suggested applicable sizes from S,M,L,XL,XXL), ` +
      `"categoryHint": string (single best category e.g. "Abayas","Dresses","Bags","Accessories"), ` +
      `"labels": string[] (0-3 of "New","Sale","Limited" if clearly implied, else empty)}.`;
    // Autofill uses the first image (representative); more could be added later.
    // Best-effort per the interface contract: on any failure (bad key, HTTP
    // error, timeout) log and return an empty draft rather than throwing, so
    // the vendor's "Generate" tap degrades gracefully to manual entry.
    try {
      const raw = await this.call(prompt, imageUrls[0] ?? '');
      return parseAutofill(raw);
    } catch (error) {
      logError(error instanceof Error ? error : new Error(String(error)), {
        context: 'Gemini.generateProductAutofill',
      });
      return { ...EMPTY_AUTOFILL };
    }
  }
}

export class NoopGeminiService implements GeminiService {
  async generateDescription(): Promise<string> {
    logInfo('[Gemini] no API key set — description generation skipped');
    return '';
  }
  async generateTags(): Promise<string[]> {
    logInfo('[Gemini] no API key set — tag generation skipped');
    return [];
  }
  async generateProductAutofill(): Promise<ProductAutofill> {
    logInfo('[Gemini] no API key set — autofill skipped');
    return { ...EMPTY_AUTOFILL };
  }
}

/** Defensively parse a model response into a ProductAutofill (never throws). */
export function parseAutofill(raw: string): ProductAutofill {
  const result: ProductAutofill = { ...EMPTY_AUTOFILL };
  if (!raw) return result;
  const cleaned = raw.replace(/```json|```/gi, '').trim();
  try {
    const start = cleaned.indexOf('{');
    const end = cleaned.lastIndexOf('}');
    if (start === -1 || end === -1) return result;
    const o = JSON.parse(cleaned.slice(start, end + 1)) as Record<
      string,
      unknown
    >;
    if (typeof o.nameEn === 'string') result.nameEn = o.nameEn;
    if (typeof o.nameAr === 'string') result.nameAr = o.nameAr;
    if (typeof o.descriptionEn === 'string')
      result.descriptionEn = o.descriptionEn;
    if (typeof o.descriptionAr === 'string')
      result.descriptionAr = o.descriptionAr;
    if (typeof o.categoryHint === 'string')
      result.categoryHint = o.categoryHint;
    if (Array.isArray(o.sizes))
      result.sizes = o.sizes.map(String).filter(Boolean);
    if (Array.isArray(o.labels))
      result.labels = o.labels.map(String).filter(Boolean);
    if (Array.isArray(o.colors)) {
      result.colors = (o.colors as unknown[])
        .map(c => {
          const cc = c as { name?: unknown; hex?: unknown };
          return {
            name: typeof cc.name === 'string' ? cc.name : '',
            hex: typeof cc.hex === 'string' ? cc.hex : '',
          };
        })
        .filter(c => /^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/.test(c.hex));
    }
  } catch (e) {
    logError(e instanceof Error ? e : new Error(String(e)), {
      context: 'Gemini.parseAutofill',
    });
  }
  return result;
}

/** Defensively parse a model response into a string[] of tags. */
export function parseTagArray(raw: string): string[] {
  if (!raw) return [];
  // Strip code fences if the model wrapped the JSON.
  const cleaned = raw.replace(/```json|```/gi, '').trim();
  try {
    const start = cleaned.indexOf('[');
    const end = cleaned.lastIndexOf(']');
    if (start !== -1 && end !== -1) {
      const arr = JSON.parse(cleaned.slice(start, end + 1));
      if (Array.isArray(arr)) return arr.map(String);
    }
  } catch (e) {
    logError(e instanceof Error ? e : new Error(String(e)), {
      context: 'Gemini.parseTagArray',
    });
  }
  // Fallback: comma/newline split.
  return cleaned
    .split(/[,\n]/)
    .map(s => s.replace(/^["'\-\s]+|["'\s]+$/g, ''))
    .filter(Boolean);
}
