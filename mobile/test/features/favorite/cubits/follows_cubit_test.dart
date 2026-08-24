import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_request_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/data/models/brand_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';
import 'package:labees/features/brands/domain/repos/brands_repo.dart';
import 'package:labees/features/brands/domain/usecases/get_all_brands.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_products_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_product_usecase.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';
import 'package:labees/features/favorite/domain/usecases/follow_brand_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/get_followed_brands_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/unfollow_brand_usecase.dart';

String? _capturedBrandId;

class _CapturingFavoritesRepo implements FavoritesRepo {
  @override
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>>
      getFavoriteProducts({required int page, required int limit}) =>
          throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> addProductToFavorites(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, dynamic>> getFollowedBrands(
          {required int page, required int limit}) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> followBrand(String brandId) async {
    _capturedBrandId = brandId;
    return const Right(null);
  }

  @override
  Future<Either<ApiErrorModel, void>> unfollowBrand(String brandId) =>
      throw UnimplementedError();
}

class _NullBrandsRepo implements BrandsRepo {
  @override
  Future<Either<ApiErrorHandler, AllBrandsResponseModel>> getAllBrands(
          AllBrandsRequestModel r) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, BrandProductsResponseModel>> getBrandProducts(
          BrandProductsRequestModel r) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, BrandCategoriesResponseModel>>
      getBrandCategories(BrandCategoriesRequestModel r) =>
          throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, BrandCategoryProductsResponseModel>>
      getBrandCategoryProducts(BrandCategoryProductsRequestModel r) =>
          throw UnimplementedError();
}

BrandsCubit _makeCubit(_CapturingFavoritesRepo favRepo) {
  final nullBrands = _NullBrandsRepo();
  return BrandsCubit(
    GetAllBrandsUsecase(nullBrands),
    GetBrandProductUsecase(nullBrands),
    GetBrandCategoryUsecase(nullBrands),
    GetBrandCategoryProductsUsecase(nullBrands),
    FollowBrandUsecase(favRepo),
    UnfollowBrandUsecase(favRepo),
    GetFollowedBrandsUsecase(favRepo),
  );
}

void main() {
  group('BrandsCubit.followBrand — path param ID', () {
    late _CapturingFavoritesRepo fakeRepo;
    late BrandsCubit cubit;

    setUp(() {
      _capturedBrandId = null;
      fakeRepo = _CapturingFavoritesRepo();
      cubit = _makeCubit(fakeRepo);
    });

    tearDown(() => cubit.close());

    test('passes brandId to FavoritesRepo.followBrand — no extra body params',
        () async {
      await cubit.followBrand('brand_99');

      expect(_capturedBrandId, 'brand_99');
    });

    test('emits followSuccess(brandId, true) after follow', () async {
      await cubit.followBrand('brand_99');

      expect(cubit.state, isA<BrandsFollowSuccess>());
      final s = cubit.state as BrandsFollowSuccess;
      expect(s.brandId, 'brand_99');
      expect(s.isFollowing, isTrue);
    });
  });
}
