import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees_dashboard/features/products/data/repos/products_repo_impl.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_list_item_model.dart';
import 'package:labees_dashboard/features/reviews/data/repos/reviews_repo_impl.dart';
import 'package:labees_dashboard/features/reviews/presentation/cubits/reviews_state.dart';
import 'package:labees_dashboard/features/vendor/data/services/brand_service.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ReviewsCubit extends Cubit<ReviewsState> {
  final ReviewsRepoImpl _repo;
  final BrandService _brandService;
  final ProductsRepoImpl _productsRepo;

  static const int _pageSize = 20;

  // Brand-level reviews paging controller (used by ProductsReviewsScreen)
  final PagingController<int, ReviewListItemModel> brandReviewsPagingController =
      PagingController(firstPageKey: 1);

  // Product-level reviews paging controller (used by ProductReviewDetailScreen)
  final PagingController<int, ReviewListItemModel> productReviewsPagingController =
      PagingController(firstPageKey: 1);

  String? _activeProductId;
  int? _activeRating;
  String? _activeSearch;
  String? _activeProductIdForProductReviews;
  int? _activeProductRating;

  int _reviewsProductsPage = 1;
  int _reviewsProductsTotalPages = 1;
  String? _reviewsProductsSearch;
  // FR-043: rating filter on the products list (null = All Reviews).
  int? _reviewsProductsRating;

  int? get reviewsProductsRating => _reviewsProductsRating;

  int get reviewsProductsPage => _reviewsProductsPage;
  int get reviewsProductsTotalPages => _reviewsProductsTotalPages;

  ReviewsCubit(this._repo, this._brandService, this._productsRepo)
      : super(const ReviewsState.initial()) {
    brandReviewsPagingController.addPageRequestListener(_fetchBrandReviewsPage);
    productReviewsPagingController.addPageRequestListener(
      _fetchProductReviewsPage,
    );
  }

  // — Brand Reviews —

  Future<void> _fetchBrandReviewsPage(int pageKey) async {
    final brandId = await _brandService.ensureBrandId();
    if (brandId == null) {
      brandReviewsPagingController.error = 'Brand not initialised';
      return;
    }

    final result = await _repo.getBrandReviews(
      brandId,
      page: pageKey,
      limit: _pageSize,
      productId: _activeProductId,
      rating: _activeRating,
      search: _activeSearch,
    );

    result.fold(
      (error) {
        if (pageKey == 1) {
          emit(
            ReviewsState.brandReviewsSummaryError(
              message:
                  error.apiErrorModel.errorMessage ?? 'Failed to load reviews',
            ),
          );
        }
        brandReviewsPagingController.error =
            error.apiErrorModel.errorMessage ?? 'Failed to load reviews';
      },
      (response) {
        final data = response.data;
        if (data == null) {
          brandReviewsPagingController.appendLastPage([]);
          return;
        }

        // On first page, emit summary state from the same response
        if (pageKey == 1 && data.summary != null) {
          emit(ReviewsState.brandReviewsSummarySuccess(data.summary!));
        }

        final reviews = data.reviews ?? [];
        final pagination = data.pagination;
        final isLastPage =
            (pagination?.currentPage ?? pageKey) >=
            (pagination?.totalPages ?? 1);

        if (isLastPage) {
          brandReviewsPagingController.appendLastPage(reviews);
        } else {
          brandReviewsPagingController.appendPage(reviews, pageKey + 1);
        }
      },
    );
  }

  /// Updates active filters and triggers a fresh brand reviews page load.
  /// buildWhen: listen for brandReviewsSummary states.
  void loadBrandReviews({String? productId, int? rating, String? search}) {
    _activeProductId = productId;
    _activeRating = rating;
    _activeSearch = search;
    emit(const ReviewsState.brandReviewsSummaryLoading());
    brandReviewsPagingController.refresh();
  }

  // — Product Reviews —

  Future<void> _fetchProductReviewsPage(int pageKey) async {
    final productId = _activeProductIdForProductReviews;
    if (productId == null) {
      productReviewsPagingController.error = 'Product ID not set';
      return;
    }

    final result = await _repo.getProductReviews(
      productId,
      page: pageKey,
      limit: _pageSize,
      rating: _activeProductRating,
    );

    result.fold(
      (error) {
        if (pageKey == 1) {
          emit(
            ReviewsState.productReviewsSummaryError(
              message:
                  error.apiErrorModel.errorMessage ?? 'Failed to load reviews',
            ),
          );
        }
        productReviewsPagingController.error =
            error.apiErrorModel.errorMessage ?? 'Failed to load reviews';
      },
      (response) {
        final data = response.data;
        if (data == null) {
          productReviewsPagingController.appendLastPage([]);
          return;
        }

        // On first page, emit summary state from the same response
        if (pageKey == 1 && data.summary != null) {
          emit(ReviewsState.productReviewsSummarySuccess(data.summary!));
        }

        final reviews = data.reviews ?? [];
        final pagination = data.pagination;
        final isLastPage =
            (pagination?.currentPage ?? pageKey) >=
            (pagination?.totalPages ?? 1);

        if (isLastPage) {
          productReviewsPagingController.appendLastPage(reviews);
        } else {
          productReviewsPagingController.appendPage(reviews, pageKey + 1);
        }
      },
    );
  }

  /// Sets the product ID and triggers a fresh product reviews page load.
  /// buildWhen: listen for productReviewsSummary states.
  void loadProductReviews(String productId) {
    _activeProductIdForProductReviews = productId;
    emit(const ReviewsState.productReviewsSummaryLoading());
    productReviewsPagingController.refresh();
  }

  // — Products for Reviews screen —

  Future<void> loadProductsForReviews(int page, {String? search}) async {
    if (search != null) {
      _reviewsProductsSearch = search.isEmpty ? null : search;
    }
    _reviewsProductsPage = page;
    emit(const ReviewsState.reviewsProductsLoading());
    final brandId = await _brandService.ensureBrandId();
    final result = await _productsRepo.getProducts(
      brandId: brandId,
      page: page,
      limit: _pageSize,
      search: _reviewsProductsSearch,
      rating: _reviewsProductsRating,
    );
    result.fold(
      (error) => emit(ReviewsState.reviewsProductsError(
        message: error.apiErrorModel.errorMessage ?? 'Failed to load products',
      )),
      (data) {
        _reviewsProductsTotalPages = data.pagination?.totalPages ?? 1;
        emit(ReviewsState.reviewsProductsSuccess(data.products, data));
      },
    );
  }

  void applyProductRatingFilter(int? rating) {
    _activeProductRating = rating;
    emit(const ReviewsState.productReviewsSummaryLoading());
    productReviewsPagingController.refresh();
  }

  /// FR-043: rating filter for the products-list (reviews) screen. Reloads page
  /// 1 with the selected rating (null = All Reviews) via the products endpoint.
  void applyReviewsRatingFilter(int? rating) {
    _reviewsProductsRating = rating;
    loadProductsForReviews(1);
  }

  // — Delete Review —

  /// listenWhen: listen for delete states to show AppNotifications.
  Future<void> deleteReview(String productId, String reviewId) async {
    emit(const ReviewsState.deleteLoading());

    final result = await _repo.deleteReview(productId, reviewId);

    result.fold(
      (error) => emit(
        ReviewsState.deleteError(
          message:
              error.apiErrorModel.errorMessage ?? 'Failed to delete review',
        ),
      ),
      (_) => emit(const ReviewsState.deleteSuccess()),
    );
  }

  @override
  Future<void> close() {
    brandReviewsPagingController.dispose();
    productReviewsPagingController.dispose();
    return super.close();
  }
}
