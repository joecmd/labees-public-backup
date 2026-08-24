import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';

// Abstract repository for product reviews
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T105)

abstract class ReviewsRepo {
  Future<Either<ApiErrorModel, ReviewsResponseModel>> getMyReviews({
    required int page,
    required int limit,
  });

  Future<Either<ApiErrorModel, ReviewsResponseModel>> getProductReviews({
    required String productId,
    required int page,
    required int limit,
    required String sort,
  });

  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> submitReview({
    required String productId,
    required SubmitReviewRequestModel body,
  });

  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> updateReview({
    required String productId,
    required String reviewId,
    required UpdateReviewRequestModel body,
  });
}
