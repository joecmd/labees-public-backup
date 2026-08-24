import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/models/product_model.dart';
import 'package:labees/features/brands/data/models/all_brands_request_model.dart';
import 'package:labees/features/brands/domain/usecases/get_all_brands.dart';
import 'package:labees/features/home/data/models/all_products_request_model.dart';
import 'package:labees/features/home/data/repos/home_repository.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class HomeCubit extends SafeCubit<HomeState> {
  final HomeRepo homeRepo;
  final GetAllBrandsUsecase getAllBrandsUsecase;

  HomeCubit(this.homeRepo, this.getAllBrandsUsecase)
    : super(const HomeState.initial()) {
    exploreProductsPagingController.addPageRequestListener((pageKey) {
      // Carry the active category filter into every page request, otherwise
      // page 2+ silently drops the filter and mixes in unrelated products.
      loadExploreProducts(
        pageKey,
        10,
        categoryIds: [
          selectedParentCategoryId,
          selectedSubCategoryId,
        ].whereType<String>().toList(),
      );
    });
  }

  Future<void> loadInitialData() async {
    await Future.wait([
      loadBanners(),
      loadCategories(),
      loadExploreBrands(1, 10),
    ]);
  }

  @override
  Future<void> close() {
    bannerPageController.dispose();
    exploreProductsPagingController.dispose();
    return super.close();
  }

  // Banners
  final PageController bannerPageController = PageController();
  Future<void> loadBanners() async {
    emit(const HomeState.bannersLoading());

    final result = await homeRepo.getBanners();

    result.fold(
      (error) => emit(
        HomeState.bannersError(
          error.apiErrorModel.errorMessage ?? 'Failed to load banners',
        ),
      ),
      (response) {
        emit(HomeState.bannersLoaded(response.data!));
      },
    );
  }

  // Search
  static TextEditingController searchController = TextEditingController();
  static FocusNode searchFocusNode = FocusNode();
  Future<void> search(String query) async {
    if (query.isEmpty) {
      return;
    }

    emit(const HomeState.searchLoading());
    final result = await homeRepo.search(query);

    result.fold(
      (error) => emit(
        HomeState.searchError(
          error.apiErrorModel.errorMessage ?? 'Search failed',
        ),
      ),
      (response) {
        emit(HomeState.searchLoaded(response.data!));
      },
    );
  }

  // Categories
  String? selectedSubCategoryId;
  String? selectedParentCategoryId;
  bool onlyDiscounted = false;
  Future<void> loadCategories() async {
    emit(const HomeState.categoriesLoading());

    final result = await homeRepo.getCategories(separated: true);

    result.fold(
      (error) => emit(
        HomeState.categoriesError(
          error.apiErrorModel.errorMessage ?? 'Failed to load categories',
        ),
      ),
      (response) {
        emit(HomeState.categoriesLoaded(response.data!));
      },
    );
  }

  Future<void> selectCategory(
    List<CategoryModel> categories, {
    String? parentCategoryId,
    String? subCategoryId,
  }) async {
    selectedParentCategoryId = parentCategoryId;
    selectedSubCategoryId = subCategoryId;
    // Reset the pager to page 1; its listener re-reads the selected IDs above
    // and reloads the products with the new filter (single code path — avoids
    // a double page-1 fetch when the pager has already attached).
    exploreProductsPagingController.refresh();
    loadExploreBrands(
      1,
      10,
      categoryIds: [
        selectedParentCategoryId,
        selectedSubCategoryId,
      ].whereType<String>().toList(),
    );
  }

  // Explore Products
  PagingController<int, ProductModel> exploreProductsPagingController =
      PagingController<int, ProductModel>(firstPageKey: 1);
  Future<void> loadExploreProducts(
    int page,
    int limit, {
    List<String>? categoryIds,
  }) async {
    emit(const HomeState.exploreProductsLoading());

    final result = await homeRepo.getProducts(
      requestModel: AllProductsRequestModel(
        page: page,
        limit: limit,
        categoryIds: categoryIds,
      ),
    );

    result.fold(
      (error) {
        exploreProductsPagingController.error =
            error.apiErrorModel.errorMessage ?? 'Failed to load home products';
        emit(
          HomeState.exploreProductsError(
            error.apiErrorModel.errorMessage ?? 'Failed to load home products',
          ),
        );
      },
      (response) {
        if (page == 1) {
          exploreProductsPagingController.itemList = [];
        }
        final isLastPage = (response.data!.pagination!.totalPages ?? 1) <= page;
        final products = onlyDiscounted
            ? response.data!.products!
                  .where(
                    (product) =>
                        (product.discount ?? 0) > 0 &&
                        (product.price ?? product.originalPrice ?? 0) <
                            (product.originalPrice ?? 0),
                  )
                  .toList()
            : response.data!.products!;
        if (isLastPage) {
          exploreProductsPagingController.appendLastPage(products);
        } else {
          final nextPageKey = page + 1;
          exploreProductsPagingController.appendPage(products, nextPageKey);
        }
        emit(HomeState.exploreProductsLoaded(response.data!));
      },
    );
  }

  // Explore Brands
  Future<void> loadExploreBrands(
    int page,
    int limit, {
    List<String>? categoryIds,
  }) async {
    emit(const HomeState.exploreBrandsLoading());

    final result = await getAllBrandsUsecase.call(
      AllBrandsRequestModel(page: page, limit: limit, categoryIds: categoryIds),
    );

    result.fold(
      (error) => emit(
        HomeState.exploreBrandsError(
          error.apiErrorModel.errorMessage ?? 'Failed to load home brands',
        ),
      ),
      (response) {
        emit(HomeState.exploreBrandsLoaded(response.data!));
      },
    );
  }
}
