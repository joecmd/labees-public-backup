import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees/features/reviews/data/apis/reviews_api_constants.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';

part 'reviews_api_service.g.dart';

// API service for product reviews endpoints
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T097)

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ReviewsApiService {
  factory ReviewsApiService(Dio dio, {String baseUrl}) = _ReviewsApiService;

  @GET(ReviewsApiConstants.getMyReviews)
  Future<ReviewsResponseModel> getMyReviews({
    @Query('page') int? page,
    @Query('limit') int? limit,
  });

  @GET(ReviewsApiConstants.getProductReviews)
  Future<ReviewsResponseModel> getProductReviews(
    @Path('productId') String productId, {
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('sort') String? sort,
  });

  @POST(ReviewsApiConstants.submitReview)
  Future<ReviewCreatedResponseModel> submitReview(
    @Path('productId') String productId,
    @Body() SubmitReviewRequestModel body,
  );

  @PATCH(ReviewsApiConstants.updateReview)
  Future<ReviewCreatedResponseModel> updateReview(
    @Path('productId') String productId,
    @Path('reviewId') String reviewId,
    @Body() UpdateReviewRequestModel body,
  );
}
