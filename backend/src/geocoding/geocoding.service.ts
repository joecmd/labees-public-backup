import { logError } from '@/lib/logger';

/**
 * Geocoding proxy (Stage 2.1 picker upgrade). The apps NEVER call the geocoding
 * provider directly — they go through this backend seam so the provider is
 * swappable (Nominatim now; Google/Mapbox later) with no app change, any future
 * key stays server-side, and the provider's rate policy is enforced centrally.
 *
 * Default provider = Nominatim (OpenStreetMap): free, no key. Nominatim's usage
 * policy requires a valid User-Agent and a max of ~1 request/second, so we send
 * a UA and throttle here.
 */
export type GeoResult = {
  /** Full display string. */
  label: string;
  /** First line (street / place name). */
  primary: string;
  /** Second line (area, city, country). */
  secondary: string;
  lat: number;
  lng: number;
};

export type ReverseResult = {
  formattedAddress: string;
  lat: number;
  lng: number;
};

export interface GeocodingProvider {
  search(query: string, limit: number): Promise<GeoResult[]>;
  reverse(lat: number, lng: number): Promise<ReverseResult | null>;
}

// Nominatim asks for a descriptive UA identifying the app + contact.
const USER_AGENT = 'Labees/1.0 (support@labees.com)';
const NOMINATIM_BASE = 'https://nominatim.openstreetmap.org';

/** Split Nominatim's `display_name` into a primary/secondary two-line label. */
function splitLabel(displayName: string): { primary: string; secondary: string } {
  const parts = displayName.split(',').map(p => p.trim());
  if (parts.length <= 1) {
    return { primary: displayName, secondary: '' };
  }
  return { primary: parts[0], secondary: parts.slice(1).join(', ') };
}

export class NominatimGeocodingProvider implements GeocodingProvider {
  // Serialize outbound calls with >=1s spacing (Nominatim policy). A shared
  // promise chain is enough for a single-instance dev/staging server.
  private lastCallAt = 0;
  private async throttle(): Promise<void> {
    const now = Date.now();
    const wait = Math.max(0, 1000 - (now - this.lastCallAt));
    if (wait > 0) await new Promise(r => setTimeout(r, wait));
    this.lastCallAt = Date.now();
  }

  private async getJson(url: string): Promise<unknown | null> {
    await this.throttle();
    const res = await fetch(url, {
      headers: { 'User-Agent': USER_AGENT, 'Accept-Language': 'en' },
    });
    if (!res.ok) {
      throw new Error(`Nominatim ${res.status}`);
    }
    return res.json();
  }

  async search(query: string, limit: number): Promise<GeoResult[]> {
    const q = query.trim();
    if (!q) return [];
    try {
      // Bias to Qatar via countrycodes (OSM is street/area data, not a business
      // directory — business-name queries legitimately return nothing). dedupe
      // collapses near-duplicates; the Doha viewbox nudges ranking toward the
      // metro without hard-bounding it.
      const url =
        `${NOMINATIM_BASE}/search?format=jsonv2` +
        `&q=${encodeURIComponent(q)}` +
        `&limit=${Math.min(Math.max(limit, 1), 10)}` +
        `&countrycodes=qa` +
        `&dedupe=1` +
        `&viewbox=50.75,26.20,51.68,24.47` +
        `&addressdetails=0`;
      const json = (await this.getJson(url)) as
        | Array<{ display_name?: string; lat?: string; lon?: string }>
        | null;
      if (!Array.isArray(json)) return [];
      return json
        .filter(r => r.display_name && r.lat && r.lon)
        .map(r => {
          const { primary, secondary } = splitLabel(r.display_name as string);
          return {
            label: r.display_name as string,
            primary,
            secondary,
            lat: parseFloat(r.lat as string),
            lng: parseFloat(r.lon as string),
          };
        });
    } catch (error) {
      logError(error instanceof Error ? error : new Error(String(error)), {
        context: 'Geocoding.search',
      });
      return []; // fail-safe: picker degrades to manual pin
    }
  }

  async reverse(lat: number, lng: number): Promise<ReverseResult | null> {
    try {
      const url =
        `${NOMINATIM_BASE}/reverse?format=jsonv2` +
        `&lat=${lat}&lon=${lng}`;
      const json = (await this.getJson(url)) as
        | { display_name?: string }
        | null;
      if (!json || typeof json.display_name !== 'string') return null;
      return { formattedAddress: json.display_name, lat, lng };
    } catch (error) {
      logError(error instanceof Error ? error : new Error(String(error)), {
        context: 'Geocoding.reverse',
      });
      return null;
    }
  }
}

/** Provider selector — swap to Google/Mapbox later behind this same interface. */
function makeProvider(): GeocodingProvider {
  // Only Nominatim is implemented today; env is a forward hook.
  return new NominatimGeocodingProvider();
}

export const geocodingService: GeocodingProvider = makeProvider();
