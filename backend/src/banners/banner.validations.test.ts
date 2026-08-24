import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  BannerPlacements,
  BannerSurfaces,
} from '@/entities/banner.entity';
import {
  createBannerSchema,
  publicBannerQuerySchema,
} from './banner.validations';

test('mobile banner defaults remain backward compatible', () => {
  const parsed = createBannerSchema.parse({
    imageUrl: 'https://cdn.example.com/banner.jpg',
  });
  assert.equal(parsed.surface, 'mobile');
  assert.equal(parsed.mediaType, 'image');
  assert.equal(parsed.placement, 'mobileHome');
});

test('storefront supports managed video placements and copy', () => {
  const parsed = createBannerSchema.parse({
    imageUrl: 'https://cdn.example.com/hero.mp4',
    surface: BannerSurfaces.STOREFRONT,
    mediaType: 'video',
    placement: BannerPlacements.HERO,
    title: 'New chapter',
    subtitle: 'Designed in Qatar',
    buttonLabel: 'Shop now',
    linkUrl: 'https://labees.qa/#latest-drops',
  });
  assert.equal(parsed.placement, 'hero');
  assert.equal(parsed.mediaType, 'video');
});

test('surface and placement cannot be accidentally mixed', () => {
  assert.throws(() =>
    createBannerSchema.parse({
      imageUrl: 'https://cdn.example.com/banner.jpg',
      surface: 'storefront',
      placement: 'mobileHome',
    })
  );
  assert.throws(() =>
    createBannerSchema.parse({
      imageUrl: 'https://cdn.example.com/hero.mp4',
      mediaType: 'video',
    })
  );
});

test('public banner query defaults to mobile and accepts storefront', () => {
  assert.equal(publicBannerQuerySchema.parse({}).surface, 'mobile');
  assert.equal(
    publicBannerQuerySchema.parse({ surface: 'storefront' }).surface,
    'storefront'
  );
});
