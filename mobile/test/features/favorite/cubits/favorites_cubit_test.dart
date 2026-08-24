import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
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

String? _capturedProductId;
bool? _capturedAdding;

class _CapturingFavoritesRepo implements FavoritesRepo {
  @override
  Future<Either<ApiErrorModel, FavoriteProductsResponseModel>>
  getFavoriteProducts({required int page, required int limit}) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> addProductToFavorites(
    String productId,
  ) async {
    _capturedProductId = productId;
    _capturedAdding = true;
    return const Right(null);
  }

  @override
  Future<Either<ApiErrorModel, void>> removeProductFromFavorites(
    String productId,
  ) async {
    _capturedProductId = productId;
    _capturedAdding = false;
    return const Right(null);
  }

  @override
  Future<Either<ApiErrorModel, dynamic>> getFollowedBrands({
    required int page,
    required int limit,
  }) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> followBrand(String brandId) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, void>> unfollowBrand(String brandId) =>
      throw UnimplementedError();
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

class _NullReviewsRepo implements ReviewsRepo {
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
  }) => throw UnimplementedError();
}

ProductCubit _makeCubit(_CapturingFavoritesRepo favRepo) {
  return ProductCubit(
    GetProductDetailsUsecase(_NullProductRepo()),
    AddToCartUsecase(_NullCartRepo()),
    UpdateCartItemUsecase(_NullCartRepo()),
    AddToFavoritesUsecase(favRepo),
    RemoveFromFavoritesUsecase(favRepo),
    GetProductReviewsUsecase(_NullReviewsRepo()),
    SubmitReviewUsecase(_NullReviewsRepo()),
    UpdateReviewUsecase(_NullReviewsRepo()),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
          if (call.method == 'read') return 'test-token';
          return null;
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  group('ProductCubit.toggleFavorite — addProductToFavorites path', () {
    late _CapturingFavoritesRepo fakeRepo;
    late ProductCubit cubit;

    setUp(() {
      _capturedProductId = null;
      _capturedAdding = null;
      fakeRepo = _CapturingFavoritesRepo();
      cubit = _makeCubit(fakeRepo);
    });

    tearDown(() => cubit.close());

    test(
      'calls addProductToFavorites with the product id — no extra body params',
      () async {
        await cubit.toggleFavorite('prod_42', false);

        expect(_capturedProductId, 'prod_42');
        expect(_capturedAdding, isTrue);
      },
    );

    test('emits favoriteSuccess(productId, true) after add', () async {
      await cubit.toggleFavorite('prod_42', false);

      expect(cubit.state, isA<ProductFavoriteSuccess<dynamic>>());
      final s = cubit.state as ProductFavoriteSuccess<dynamic>;
      expect(s.productId, 'prod_42');
      expect(s.isFavorite, isTrue);
    });

    test('calls removeProductFromFavorites when currently favorite', () async {
      await cubit.toggleFavorite('prod_42', true);

      expect(_capturedProductId, 'prod_42');
      expect(_capturedAdding, isFalse);
    });
  });
}
