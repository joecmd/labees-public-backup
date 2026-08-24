import assert from 'node:assert/strict';
import { test } from 'node:test';
import { BannerModel } from '@/entities/banner.entity';
import { bannerService } from './banner.service';

const now = new Date('2026-07-30T00:00:00.000Z');

test('activating a storefront slot retires older active overrides', async () => {
  const originalFind = BannerModel.findByIdAndUpdate;
  const originalUpdateMany = BannerModel.updateMany;
  let siblingFilter: Record<string, unknown> | undefined;

  (BannerModel as any).findByIdAndUpdate = () => ({
    lean: async () => ({
      _id: '507f1f77bcf86cd799439011',
      imageUrl: 'https://cdn.example.com/hero.jpg',
      surface: 'storefront',
      mediaType: 'image',
      placement: 'hero',
      isActive: true,
      order: 0,
      createdAt: now,
      updatedAt: now,
    }),
  });
  (BannerModel as any).updateMany = async (filter: Record<string, unknown>) => {
    siblingFilter = filter;
    return { modifiedCount: 1 };
  };

  try {
    await bannerService.updateBanner('507f1f77bcf86cd799439011', {
      surface: 'storefront',
      placement: 'hero',
      isActive: true,
    });
  } finally {
    (BannerModel as any).findByIdAndUpdate = originalFind;
    (BannerModel as any).updateMany = originalUpdateMany;
  }

  assert.equal(siblingFilter?.surface, 'storefront');
  assert.equal(siblingFilter?.placement, 'hero');
  assert.equal(siblingFilter?.isActive, true);
  assert.deepEqual(siblingFilter?._id, {
    $ne: '507f1f77bcf86cd799439011',
  });
});

test('mobile banners remain multi-record carousel content', async () => {
  const originalFind = BannerModel.findByIdAndUpdate;
  const originalUpdateMany = BannerModel.updateMany;
  let updateManyCalled = false;

  (BannerModel as any).findByIdAndUpdate = () => ({
    lean: async () => ({
      _id: '507f1f77bcf86cd799439012',
      imageUrl: 'https://cdn.example.com/mobile.jpg',
      surface: 'mobile',
      mediaType: 'image',
      placement: 'mobileHome',
      isActive: true,
      order: 1,
      createdAt: now,
      updatedAt: now,
    }),
  });
  (BannerModel as any).updateMany = async () => {
    updateManyCalled = true;
    return { modifiedCount: 0 };
  };

  try {
    await bannerService.updateBanner('507f1f77bcf86cd799439012', {
      surface: 'mobile',
      placement: 'mobileHome',
      isActive: true,
    });
  } finally {
    (BannerModel as any).findByIdAndUpdate = originalFind;
    (BannerModel as any).updateMany = originalUpdateMany;
  }

  assert.equal(updateManyCalled, false);
});
