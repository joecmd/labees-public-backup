import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/data/models/brand_categories_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_products_request_model.dart';
import 'package:labees/features/brands/data/models/brand_category_products_response_model.dart';
import 'package:labees/features/brands/domain/usecases/get_all_brands.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_products_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_category_usecase.dart';
import 'package:labees/features/brands/domain/usecases/get_brand_product_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/follow_brand_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/unfollow_brand_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/get_followed_brands_usecase.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';

class BrandsCubit extends SafeCubit<BrandsState> {
  final GetAllBrandsUsecase getAllBrandsUsecase;
  final GetBrandProductUsecase getBrandProductUsecase;
  final GetBrandCategoryUsecase getBrandCategoryUsecase;
  final GetBrandCategoryProductsUsecase getBrandCategoryProductsUsecase;
  final FollowBrandUsecase followBrandUsecase;
  final UnfollowBrandUsecase unfollowBrandUsecase;
  final GetFollowedBrandsUsecase getFollowedBrandsUsecase;

  BrandsCubit(
    this.getAllBrandsUsecase,
    this.getBrandProductUsecase,
    this.getBrandCategoryUsecase,
    this.getBrandCategoryProductsUsecase,
    this.followBrandUsecase,
    this.unfollowBrandUsecase,
    this.getFollowedBrandsUsecase,
  ) : super(const BrandsState.initial());

  // Example method to get brands
  void getAllBrands() async {
    emit(const BrandsState.brandsLoading());
    final result = await getAllBrandsUsecase.call(
      AllBrandsRequestModel(page: 1, limit: 10, sort: SortBy.asc),
    );

    result.fold(
      (error) => emit(
        BrandsState.brandsError(
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(BrandsState.brandsSuccess(data)),
    );
  }

  void getShownBrandsProducts(String brandId) async {
    emit(BrandsState.brandProductsLoading(brandId));
    final result = await getBrandProductUsecase.call(
      BrandProductsRequestModel(brandId: brandId),
    );
    result.fold(
      (error) => emit(
        BrandsState.brandProductsError(
          brandId,
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(BrandsState.brandProductsSuccess(brandId, data)),
    );
  }

  void getBrandCategories(String brandId) async {
    emit(BrandsState.brandCategoriesLoading());
    final result = await getBrandCategoryUsecase.call(
      BrandCategoriesRequestModel(brandId: brandId),
    );
    result.fold(
      (error) => emit(
        BrandsState.brandCategoriesError(
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(BrandsState.brandCategoriesSuccess(data)),
    );
  }

  void getBrandCategoryProducts(String categoryId) async {
    emit(BrandsState.brandCategoryProductsLoading(categoryId));
    final result = await getBrandCategoryProductsUsecase.call(
      BrandCategoryProductsRequestModel(categoryId: categoryId),
    );
    result.fold(
      (error) => emit(
        BrandsState.brandCategoryProductsError(
          categoryId,
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) =>
          emit(BrandsState.brandCategoryProductsSuccess(categoryId, data)),
    );
  }

  /// Brand-scoped products for one category tab on the brand profile.
  /// Uses /brands/:id/products?categoryId=... so a store shows only ITS OWN
  /// products (the category endpoint returned every brand's products).
  void getProductsForBrandCategory(String brandId, String categoryId) async {
    emit(BrandsState.brandCategoryProductsLoading(categoryId));
    final result = await getBrandProductUsecase.call(
      BrandProductsRequestModel(brandId: brandId, categoryId: categoryId),
    );
    result.fold(
      (error) => emit(
        BrandsState.brandCategoryProductsError(
          categoryId,
          error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(
        BrandsState.brandCategoryProductsSuccess(
          categoryId,
          // Adapt the brand-products response into the shape the tab renders
          // (same underlying fields, different wrapper class).
          BrandCategoryProductsResponseModel(
            success: data.success ?? true,
            data: BrandCategoryProductsData(
              products: data.data?.products,
              pagination: data.data?.pagination,
            ),
          ),
        ),
      ),
    );
  }

  /// Resolve the real follow state for a brand on the profile screen.
  ///
  /// The brand payload the profile is opened with has no `isFollowing` flag,
  /// so the follow button would otherwise always start as "Follow". This
  /// fetches the user's followed brands and, if this brand is among them,
  /// emits followSuccess(brandId, true) — the same state BrandFollowButton
  /// already listens to — so the button shows "Following" on load. Silent on
  /// failure / guests (button just stays "Follow").
  Future<void> checkIfFollowing(String brandId) async {
    if (!await SharedPrefHelper.isLoggedIn()) return;
    final result = await getFollowedBrandsUsecase.call(page: 1, limit: 100);
    result.fold((_) {}, (response) {
      try {
        final bool isFollowing = (response.data.brands as List).any(
          (b) => b.id == brandId && (b.isFollowing == true),
        );
        if (isFollowing) {
          emit(BrandsState.followSuccess(brandId, true));
        }
      } catch (_) {
        // Defensive: unexpected response shape — leave button as "Follow".
      }
    });
  }

  /// Follow a brand
  /// Emits followLoading(brandId) → followSuccess(brandId, true) or followError(brandId, message)
  Future<void> followBrand(String brandId) async {
    emit(BrandsState.followLoading(brandId));
    final result = await followBrandUsecase.call(brandId);
    result.fold(
      (error) => emit(
        BrandsState.followError(
          brandId,
          error.errorMessage ?? 'Failed to follow brand',
        ),
      ),
      (_) => emit(BrandsState.followSuccess(brandId, true)),
    );
  }

  /// Unfollow a brand
  /// Emits followLoading(brandId) → followSuccess(brandId, false) or followError(brandId, message)
  Future<void> unfollowBrand(String brandId) async {
    emit(BrandsState.followLoading(brandId));
    final result = await unfollowBrandUsecase.call(brandId);
    result.fold(
      (error) => emit(
        BrandsState.followError(
          brandId,
          error.errorMessage ?? 'Failed to unfollow brand',
        ),
      ),
      (_) => emit(BrandsState.followSuccess(brandId, false)),
    );
  }
}
