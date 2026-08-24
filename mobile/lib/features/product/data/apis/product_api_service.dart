import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/features/product/data/apis/product_api_constants.dart';
import 'package:labees/features/product/data/models/product_details_response_model.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'product_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ProductApiService {
  factory ProductApiService(Dio dio, {String? baseUrl}) = _ProductApiService;

  @GET(ProductApiConstants.getProductDetails)
  Future<ProductDetailsResponseModel> getProductDetails(
    @Path("productId") String productId,
  );
}
