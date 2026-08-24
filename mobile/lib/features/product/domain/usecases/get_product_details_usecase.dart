import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/domain/repos/product_repo.dart';

class GetProductDetailsUsecase {
  final ProductRepo productRepo;

  GetProductDetailsUsecase(this.productRepo);

  Future<Either<ApiErrorHandler, ProductEntity>> call(String productId) async {
    final response = await productRepo.getProductDetails(productId);
    response.fold(
      (error) {
        return error;
      },
      (productVanilla) {
        return buildProductWithIndexes(productVanilla);
      },
    );
    return response;
  }

  ProductEntity buildProductWithIndexes(ProductEntity product) {
    for (var i = 0; i < product.variants.length; i++) {
      product.indexes.colors
          .putIfAbsent(product.variants[i].color, () {
            return {};
          })
          .add(i);
      product.indexes.sizes
          .putIfAbsent(product.variants[i].size, () {
            return {};
          })
          .add(i);
    }
    return product;
  }
}
