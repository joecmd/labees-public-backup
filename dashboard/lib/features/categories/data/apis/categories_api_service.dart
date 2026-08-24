import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/categories/data/models/category_request_model.dart';

part 'categories_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class CategoriesApiService {
  factory CategoriesApiService(Dio dio, {String baseUrl}) =
      _CategoriesApiService;

  @GET('/categories')
  Future<CategoriesListApiResponse> getCategories({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('level') int? level,
    @Query('parent') String? parent,
    // Request-scoped override of the global `localized: true` default. Pass
    // `false` to get the full bilingual `content` object (categories management);
    // null/omitted keeps the flat localized string (product pickers).
    @Query('localized') bool? localized,
  });

  @POST('/categories')
  Future<void> createCategory(@Body() CreateCategoryRequestModel body);

  @PUT('/categories/{categoryId}')
  Future<void> updateCategory(
    @Path('categoryId') String categoryId,
    @Body() UpdateCategoryRequestModel body,
  );

  @DELETE('/categories/{categoryId}')
  Future<void> deleteCategory(@Path('categoryId') String categoryId);
}
