import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';

// Use case for submitting a new product review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T108)

class SubmitReviewUsecase {
  final ReviewsRepo _repo;

  SubmitReviewUsecase(this._repo);

  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> call({
    required String productId,
    required SubmitReviewRequestModel body,
  }) =>
      _repo.submitReview(productId: productId, body: body);
}
