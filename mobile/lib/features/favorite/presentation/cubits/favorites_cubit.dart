import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees/features/favorite/data/models/favorite_product_model.dart';
import 'package:labees/features/favorite/data/models/followed_brands_response_model.dart';
import 'package:labees/features/favorite/domain/usecases/get_favorite_products_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/get_followed_brands_usecase.dart';
import 'package:labees/features/favorite/presentation/cubits/favorites_state.dart';

// Cubit for managing favorites (products and brands)
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T064)
// Extended in Phase 7 - User Story 4: View & Manage Followed Brands

const _pageSize = 10;

class FavoritesCubit extends SafeCubit<FavoritesState> {
  final GetFavoriteProductsUsecase _getFavoriteProductsUsecase;
  final GetFollowedBrandsUsecase _getFollowedBrandsUsecase;

  late final PagingController<int, FavoriteProductModel>
  productsPagingController;

  late final PagingController<int, FollowedBrandModel> brandsPagingController;

  FavoritesCubit(
    this._getFavoriteProductsUsecase,
    this._getFollowedBrandsUsecase,
  ) : super(const FavoritesState.initial()) {
    _initProductsPagingController();
    _initBrandsPagingController();
  }

  void _initProductsPagingController() {
    productsPagingController = PagingController<int, FavoriteProductModel>(
      firstPageKey: 1,
    );
    productsPagingController.addPageRequestListener((pageKey) {
      fetchFavoriteProductsPage(pageKey);
    });
  }

  void _initBrandsPagingController() {
    brandsPagingController = PagingController<int, FollowedBrandModel>(
      firstPageKey: 1,
    );
    brandsPagingController.addPageRequestListener((pageKey) {
      fetchFollowedBrandsPage(pageKey);
    });
  }

  /// Fetch a single page of favorite products
  Future<void> fetchFavoriteProductsPage(int pageKey) async {
    try {
      final result = await _getFavoriteProductsUsecase(
        page: pageKey,
        limit: _pageSize,
      );

      result.fold(
        (error) {
          productsPagingController.error = error;
          emit(
            FavoritesState.productsError(
              error.errorMessage ?? 'Failed to load favorites',
            ),
          );
        },
        (response) {
          final isLastPage = response.data.products.length < _pageSize;
          if (isLastPage) {
            productsPagingController.appendLastPage(response.data.products);
          } else {
            final nextPageKey = pageKey + 1;
            productsPagingController.appendPage(
              response.data.products,
              nextPageKey,
            );
          }
        },
      );
    } catch (error) {
      productsPagingController.error = error;
      emit(FavoritesState.productsError('Failed to load favorites'));
    }
  }

  /// Fetch a single page of followed brands
  Future<void> fetchFollowedBrandsPage(int pageKey) async {
    try {
      final result = await _getFollowedBrandsUsecase(
        page: pageKey,
        limit: _pageSize,
      );

      result.fold(
        (error) {
          brandsPagingController.error = error;
          emit(
            FavoritesState.brandsError(
              error.errorMessage ?? 'Failed to load followed brands',
            ),
          );
        },
        (response) {
          final isLastPage = response.data.brands.length < _pageSize;
          if (isLastPage) {
            brandsPagingController.appendLastPage(response.data.brands);
          } else {
            final nextPageKey = pageKey + 1;
            brandsPagingController.appendPage(
              response.data.brands,
              nextPageKey,
            );
          }
        },
      );
    } catch (error) {
      brandsPagingController.error = error;
      emit(FavoritesState.brandsError('Failed to load followed brands'));
    }
  }

  @override
  Future<void> close() async {
    productsPagingController.dispose();
    brandsPagingController.dispose();
    await super.close();
  }
}
