import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/reviews/data/apis/reviews_api_service.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';

// Repository implementation for product reviews
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T106)

class ReviewsRepoImpl implements ReviewsRepo {
  final ReviewsApiService _reviewsApiService;

  ReviewsRepoImpl(this._reviewsApiService);

  @override
  Future<Either<ApiErrorModel, ReviewsResponseModel>> getMyReviews({
    required int page,
    required int limit,
  }) async {
    try {
      return Right(
        await _reviewsApiService.getMyReviews(page: page, limit: limit),
      );
    } catch (error) {
      return Left(ApiErrorHandler.handle(error).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, ReviewsResponseModel>> getProductReviews({
    required String productId,
    required int page,
    required int limit,
    required String sort,
  }) async {
    try {
      final response = await _reviewsApiService.getProductReviews(
        productId,
        page: page,
        limit: limit,
        sort: sort,
      );
      return Right(response);
    } catch (e) {
      debugPrint(e.toString());
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> submitReview({
    required String productId,
    required SubmitReviewRequestModel body,
  }) async {
    try {
      final response = await _reviewsApiService.submitReview(productId, body);
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }

  @override
  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> updateReview({
    required String productId,
    required String reviewId,
    required UpdateReviewRequestModel body,
  }) async {
    try {
      final response = await _reviewsApiService.updateReview(
        productId,
        reviewId,
        body,
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e).apiErrorModel);
    }
  }
}
