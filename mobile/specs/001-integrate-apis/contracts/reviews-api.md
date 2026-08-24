# Contract: Product Reviews API

**Feature**: `001-integrate-apis` | **File**: `lib/features/product/data/apis/reviews_api_service.dart`

```dart
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ReviewsApiService {
  factory ReviewsApiService(Dio dio) = _ReviewsApiService;

  @GET(ReviewsApiConstants.getProductReviews)
  Future<ReviewsResponseModel> getProductReviews(
    @Path('productId') String productId,
    @Query('page') int page,
    @Query('limit') int limit,
    @Query('sort') String sort,
  );

  @POST(ReviewsApiConstants.submitReview)
  Future<ReviewCreatedResponseModel> submitReview(
    @Path('productId') String productId,
    @Body() SubmitReviewRequestModel body,
  );

  @PUT(ReviewsApiConstants.updateReview)
  Future<ReviewCreatedResponseModel> updateReview(
    @Path('productId') String productId,
    @Path('reviewId') String reviewId,
    @Body() UpdateReviewRequestModel body,
  );

  // Note: DELETE endpoint exists in the API but is not exposed in the app
  // (spec: users can only edit, not delete their reviews)
}
```

**Constants** (`lib/features/product/data/apis/reviews_api_constants.dart`):
```dart
class ReviewsApiConstants {
  static const String getProductReviews = '/products/{productId}/reviews';
  static const String submitReview      = '/products/{productId}/reviews';
  static const String updateReview      = '/products/{productId}/reviews/{reviewId}';
}
```

**Sort values**:
```dart
class ReviewSortValues {
  static const String newest        = 'newest';
  static const String highestRating = 'highest_rating';
  static const String lowestRating  = 'lowest_rating';
}
```

**Repository Interface** (`lib/features/product/domain/repos/reviews_repo.dart`):
```dart
abstract class ReviewsRepo {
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
```
