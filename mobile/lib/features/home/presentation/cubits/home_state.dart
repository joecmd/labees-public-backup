import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/features/brands/data/models/all_brands_response_model.dart';
import 'package:labees/features/home/data/models/all_categories_response_model.dart';
import 'package:labees/features/home/data/models/all_products_response_model.dart';
import 'package:labees/features/home/data/models/banner_model.dart';
import 'package:labees/features/home/data/models/search_response_model.dart';

part 'home_state.freezed.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;

  // Banners states
  const factory HomeState.bannersLoading() = HomeBannersLoading;
  const factory HomeState.bannersLoaded(List<BannerModel> banners) = HomeBannersLoaded;
  const factory HomeState.bannersError(String message) = HomeBannersError;

  // Search states
  const factory HomeState.searchLoading() = HomeSearchLoading;
  const factory HomeState.searchLoaded(SearchDataModel searchData) = HomeSearchLoaded;
  const factory HomeState.searchError(String message) = HomeSearchError;

  // Categories states
  const factory HomeState.categoriesLoading() = HomeCategoriesLoading;
  const factory HomeState.categoriesLoaded(AllCategoriesDataModel categoriesData) = HomeCategoriesLoaded;
  const factory HomeState.categoriesError(String message) = HomeCategoriesError;

  // Explore Products states
  const factory HomeState.exploreProductsLoading() = HomeExploreProductsLoading;
  const factory HomeState.exploreProductsLoaded(AllProductsDataModel productsData) = HomeExploreProductsLoaded;  
  const factory HomeState.exploreProductsError(String message) = HomeExploreProductsError;

  // Explore Brands states
  const factory HomeState.exploreBrandsLoading() = HomeExploreBrandsLoading;
  const factory HomeState.exploreBrandsLoaded(AllBrandsDataModel brandsData) = HomeExploreBrandsLoaded;  
  const factory HomeState.exploreBrandsError(String message) = HomeExploreBrandsError;
}