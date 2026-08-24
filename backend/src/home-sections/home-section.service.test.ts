import assert from 'node:assert/strict';
import { test } from 'node:test';
import { BrandModel } from '@/entities/brand.entity';
import {
  HomeSectionEntityTypes,
  HomeSectionModel,
  HomeSectionTypes,
} from '@/entities/home-section.entity';
import { ProductModel } from '@/entities/product.entity';
import { Types } from 'mongoose';
import {
  HomeSectionServiceError,
  entityTypeForSection,
  homeSectionService,
} from './home-section.service';

const originalHomeSectionFind = HomeSectionModel.find;
const originalHomeSectionFindByIdAndUpdate = HomeSectionModel.findByIdAndUpdate;
const originalHomeSectionBulkWrite = HomeSectionModel.bulkWrite;
const originalBrandFind = BrandModel.find;
const originalBrandExists = BrandModel.exists;
const originalProductFind = ProductModel.find;
const originalProductExists = ProductModel.exists;

function restoreAllMocks() {
  (HomeSectionModel as { find: typeof HomeSectionModel.find }).find =
    originalHomeSectionFind;
  (
    HomeSectionModel as {
      findByIdAndUpdate: typeof HomeSectionModel.findByIdAndUpdate;
    }
  ).findByIdAndUpdate = originalHomeSectionFindByIdAndUpdate;
  (
    HomeSectionModel as { bulkWrite: typeof HomeSectionModel.bulkWrite }
  ).bulkWrite = originalHomeSectionBulkWrite;
  (BrandModel as { find: typeof BrandModel.find }).find = originalBrandFind;
  (BrandModel as { exists: typeof BrandModel.exists }).exists =
    originalBrandExists;
  (ProductModel as { find: typeof ProductModel.find }).find =
    originalProductFind;
  (ProductModel as { exists: typeof ProductModel.exists }).exists =
    originalProductExists;
}

function withRestoredMocks(fn: () => Promise<void>) {
  return async () => {
    try {
      await fn();
    } finally {
      restoreAllMocks();
    }
  };
}

function localized(name: string) {
  return {
    en: { name },
    ar: { name: `AR ${name}` },
  };
}

function makeHomeSectionFindChain(entries: unknown[]) {
  return {
    sort: () => ({ lean: async () => entries }),
  };
}

function makeBrandFindChain(brands: unknown[]) {
  return {
    select: () => ({ lean: async () => brands }),
  };
}

function makeProductFindChain(products: unknown[]) {
  return {
    populate: () => ({
      populate: () => ({ lean: async () => products }),
    }),
  };
}

test('entity type is inferred from the selected home section', () => {
  assert.equal(
    entityTypeForSection(HomeSectionTypes.POPULAR_BRANDS),
    HomeSectionEntityTypes.BRAND
  );
  assert.equal(
    entityTypeForSection(HomeSectionTypes.HOT_PICKS),
    HomeSectionEntityTypes.PRODUCT
  );
  assert.equal(
    entityTypeForSection(HomeSectionTypes.LATEST_DROPS),
    HomeSectionEntityTypes.PRODUCT
  );
});

test(
  'public sections hydrate brand and product data with source image and price',
  withRestoredMocks(async () => {
    const brandId = new Types.ObjectId();
    const productId = new Types.ObjectId();
    const categoryId = new Types.ObjectId();
    const now = new Date('2026-07-16T00:00:00.000Z');
    let capturedFilter: unknown;

    (HomeSectionModel as { find: (...args: unknown[]) => unknown }).find = (
      filter: unknown
    ) => {
      capturedFilter = filter;
      return makeHomeSectionFindChain([
        {
          _id: new Types.ObjectId(),
          section: HomeSectionTypes.POPULAR_BRANDS,
          entityType: HomeSectionEntityTypes.BRAND,
          entityId: brandId,
          isActive: true,
          order: 0,
          createdAt: now,
          updatedAt: now,
        },
        {
          _id: new Types.ObjectId(),
          section: HomeSectionTypes.HOT_PICKS,
          entityType: HomeSectionEntityTypes.PRODUCT,
          entityId: productId,
          imageUrl: 'https://cdn.example.com/curated-product.jpg',
          isActive: true,
          order: 1,
          createdAt: now,
          updatedAt: now,
        },
      ]);
    };

    (BrandModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeBrandFindChain([
        {
          _id: brandId,
          name: localized('Qatari Brand'),
          logoUrl: 'https://cdn.example.com/brand-logo.png',
          createdAt: now,
          updatedAt: now,
        },
      ]);

    (ProductModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeProductFindChain([
        {
          _id: productId,
          name: localized('Dress'),
          originalPrice: 200,
          discountType: 'percentage',
          discount: 25,
          imagePaths: ['https://cdn.example.com/product.jpg'],
          labels: [],
          brand: {
            _id: brandId,
            name: localized('Qatari Brand'),
            logoUrl: 'https://cdn.example.com/brand-logo.png',
          },
          category: {
            _id: categoryId,
            slug: 'women-dresses',
            content: localized('Dresses'),
          },
          createdAt: now,
          updatedAt: now,
        },
      ]);
    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => null;

    const result = await homeSectionService.getActiveSections();

    assert.deepEqual(capturedFilter, { isActive: true });
    assert.equal(result.popularBrands.length, 1);
    assert.equal(result.popularBrands[0].brand?.name, 'Qatari Brand');
    assert.equal(
      result.popularBrands[0].imageUrl,
      'https://cdn.example.com/brand-logo.png'
    );
    assert.equal(result.hotPicks.length, 1);
    assert.equal(result.hotPicks[0].product?.price, 150);
    assert.equal(
      result.hotPicks[0].imageUrl,
      'https://cdn.example.com/curated-product.jpg'
    );
    assert.deepEqual(result.latestDrops, []);

    const arabicResult = await homeSectionService.getActiveSections('ar');
    assert.equal(arabicResult.popularBrands[0].brand?.name, 'AR Qatari Brand');
    assert.equal(arabicResult.hotPicks[0].product?.name, 'AR Dress');
  })
);

test(
  'public sections omit stale entries whose referenced entity was deleted',
  withRestoredMocks(async () => {
    (HomeSectionModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeHomeSectionFindChain([
        {
          _id: new Types.ObjectId(),
          section: HomeSectionTypes.LATEST_DROPS,
          entityType: HomeSectionEntityTypes.PRODUCT,
          entityId: new Types.ObjectId(),
          isActive: true,
          order: 0,
          createdAt: new Date(),
          updatedAt: new Date(),
        },
      ]);
    (ProductModel as { find: (...args: unknown[]) => unknown }).find = () =>
      makeProductFindChain([]);
    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => null;

    const result = await homeSectionService.getActiveSections();
    assert.deepEqual(result.latestDrops, []);
  })
);

test(
  'create rejects a missing brand for popular brands',
  withRestoredMocks(async () => {
    let productLookupCalled = false;
    (BrandModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => null;
    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => {
        productLookupCalled = true;
        return null;
      };

    await assert.rejects(
      () =>
        homeSectionService.createEntry({
          section: HomeSectionTypes.POPULAR_BRANDS,
          entityId: new Types.ObjectId().toString(),
        }),
      error => {
        assert.ok(error instanceof HomeSectionServiceError);
        assert.equal(error.statusCode, 404);
        assert.match(error.message, /brand/);
        return true;
      }
    );
    assert.equal(productLookupCalled, false);
  })
);

test(
  'reorder rejects the operation when any entry is missing',
  withRestoredMocks(async () => {
    let bulkWriteCalled = false;
    (HomeSectionModel as { find: (...args: unknown[]) => unknown }).find =
      () => ({
        select: () => ({ lean: async () => [{ _id: new Types.ObjectId() }] }),
      });
    (
      HomeSectionModel as { bulkWrite: (...args: unknown[]) => unknown }
    ).bulkWrite = async () => {
      bulkWriteCalled = true;
      return {};
    };

    await assert.rejects(
      () =>
        homeSectionService.reorderEntries({
          items: [
            { id: new Types.ObjectId().toString(), order: 0 },
            { id: new Types.ObjectId().toString(), order: 1 },
          ],
        }),
      error => {
        assert.ok(error instanceof HomeSectionServiceError);
        assert.equal(error.statusCode, 404);
        return true;
      }
    );
    assert.equal(bulkWriteCalled, false);
  })
);
