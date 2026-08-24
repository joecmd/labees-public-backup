import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';

// Use case for updating an existing product review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T109)

class UpdateReviewUsecase {
  final ReviewsRepo _repo;

  UpdateReviewUsecase(this._repo);

  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> call({
    required String productId,
    required String reviewId,
    required UpdateReviewRequestModel body,
  }) =>
      _repo.updateReview(productId: productId, reviewId: reviewId, body: body);
}
