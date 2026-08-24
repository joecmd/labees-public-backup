export const MAX_SIZE_GUIDE_BYTES = 10 * 1024 * 1024;

export const SIZE_GUIDE_MIME_TYPES = new Set([
  'application/pdf',
  'image/jpeg',
  'image/png',
  'image/webp',
]);

export const isAllowedSizeGuideMimeType = (mimeType: string) =>
  SIZE_GUIDE_MIME_TYPES.has(mimeType);
