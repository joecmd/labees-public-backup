import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/services/fashion_interaction_service.dart';
import 'package:labees/features/cart/data/guest_cart_store.dart';
import 'package:labees/features/cart/data/models/add_to_cart_request_model.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';
import 'package:labees/features/cart/data/models/update_cart_item_request_model.dart';
import 'package:labees/core/helpers/product_pricing.dart';
import 'package:labees/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:labees/features/cart/domain/usecases/update_cart_item_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/add_to_favorites_usecase.dart';
import 'package:labees/features/favorite/domain/usecases/remove_from_favorites_usecase.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/domain/usecases/get_product_details_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/get_product_reviews_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/submit_review_usecase.dart';
import 'package:labees/features/reviews/domain/usecases/update_review_usecase.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/reviews/data/models/review_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';

class ProductCubit extends SafeCubit<ProductState> {
  final GetProductDetailsUsecase getProductDetailsUsecase;
  final AddToCartUsecase addToCartUsecase;
  final UpdateCartItemUsecase updateCartItemUsecase;
  final AddToFavoritesUsecase addToFavoritesUsecase;
  final RemoveFromFavoritesUsecase removeFromFavoritesUsecase;
  final GetProductReviewsUsecase getProductReviewsUsecase;
  final SubmitReviewUsecase submitReviewUsecase;
  final UpdateReviewUsecase updateReviewUsecase;

  late final PagingController<int, ReviewModel> reviewsPagingController;
  String _currentSort = 'newest';

  ProductCubit(
    this.getProductDetailsUsecase,
    this.addToCartUsecase,
    this.updateCartItemUsecase,
    this.addToFavoritesUsecase,
    this.removeFromFavoritesUsecase,
    this.getProductReviewsUsecase,
    this.submitReviewUsecase,
    this.updateReviewUsecase,
  ) : super(const ProductState.initial()) {
    _initReviewsPagingController();
  }

  void _initReviewsPagingController() {
    reviewsPagingController = PagingController<int, ReviewModel>(
      firstPageKey: 1,
    );
    reviewsPagingController.addPageRequestListener((pageKey) {
      if (currentProduct != null) {
        fetchReviewsPage(currentProduct!.id, pageKey);
      }
    });
  }

  ProductVariant? selectedVariant;
  ProductEntity? currentProduct;
  String? _activeCartItemId;
  String? _activeCartProductId;
  int? _activeCartVariantIndex;
  bool _activeCartIsGuest = false;
  int? _activeCartQuantity;
  int? _confirmedCartQuantity;
  Future<void> _quantityUpdateQueue = Future<void>.value();

  int? get _selectedVariantIndex {
    final product = currentProduct;
    final variant = selectedVariant;
    if (product == null || variant == null) return null;
    final index = product.variants.indexOf(variant);
    return index < 0 ? null : index;
  }

  bool get canUpdateCurrentCartLine {
    final product = currentProduct;
    if (product == null || product.madeToOrder || _activeCartQuantity == null) {
      return false;
    }
    return _activeCartProductId == product.id &&
        _activeCartVariantIndex == _selectedVariantIndex &&
        (_activeCartIsGuest || _activeCartItemId != null);
  }

  int? get currentCartQuantity =>
      canUpdateCurrentCartLine ? _activeCartQuantity : null;

  void loadProduct(String productId) async {
    emit(const ProductState.loading());
    final result = await getProductDetailsUsecase.call(productId);
    result.fold(
      (error) => emit(
        ProductState.error(error.apiErrorModel.errorMessage ?? 'Unknown error'),
      ),
      (product) {
        currentProduct = product;
        selectedVariant = product.variants.isEmpty
            ? null
            : product.variants.first;
        emit(ProductState.loaded(product));
        unawaited(
          FashionInteractionService.instance.track(
            'product_view',
            productId: product.id,
            brandId: product.brand.id,
            sourceSurface: 'product_detail',
          ),
        );
      },
    );
  }

  void changeSelectedVariant(ProductVariant newSelectedVariant) {
    selectedVariant = newSelectedVariant;
    emit(ProductState.changeVariant(selectedVariant!));
    final productId = currentProduct?.id;
    if (productId != null) {
      unawaited(
        FashionInteractionService.instance.track(
          'color_select',
          productId: productId,
          selectedColor:
              newSelectedVariant.colorName ?? newSelectedVariant.color,
          sourceSurface: 'product_detail',
        ),
      );
      unawaited(
        FashionInteractionService.instance.track(
          'size_select',
          productId: productId,
          selectedSize: newSelectedVariant.size,
          sourceSurface: 'product_detail',
        ),
      );
    }
  }

  void addToCart(int quantity, {CartMeasurementsModel? measurements}) async {
    final product = currentProduct;
    final variant = selectedVariant;
    if (product == null || (product.variants.isNotEmpty && variant == null)) {
      emit(const ProductState.addToCartError('Please select a variant'));
      return;
    }

    if (product.madeToOrder) {
      final hasMissingValue =
          measurements == null ||
          product.measurementFields.isEmpty ||
          product.measurementFields.any(
            (field) => measurements.values[field]?.trim().isEmpty ?? true,
          );
      if (hasMissingValue) {
        emit(
          ProductState.addToCartError(LocaleKeys.measurements_required.tr()),
        );
        return;
      }
    }

    // Find the variant index
    final variantIndex = variant == null
        ? null
        : product.variants.indexOf(variant);
    final measurementsValue = product.madeToOrder ? measurements : null;

    emit(const ProductState.addingToCart());

    // Guest (Stage 2.5): add to the LOCAL cart — no login required. Items merge
    // into the account cart on login. Backend path only for authenticated users.
    if (!await SharedPrefHelper.isLoggedIn()) {
      final summary = await GuestCartStore.instance.addItem(
        productId: product.id,
        variantIndex: variantIndex,
        quantity: quantity,
        unitPrice: effectiveProductPrice(product, variant?.price),
        measurements: measurementsValue,
      );
      if (!product.madeToOrder) {
        GuestCartItem? matchingItem;
        for (final item in await GuestCartStore.instance.load()) {
          if (item.measurements == null &&
              item.productId == product.id &&
              item.variantIndex == variantIndex) {
            matchingItem = item;
            break;
          }
        }
        _activateCartLine(
          productId: product.id,
          variantIndex: variantIndex,
          quantity: matchingItem?.quantity ?? quantity,
          isGuest: true,
        );
      }
      emit(
        ProductState.addToCartSuccess(
          'Item added to cart',
          CartSummaryModel(
            totalItems: summary.totalItems,
            grandTotal: summary.grandTotal,
          ),
        ),
      );
      unawaited(
        FashionInteractionService.instance.track(
          'add_to_cart',
          productId: product.id,
          brandId: product.brand.id,
          selectedColor: variant?.colorName ?? variant?.color,
          selectedSize: variant?.size,
          sourceSurface: 'product_detail',
        ),
      );
      return;
    }

    final result = await addToCartUsecase.call(
      AddToCartRequestModel(
        productId: product.id,
        variantIndex: variantIndex,
        quantity: quantity,
        measurements: measurementsValue,
      ),
    );

    result.fold(
      (error) => emit(
        ProductState.addToCartError(
          error.apiErrorModel.errorMessage ?? 'Failed to add to cart',
        ),
      ),
      (response) {
        final addedItem = response.data?.item;
        if (!product.madeToOrder && addedItem != null) {
          _activateCartLine(
            productId: product.id,
            variantIndex: variantIndex,
            quantity: addedItem.quantity ?? quantity,
            itemId: addedItem.id,
          );
        }
        emit(
          ProductState.addToCartSuccess(
            response.message ?? 'Item added to cart successfully',
            response.data?.cartSummary ?? CartSummaryModel(),
          ),
        );
        unawaited(
          FashionInteractionService.instance.track(
            'add_to_cart',
            productId: product.id,
            brandId: product.brand.id,
            selectedColor: variant?.colorName ?? variant?.color,
            selectedSize: variant?.size,
            sourceSurface: 'product_detail',
          ),
        );
      },
    );
  }

  void _activateCartLine({
    required String productId,
    required int? variantIndex,
    required int quantity,
    String? itemId,
    bool isGuest = false,
  }) {
    _activeCartProductId = productId;
    _activeCartVariantIndex = variantIndex;
    _activeCartQuantity = quantity;
    _confirmedCartQuantity = quantity;
    _activeCartItemId = itemId;
    _activeCartIsGuest = isGuest;
  }

  /// After the first successful add, quantity changes on the product page are
  /// live cart updates. Requests are serialized so rapid taps cannot arrive at
  /// the backend out of order and leave the cart at an older quantity.
  void updateCartQuantity(int quantity) {
    if (!canUpdateCurrentCartLine || quantity < 1) return;
    final productId = _activeCartProductId!;
    final variantIndex = _activeCartVariantIndex;
    final itemId = _activeCartItemId;
    final isGuest = _activeCartIsGuest;
    // Keep the latest tap visible while earlier serialized requests finish.
    // Intermediate responses must not make 1 -> 2 -> 3 jump back to 2.
    _activeCartQuantity = quantity;
    _quantityUpdateQueue = _quantityUpdateQueue.then((_) async {
      if (isGuest) {
        await GuestCartStore.instance.updateQuantity(
          productId: productId,
          variantIndex: variantIndex,
          quantity: quantity,
        );
        final items = await GuestCartStore.instance.load();
        _confirmedCartQuantity = quantity;
        emit(
          ProductState.addToCartSuccess(
            'Cart quantity updated',
            CartSummaryModel(
              totalItems: items.fold<int>(
                0,
                (sum, item) => sum + item.quantity,
              ),
              grandTotal: items.fold<double>(
                0,
                (sum, item) => sum + item.quantity * item.unitPrice,
              ),
            ),
          ),
        );
        return;
      }

      if (itemId == null) return;
      final result = await updateCartItemUsecase.call(
        itemId,
        UpdateCartItemRequestModel(quantity: quantity),
      );
      result.fold(
        (error) {
          if (_activeCartQuantity == quantity) {
            _activeCartQuantity = _confirmedCartQuantity;
          }
          emit(
            ProductState.addToCartError(
              error.apiErrorModel.errorMessage ??
                  'Failed to update cart quantity',
            ),
          );
        },
        (response) {
          final updatedItem = response.data?.item;
          if (updatedItem != null &&
              _activeCartItemId == itemId &&
              _activeCartProductId == productId &&
              _activeCartVariantIndex == variantIndex) {
            _confirmedCartQuantity = updatedItem.quantity;
            if (_activeCartQuantity == quantity) {
              _activeCartQuantity = updatedItem.quantity;
            }
          }
          emit(
            ProductState.addToCartSuccess(
              response.message ?? 'Cart quantity updated',
              response.data?.cartSummary ?? CartSummaryModel(),
            ),
          );
        },
      );
    });
  }

  /// Toggle favorite status for current product (T075 - US3)
  Future<void> toggleFavorite(String productId, bool currentlyFavorite) async {
    // Favorites are account-scoped (Stage 2.5): a guest must sign in first.
    if (!await SharedPrefHelper.isLoggedIn()) {
      emit(const ProductState.requiresLogin());
      return;
    }

    emit(ProductState.favoriteLoading(productId));

    final result = currentlyFavorite
        ? await removeFromFavoritesUsecase(productId)
        : await addToFavoritesUsecase(productId);

    result.fold(
      (error) => emit(
        ProductState.favoriteError(
          productId,
          error.errorMessage ?? 'Failed to update favorite',
        ),
      ),
      (_) {
        emit(ProductState.favoriteSuccess(productId, !currentlyFavorite));
        unawaited(
          FashionInteractionService.instance.track(
            currentlyFavorite ? 'unfavorite' : 'favorite',
            productId: productId,
            brandId: currentProduct?.brand.id,
            sourceSurface: 'product_detail',
          ),
        );
      },
    );
  }

  /// Load reviews for a product with optional sort parameter (T111 - US5)
  Future<void> loadReviews(String productId, {String? sort}) async {
    if (sort != null) {
      _currentSort = sort;
      reviewsPagingController.refresh();
    } else {
      await fetchReviewsPage(productId, 1);
    }
  }

  /// Fetch a single page of reviews (T111 - US5)
  Future<void> fetchReviewsPage(String productId, int pageKey) async {
    try {
      final result = await getProductReviewsUsecase.call(
        productId: productId,
        page: pageKey,
        limit: 10,
        sort: _currentSort,
      );

      result.fold(
        (error) {
          reviewsPagingController.error = error;
          emit(
            ProductState.reviewsError(
              error.errorMessage ?? 'Failed to load reviews',
            ),
          );
        },
        (response) {
          if (pageKey == 1 && response.data.summary != null) {
            emit(ProductState.reviewsSummaryLoaded(response.data.summary!));
          }
          final isLastPage = response.data.reviews.length < 10;
          if (isLastPage) {
            reviewsPagingController.appendLastPage(response.data.reviews);
          } else {
            final nextPageKey = pageKey + 1;
            reviewsPagingController.appendPage(
              response.data.reviews,
              nextPageKey,
            );
          }
        },
      );
    } catch (error) {
      reviewsPagingController.error = error;
      emit(ProductState.reviewsError('Failed to load reviews'));
    }
  }

  /// Submit a new review for a product (T111 - US5)
  Future<void> submitReview(
    String productId,
    SubmitReviewRequestModel body,
  ) async {
    emit(const ProductState.submitLoading());

    final result = await submitReviewUsecase(productId: productId, body: body);

    result.fold(
      (error) => emit(
        ProductState.submitError(
          error.errorMessage ?? 'Failed to submit review',
        ),
      ),
      (response) => emit(ProductState.submitSuccess(response.data)),
    );
  }

  /// Update an existing review (T111 - US5)
  Future<void> updateReview(
    String productId,
    String reviewId,
    UpdateReviewRequestModel body,
  ) async {
    emit(const ProductState.updateLoading());

    final result = await updateReviewUsecase(
      productId: productId,
      reviewId: reviewId,
      body: body,
    );

    result.fold(
      (error) => emit(
        ProductState.updateError(
          error.errorMessage ?? 'Failed to update review',
        ),
      ),
      (_) => emit(const ProductState.updateSuccess()),
    );
  }

  @override
  Future<void> close() async {
    reviewsPagingController.dispose();
    await super.close();
  }
}
