import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/review_summary_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';

part 'product_state.freezed.dart';

@freezed
class ProductState<T> with _$ProductState<T> {
  const factory ProductState.initial() = _ProductInitial;

  // Load Product
  const factory ProductState.loading() = ProductLoading;
  const factory ProductState.loaded(ProductEntity product) = ProductLoaded;
  const factory ProductState.error(String message) = ProductError;

  // Change Selected Variant
  const factory ProductState.changeVariant(ProductVariant variant) =
      ProductChangeVariant;

  // Add to Cart
  const factory ProductState.addingToCart() = ProductAddingToCart;
  const factory ProductState.addToCartSuccess(
    String message,
    CartSummaryModel summary,
  ) = ProductAddToCartSuccess;
  const factory ProductState.addToCartError(String message) =
      ProductAddToCartError;

  // Favorite Toggle (T074 - US3)
  const factory ProductState.favoriteLoading(String productId) =
      ProductFavoriteLoading;
  const factory ProductState.favoriteSuccess(
    String productId,
    bool isFavorite,
  ) = ProductFavoriteSuccess;
  const factory ProductState.favoriteError(String productId, String message) =
      ProductFavoriteError;

  // Guest tried a login-gated action (Stage 2.5) — the screen shows the nudge.
  const factory ProductState.requiresLogin() = ProductRequiresLogin;

  // Reviews (T110 - US5)
  const factory ProductState.reviewsSummaryLoaded(ReviewSummaryModel summary) =
      ProductReviewsSummaryLoaded;
  const factory ProductState.reviewsError(String message) = ProductReviewsError;
  const factory ProductState.submitLoading() = ProductSubmitLoading;
  const factory ProductState.submitSuccess(CreatedReviewModel review) =
      ProductSubmitSuccess;
  const factory ProductState.submitError(String message) = ProductSubmitError;
  const factory ProductState.updateLoading() = ProductUpdateLoading;
  const factory ProductState.updateSuccess() = ProductUpdateSuccess;
  const factory ProductState.updateError(String message) = ProductUpdateError;
}
