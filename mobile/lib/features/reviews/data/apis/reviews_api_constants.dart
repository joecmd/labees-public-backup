// API endpoints for product reviews
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T096)

class ReviewsApiConstants {
  static const String getProductReviews = '/products/{productId}/reviews';
  static const String getMyReviews = '/products/reviews/me';
  static const String submitReview = '/products/{productId}/reviews';
  static const String updateReview = '/products/{productId}/reviews/{reviewId}';
}
