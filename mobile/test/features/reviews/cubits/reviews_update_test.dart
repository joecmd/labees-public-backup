import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/add_to_cart_response_model.dart';
import 'package:labees/features/cart/data/models/get_cart_response_model.dart';
import 'package:labees/features/cart/data/models/remove_cart_item_response_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_response_model.dart';
import 'package:labees/features/cart/domain/repos/cart_repo.dart';
import 'package:labees/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/update_cart_item_usecase.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart';
import 'package:labees/features/favorite/domain/repos/favorites_repo.dart';
import 'package:labees/features/favorite/domain/usecases/add_to_favorites_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/remove_from_favorites_usecase.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/domain/repos/product_repo.dart';
import 'package:labees/features/product/domain/usecases/get_product_details_usecase.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/reviews/data/models/review_created_response_model.dart';
import 'package:labees/features/reviews/data/models/reviews_response_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';
import 'package:labees/features/reviews/domain/repos/reviews_repo.dart';
import 'package:labees/features/reviews/domain/usecases/get_product_reviews_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/submit_review_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/update_review_usecase.dart';

UpdateReviewRequestModel? _capturedBody;
String? _capturedProductId;
String? _capturedReviewId;

class _CapturingReviewsRepo implements ReviewsRepo {
  final ReviewCreatedResponseModel result;

  _CapturingReviewsRepo({required this.result});

  @override
  Future<Either<ApiErrorModel, ReviewsResponseModel>> getMyReviews({
    required int page,
    required int limit,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, ReviewsResponseModel>> getProductReviews({
    required String productId,
    required int page,
    required int limit,
    required String sort,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> submitReview({
    required String productId,
    required SubmitReviewRequestModel body,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, ReviewCreatedResponseModel>> updateReview({
    required String productId,
    required String reviewId,
    required UpdateReviewRequestModel body,
  }) async {
    _capturedProductId = productId;
    _capturedReviewId = reviewId;
    _capturedBody = body;
    return Right(result);
  }
}

class _NullProductRepo implements ProductRepo {
  @override
  Future<Either<ApiErrorHandler, ProductEntity>> getProductDetails(
    String productId,
  ) => throw UnimplementedError();
}

class _NullCartRepo implements CartRepo {
  @override
  Future<Either<ApiErrorHandler, GetCartResponseModel>> getCart() =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, AddToCartResponseModel>> addToCart(
    AddToCartRequestModel request,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, UpdateCartItemResponseModel>> updateCartItem(
    String itemId,
    UpdateCartItemRequestModel request,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorHandler, RemoveCartItemResponseModel>> removeCartItem(
    String itemId,
  ) => throw UnimplementedError();
}

class _NullFavoritesRepo implements FavoritesRepo {
  @override
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>>
  getFavoriteProducts({required int page, required int limit}) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> addProductToFavorites(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, dynamic>> getFollowedBrands({
    required int page,
    required int limit,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> followBrand(String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> unfollowBrand(String id) =>
      throw UnimplementedError();
}

ProductCubit _makeCubit(_CapturingReviewsRepo reviewsRepo) {
  final nullFav = _NullFavoritesRepo();
  return ProductCubit(
    GetProductDetailsUsecase(_NullProductRepo()),
    AddToCartUsecase(_NullCartRepo()),
    UpdateCartItemUsecase(_NullCartRepo()),
    AddToFavoritesUsecase(nullFav),
    RemoveFromFavoritesUsecase(nullFav),
    GetProductReviewsUsecase(reviewsRepo),
    SubmitReviewUsecase(reviewsRepo),
    UpdateReviewUsecase(reviewsRepo),
  );
}

void main() {
  group('ProductCubit.updateReview — PATCH body includes title', () {
    late _CapturingReviewsRepo fakeRepo;
    late ProductCubit cubit;

    setUp(() {
      _capturedBody = null;
      _capturedProductId = null;
      _capturedReviewId = null;
      fakeRepo = _CapturingReviewsRepo(
        result: ReviewCreatedResponseModel(
          success: true,
          data: CreatedReviewModel(
            id: 'rev_1',
            rating: 4,
            title: 'Updated Title',
            comment: 'Updated comment',
            createdAt: DateTime(2026, 5, 16),
          ),
        ),
      );
      cubit = _makeCubit(fakeRepo);
    });

    tearDown(() => cubit.close());

    test('passes productId and reviewId to repo', () async {
      await cubit.updateReview(
        'prod_1',
        'rev_1',
        UpdateReviewRequestModel(title: 'Updated Title', rating: 4),
      );

      expect(_capturedProductId, 'prod_1');
      expect(_capturedReviewId, 'rev_1');
    });

    test('body includes title when changed', () async {
      await cubit.updateReview(
        'prod_1',
        'rev_1',
        UpdateReviewRequestModel(title: 'My New Title'),
      );

      expect(_capturedBody!.title, 'My New Title');
      expect(_capturedBody!.toJson()['title'], 'My New Title');
    });

    test('body can carry rating and comment independently', () async {
      await cubit.updateReview(
        'prod_1',
        'rev_1',
        UpdateReviewRequestModel(rating: 5, comment: 'Great!'),
      );

      expect(_capturedBody!.rating, 5);
      expect(_capturedBody!.comment, 'Great!');
    });

    test('emits updateSuccess after successful update', () async {
      await cubit.updateReview(
        'prod_1',
        'rev_1',
        UpdateReviewRequestModel(title: 'Title'),
      );

      expect(cubit.state, isA<ProductUpdateSuccess<dynamic>>());
    });
  });
}
