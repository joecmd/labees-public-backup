import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_list_item_model.dart';

part 'reviews_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ReviewsApiService {
  factory ReviewsApiService(Dio dio, {String baseUrl}) = _ReviewsApiService;

  @GET('/brands/{brandId}/reviews')
  Future<ReviewsApiResponse> getBrandReviews(
    @Path('brandId') String brandId, {
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('productId') String? productId,
    @Query('rating') int? rating,
    @Query('search') String? search,
  });

  @GET('/products/{productId}/reviews')
  Future<ReviewsApiResponse> getProductReviews(
    @Path('productId') String productId, {
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('rating') int? rating,
  });

  @DELETE('/products/{productId}/reviews/{reviewId}')
  Future<void> deleteReview(
    @Path('productId') String productId,
    @Path('reviewId') String reviewId,
  );
}
