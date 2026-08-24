import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/reviews/data/apis/reviews_api_service.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_list_item_model.dart';

class ReviewsRepoImpl {
  final ReviewsApiService _apiService;

  ReviewsRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, ReviewsApiResponse>> getBrandReviews(
    String brandId, {
    int? page,
    int? limit,
    String? productId,
    int? rating,
    String? search,
  }) async {
    try {
      final response = await _apiService.getBrandReviews(
        brandId,
        page: page,
        limit: limit,
        productId: productId,
        rating: rating,
        search: search,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ReviewsApiResponse>> getProductReviews(
    String productId, {
    int? page,
    int? limit,
    int? rating,
  }) async {
    // try {
    final response = await _apiService.getProductReviews(
      productId,
      page: page,
      limit: limit,
      rating: rating,
    );
    return Right(response);
    // } catch (e) {
    //   return Left(ApiErrorHandler.handle(e));
    // }
  }

  Future<Either<ApiErrorHandler, void>> deleteReview(
    String productId,
    String reviewId,
  ) async {
    try {
      await _apiService.deleteReview(productId, reviewId);
      return const Right(null);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
