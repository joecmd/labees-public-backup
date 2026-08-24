import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_handler.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';

abstract class ProductRepo {
  Future<Either<ApiErrorHandler, ProductEntity>> getProductDetails(String productId);
}