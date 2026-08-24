import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/network/models/upload_response_model.dart';
import 'package:labees_dashboard/core/network/upload_api_service.dart';
import 'package:labees_dashboard/core/network/upload_multipart_helper.dart';
import 'package:labees_dashboard/features/products/data/apis/products_api_service.dart';
import 'package:labees_dashboard/features/products/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/data/models/create_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_autofill_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_detail_model.dart';
import 'package:labees_dashboard/features/products/data/models/update_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_stats_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_request_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class ProductsRepoImpl {
  final ProductsApiService _api;
  final UploadApiService _uploadApi;

  ProductsRepoImpl(this._api, this._uploadApi);

  Future<Either<ApiErrorHandler, ProductStatsModel>> getProductStats() async {
    try {
      final response = await _api.getProductStats();
      return Right(response.data ?? const ProductStatsModel());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ProductsListData>> getProducts({
    String? brandId,
    int? page,
    int? limit,
    String? categoryId,
    String? search,
    int? rating,
  }) async {
    try {
      final response = await _api.getProducts(
        brandId: brandId,
        page: page,
        limit: limit,
        categoryId: categoryId,
        search: search,
        rating: rating,
      );
      return Right(response.data ?? const ProductsListData(products: []));
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ProductDetailModel>> getProductDetail(
    String productId,
  ) async {
    try {
      // localized=false → bilingual {en,ar} name/description for the edit form.
      final response = await _api.getProductDetail(productId, localized: false);
      final product = response.data?.product;
      if (product == null) {
        return Left(ApiErrorHandler.handle(Exception('Product not found')));
      }
      return Right(product);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ProductDetailModel>> createProduct(
    CreateProductRequestModel request,
  ) async {
    try {
      final response = await _api.createProduct(request);
      final product = response.data?.product;
      if (product == null) {
        return Left(
          ApiErrorHandler.handle(Exception('Failed to create product')),
        );
      }
      return Right(product);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, ProductDetailModel>> updateProduct(
    String productId,
    UpdateProductRequestModel request,
  ) async {
    try {
      final response = await _api.updateProduct(productId, request);
      final product = response.data?.product;
      if (product == null) {
        return Left(
          ApiErrorHandler.handle(Exception('Failed to update product')),
        );
      }
      return Right(product);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteProduct(String productId) async {
    try {
      await _api.deleteProduct(productId);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, List<CategoryModel>>> getCategories() async {
    try {
      final response = await _api.getCategories();
      return Right(response.data?.categories ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> createVariant(
    CreateVariantRequestModel request,
  ) async {
    try {
      await _api.createVariant(request);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateVariant(
    UpdateVariantRequestModel request,
  ) async {
    try {
      await _api.updateVariant(request);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteVariant(
    DeleteVariantRequestModel request,
  ) async {
    try {
      await _api.deleteVariant(request);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UploadResponseData>> uploadImage(
    XFile image,
  ) async {
    try {
      final response = await _uploadApi.uploadImage(
        await multipartFromXFile(image),
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, UploadResponseData>> uploadSizeGuide(
    XFile file,
  ) async {
    try {
      final response = await _uploadApi.uploadSizeGuide(
        await multipartFromXFile(file),
      );
      return Right(response);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// Ask the backend to draft a product description from an uploaded image URL
  /// + title. Returns the draft text (may be empty if the model returns
  /// nothing / no key configured).
  Future<Either<ApiErrorHandler, String>> generateAiDescription({
    required String imageUrl,
    required String title,
  }) async {
    try {
      final response = await _api.generateAiDescription({
        'imageUrl': imageUrl,
        'title': title,
      });
      return Right(response.data?.description ?? '');
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  /// One-tap autofill from product photo(s). `title` optional (backend infers).
  Future<Either<ApiErrorHandler, ProductAutofillModel>> generateAutofill({
    required List<String> imageUrls,
    String? title,
  }) async {
    try {
      final response = await _api.generateAutofill({
        'imageUrls': imageUrls,
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      });
      return Right(response.data ?? const ProductAutofillModel());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
