import { test } from 'node:test';
import assert from 'node:assert/strict';
import { Types } from 'mongoose';
import {
  BrandModel,
  FavoriteProductModel,
  FollowedBrandModel,
  ProductModel,
} from '@/entities';
import { userSocialService } from './user-social.service';

const originalFavoriteFind = FavoriteProductModel.find;
const originalFavoriteCount = FavoriteProductModel.countDocuments;
const originalFavoriteCreate = FavoriteProductModel.create;
const originalFavoriteFindOneAndDelete = FavoriteProductModel.findOneAndDelete;

const originalFollowFind = FollowedBrandModel.find;
const originalFollowCount = FollowedBrandModel.countDocuments;
const originalFollowCreate = FollowedBrandModel.create;
const originalFollowFindOneAndDelete = FollowedBrandModel.findOneAndDelete;

const originalProductExists = ProductModel.exists;
const originalBrandExists = BrandModel.exists;

function restoreAllMocks() {
  (FavoriteProductModel as { find: typeof FavoriteProductModel.find }).find =
    originalFavoriteFind;
  (
    FavoriteProductModel as {
      countDocuments: typeof FavoriteProductModel.countDocuments;
    }
  ).countDocuments = originalFavoriteCount;
  (
    FavoriteProductModel as { create: typeof FavoriteProductModel.create }
  ).create = originalFavoriteCreate;
  (
    FavoriteProductModel as {
      findOneAndDelete: typeof FavoriteProductModel.findOneAndDelete;
    }
  ).findOneAndDelete = originalFavoriteFindOneAndDelete;

  (FollowedBrandModel as { find: typeof FollowedBrandModel.find }).find =
    originalFollowFind;
  (
    FollowedBrandModel as {
      countDocuments: typeof FollowedBrandModel.countDocuments;
    }
  ).countDocuments = originalFollowCount;
  (FollowedBrandModel as { create: typeof FollowedBrandModel.create }).create =
    originalFollowCreate;
  (
    FollowedBrandModel as {
      findOneAndDelete: typeof FollowedBrandModel.findOneAndDelete;
    }
  ).findOneAndDelete = originalFollowFindOneAndDelete;

  (ProductModel as { exists: typeof ProductModel.exists }).exists =
    originalProductExists;
  (BrandModel as { exists: typeof BrandModel.exists }).exists =
    originalBrandExists;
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

function makeFavoriteFindChain(items: unknown[]) {
  return {
    sort: () => ({
      skip: () => ({
        limit: () => ({
          populate: async () => items,
        }),
      }),
    }),
  };
}

function makeFollowFindChain(items: unknown[]) {
  return {
    sort: () => ({
      skip: () => ({
        limit: () => ({
          populate: async () => items,
        }),
      }),
    }),
  };
}

function makeProduct(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    name: {
      en: { name: 'Elegant Embroidered Abaya' },
      ar: { name: 'عباية مطرزة أنيقة' },
    },
    originalPrice: 899,
    discount: 15,
    discountType: 'percentage',
    imagePaths: ['https://cdn.labees.com/products/prod_111aaa_1.jpg'],
    brand: {
      _id: new Types.ObjectId(),
      name: {
        en: { name: 'Fashion House' },
        ar: { name: 'بيت الموضة' },
      },
      imageUrl: 'https://cdn.labees.com/brands/brand_xyz_logo.jpg',
    },
    ...overrides,
  };
}

function makeBrand(overrides: Record<string, unknown> = {}) {
  return {
    _id: new Types.ObjectId(),
    name: {
      en: { name: 'Fashion House' },
      ar: { name: 'بيت الموضة' },
    },
    imageUrl: 'https://cdn.labees.com/brands/brand_xyz_logo.jpg',
    ...overrides,
  };
}

test(
  'getFavoriteProducts returns paginated favorite products',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (FavoriteProductModel as { find: (...args: unknown[]) => unknown }).find =
      () =>
        makeFavoriteFindChain([
          {
            product: makeProduct(),
          },
        ]);

    (
      FavoriteProductModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 1;

    const result = await userSocialService.getFavoriteProducts(
      userId,
      1,
      20,
      'en'
    );

    assert.equal(result.products.length, 1);
    assert.equal(result.products[0].name, 'Elegant Embroidered Abaya');
    assert.equal(result.products[0].currency, 'EGP');
    assert.deepEqual(result.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);

test(
  'addFavoriteProduct creates relation when product exists',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();
    let created = false;

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      FavoriteProductModel as { create: (...args: unknown[]) => unknown }
    ).create = async () => {
      created = true;
      return { _id: new Types.ObjectId() };
    };

    await userSocialService.addFavoriteProduct(userId, productId);

    assert.equal(created, true);
  })
);

test(
  'addFavoriteProduct throws 409 for duplicate favorites',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();

    (ProductModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: productId });

    (
      FavoriteProductModel as { create: (...args: unknown[]) => unknown }
    ).create = async () => {
      const duplicate = new Error('duplicate key') as Error & { code?: number };
      duplicate.code = 11000;
      throw duplicate;
    };

    await assert.rejects(
      () => userSocialService.addFavoriteProduct(userId, productId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 409);
        assert.equal(e.message, 'Product is already in your favorites.');
        return true;
      }
    );
  })
);

test(
  'removeFavoriteProduct throws 404 when relation does not exist',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const productId = new Types.ObjectId().toString();

    (
      FavoriteProductModel as {
        findOneAndDelete: (...args: unknown[]) => unknown;
      }
    ).findOneAndDelete = async () => null;

    await assert.rejects(
      () => userSocialService.removeFavoriteProduct(userId, productId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 404);
        assert.equal(e.message, 'Product is not in your favorites.');
        return true;
      }
    );
  })
);

test(
  'getFollowedBrands returns paginated followed brands',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();

    (FollowedBrandModel as { find: (...args: unknown[]) => unknown }).find =
      () =>
        makeFollowFindChain([
          {
            brand: makeBrand(),
          },
        ]);

    (
      FollowedBrandModel as {
        countDocuments: (...args: unknown[]) => unknown;
      }
    ).countDocuments = async () => 1;

    const result = await userSocialService.getFollowedBrands(
      userId,
      1,
      20,
      'en'
    );

    assert.equal(result.brands.length, 1);
    assert.equal(result.brands[0].name, 'Fashion House');
    assert.equal(result.brands[0].isFollowing, true);
    assert.deepEqual(result.pagination, {
      currentPage: 1,
      totalPages: 1,
      totalItems: 1,
      limit: 20,
    });
  })
);

test(
  'followBrand throws 409 for duplicate follows',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const brandId = new Types.ObjectId().toString();

    (BrandModel as { exists: (...args: unknown[]) => unknown }).exists =
      async () => ({ _id: brandId });

    (FollowedBrandModel as { create: (...args: unknown[]) => unknown }).create =
      async () => {
        const duplicate = new Error('duplicate key') as Error & {
          code?: number;
        };
        duplicate.code = 11000;
        throw duplicate;
      };

    await assert.rejects(
      () => userSocialService.followBrand(userId, brandId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 409);
        assert.equal(e.message, 'Brand is already followed.');
        return true;
      }
    );
  })
);

test(
  'unfollowBrand throws 404 when relation does not exist',
  withRestoredMocks(async () => {
    const userId = new Types.ObjectId().toString();
    const brandId = new Types.ObjectId().toString();

    (
      FollowedBrandModel as {
        findOneAndDelete: (...args: unknown[]) => unknown;
      }
    ).findOneAndDelete = async () => null;

    await assert.rejects(
      () => userSocialService.unfollowBrand(userId, brandId),
      error => {
        const e = error as { statusCode?: number; message?: string };
        assert.equal(e.statusCode, 404);
        assert.equal(e.message, 'Brand is not followed.');
        return true;
      }
    );
  })
);
