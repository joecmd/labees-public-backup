import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_summary_model.dart';

part 'reviews_state.freezed.dart';

@freezed
sealed class ReviewsState with _$ReviewsState {
  const factory ReviewsState.initial() = _Initial;

  // — Brand Reviews Summary (emitted on first-page brand-reviews load) —
  const factory ReviewsState.brandReviewsSummaryLoading() =
      BrandReviewsSummaryLoading;
  const factory ReviewsState.brandReviewsSummarySuccess(
    ReviewSummaryModel summary,
  ) = BrandReviewsSummarySuccess;
  const factory ReviewsState.brandReviewsSummaryError({
    required String message,
  }) = BrandReviewsSummaryError;

  // — Product Reviews Summary (emitted on first-page product-reviews load) —
  const factory ReviewsState.productReviewsSummaryLoading() =
      ProductReviewsSummaryLoading;
  const factory ReviewsState.productReviewsSummarySuccess(
    ReviewSummaryModel summary,
  ) = ProductReviewsSummarySuccess;
  const factory ReviewsState.productReviewsSummaryError({
    required String message,
  }) = ProductReviewsSummaryError;

  // — Products list for Reviews screen (AppTable, server-side search) —
  const factory ReviewsState.reviewsProductsLoading() = ReviewsProductsLoading;
  const factory ReviewsState.reviewsProductsSuccess(
    List<ProductListItem> products,
    ProductsListData data,
  ) = ReviewsProductsSuccess;
  const factory ReviewsState.reviewsProductsError({required String message}) =
      ReviewsProductsError;

  // — Delete Review —
  const factory ReviewsState.deleteLoading() = DeleteReviewLoading;
  const factory ReviewsState.deleteSuccess() = DeleteReviewSuccess;
  const factory ReviewsState.deleteError({required String message}) =
      DeleteReviewError;
}
