import assert from 'node:assert/strict';
import test from 'node:test';
import {
  MAX_SIZE_GUIDE_BYTES,
  isAllowedSizeGuideMimeType,
} from './size-guide-upload.policy';

test('size guides allow supported image and PDF types', () => {
  for (const mimeType of [
    'application/pdf',
    'image/jpeg',
    'image/png',
    'image/webp',
  ]) {
    assert.equal(isAllowedSizeGuideMimeType(mimeType), true);
  }
});

test('size guides reject unrelated or unspecified file types', () => {
  for (const mimeType of [
    'application/octet-stream',
    'image/gif',
    'text/html',
  ]) {
    assert.equal(isAllowedSizeGuideMimeType(mimeType), false);
  }
});

test('size guide limit is 10 MB', () => {
  assert.equal(MAX_SIZE_GUIDE_BYTES, 10 * 1024 * 1024);
});
