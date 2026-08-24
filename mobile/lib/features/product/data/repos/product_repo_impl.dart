import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/product/data/apis/product_api_service.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/domain/repos/product_repo.dart';

class ProductRepoImpl implements ProductRepo {
  final ProductApiService _productApiService;

  ProductRepoImpl(this._productApiService);

  @override
  Future<Either<ApiErrorHandler, ProductEntity>> getProductDetails(String productId) async{
    try {
      final response = await _productApiService.getProductDetails(productId);
      return Right(response.productData.product.toEntity());
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
