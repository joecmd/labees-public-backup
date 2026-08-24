import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';

// Use case for fetching product reviews with pagination and sorting
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T107)

class GetProductReviewsUsecase {
  final ReviewsRepo _repo;

  GetProductReviewsUsecase(this._repo);

  Future<Either<ApiErrorModel, ReviewsResponseModel>> call({
    required String productId,
    required int page,
    required int limit,
    required String sort,
  }) => _repo.getProductReviews(
    productId: productId,
    page: page,
    limit: limit,
    sort: sort,
  );
}
