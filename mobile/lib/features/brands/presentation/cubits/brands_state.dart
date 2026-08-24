import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_response_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/data/models/brand_products_response_model.dart';

part 'brands_state.freezed.dart';

@freezed
class BrandsState with _$BrandsState {
  const factory BrandsState.initial() = _Initial;

  // brand states
  const factory BrandsState.brandsLoading() = BrandsLoading;
  const factory BrandsState.brandsSuccess(AllBrandsResponseModel data) =
      BrandsSuccess;
  const factory BrandsState.brandsError(String message) = BrandsError;

  // brand products states
  const factory BrandsState.brandProductsLoading(String brandId) =
      BrandProductsLoading;
  const factory BrandsState.brandProductsSuccess(
    String brandId,
    BrandProductsResponseModel data,
  ) = BrandProductsSuccess;
  const factory BrandsState.brandProductsError(String brandId, String message) =
      BrandProductsError;

  // brand categories states
  const factory BrandsState.brandCategoriesLoading() = BrandCategoriesLoading;
  const factory BrandsState.brandCategoriesSuccess(
    BrandCategoriesResponseModel data,
  ) = BrandCategoriesSuccess;
  const factory BrandsState.brandCategoriesError(String message) =
      BrandCategoriesError;

  // brand category products states
  const factory BrandsState.brandCategoryProductsLoading(String categoryId) =
      BrandCategoryProductsLoading;
  const factory BrandsState.brandCategoryProductsSuccess(
    String categoryId,
    BrandCategoryProductsResponseModel data,
  ) = BrandCategoryProductsSuccess;
  const factory BrandsState.brandCategoryProductsError(
    String categoryId,
    String message,
  ) = BrandCategoryProductsError;

  // brand follow states (added in Phase 7 — US4)
  const factory BrandsState.followLoading(String brandId) = BrandsFollowLoading;
  const factory BrandsState.followSuccess(String brandId, bool isFollowing) =
      BrandsFollowSuccess;
  const factory BrandsState.followError(String brandId, String message) =
      BrandsFollowError;
}
