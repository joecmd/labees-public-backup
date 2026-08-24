import { ProductTag } from '@/entities/product.entity';

/**
 * Normalize raw tag strings into a controlled, deduped set of ProductTags.
 * - lowercased + trimmed (collapses "Black"/"BLACK" → "black")
 * - internal whitespace collapsed
 * - drops empties and over-long tokens
 * - dedupes by value (first occurrence wins)
 * Keeps the collected tag data clean enough to be usable for later
 * recommendations (noisy tags are worthless).
 */
export function normalizeTags(
  raw: string[],
  source: ProductTag['source']
): ProductTag[] {
  const seen = new Set<string>();
  const out: ProductTag[] = [];
  for (const item of raw) {
    if (typeof item !== 'string') continue;
    const value = item.trim().toLowerCase().replace(/\s+/g, ' ');
    if (!value || value.length > 40) continue;
    if (seen.has(value)) continue;
    seen.add(value);
    out.push({ value, source });
  }
  return out;
}

/**
 * Merge multiple tag lists, deduping by value across sources. Earlier lists win
 * on conflict (so pass higher-trust sources first, e.g. vendor before ai).
 */
export function mergeTags(...lists: ProductTag[][]): ProductTag[] {
  const seen = new Set<string>();
  const out: ProductTag[] = [];
  for (const list of lists) {
    for (const tag of list) {
      if (seen.has(tag.value)) continue;
      seen.add(tag.value);
      out.push(tag);
    }
  }
  return out;
}
