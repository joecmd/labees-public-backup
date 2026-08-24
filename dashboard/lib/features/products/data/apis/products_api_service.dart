import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/products/data/apis/products_api.dart';
import 'package:labees_dashboard/features/products/data/models/ai_description_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_autofill_model.dart';
import 'package:labees_dashboard/features/products/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/data/models/create_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_detail_model.dart';
import 'package:labees_dashboard/features/products/data/models/update_product_request_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_stats_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'products_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ProductsApiService {
  factory ProductsApiService(Dio dio, {String baseUrl}) = _ProductsApiService;

  @GET(ProductsApi.productStats)
  Future<ProductStatsApiResponse> getProductStats();

  @GET(ProductsApi.products)
  Future<ProductsListApiResponse> getProducts({
    @Query('brandId') String? brandId,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('categoryId') String? categoryId,
    @Query('search') String? search,
    @Query('rating') int? rating,
  });

  @GET(ProductsApi.productDetail)
  Future<ProductDetailApiResponse> getProductDetail(
    @Path('productId') String productId, {
    @Query('localized') bool? localized,
  });

  @POST(ProductsApi.products)
  Future<ProductDetailApiResponse> createProduct(
    @Body() CreateProductRequestModel body,
  );

  @PUT(ProductsApi.productDetail)
  Future<ProductDetailApiResponse> updateProduct(
    @Path('productId') String productId,
    @Body() UpdateProductRequestModel body,
  );

  @DELETE(ProductsApi.productDetail)
  Future<void> deleteProduct(@Path('productId') String productId);

  @GET(ProductsApi.categories)
  Future<CategoriesListApiResponse> getCategories();

  @POST(ProductsApi.productVariants)
  Future<void> createVariant(@Body() CreateVariantRequestModel body);

  @PUT(ProductsApi.productVariants)
  Future<void> updateVariant(@Body() UpdateVariantRequestModel body);

  @DELETE(ProductsApi.productVariants)
  Future<void> deleteVariant(@Body() DeleteVariantRequestModel body);

  @POST(ProductsApi.productAiDescription)
  Future<AiDescriptionApiResponse> generateAiDescription(
    @Body() Map<String, dynamic> body,
  );

  @POST(ProductsApi.productAiAutofill)
  Future<ProductAutofillApiResponse> generateAutofill(
    @Body() Map<String, dynamic> body,
  );
}
