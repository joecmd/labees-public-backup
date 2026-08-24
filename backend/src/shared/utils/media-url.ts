/**
 * Re-host legacy uploaded-file URLs on the current API origin.
 *
 * Older records were saved while API_URL pointed at Firebase Hosting. The
 * file path remains valid in the configured storage bucket, so only the
 * origin needs to change. External catalog URLs are intentionally untouched.
 */
export function canonicalizeMediaUrl(
  value: string | null | undefined
): string | undefined {
  if (value == null) return undefined;
  const trimmed = value.trim();
  if (!trimmed) return undefined;

  const marker = '/api/v1/files/serve/';
  const markerIndex = trimmed.indexOf(marker);
  const apiUrl = process.env.API_URL?.trim().replace(/\/$/, '');
  if (markerIndex === -1 || !apiUrl) return value;

  return `${apiUrl}${trimmed.slice(markerIndex)}`;
}

export function canonicalizeMediaUrls(
  values: string[] | null | undefined
): string[] {
  return (values ?? [])
    .map(value => canonicalizeMediaUrl(value))
    .filter((value): value is string => Boolean(value));
}
