import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/pagination_model.dart';
import 'package:labees/core/models/product_model.dart';

part 'brand_category_products_response_model.g.dart';

@JsonSerializable(createToJson: false)
class BrandCategoryProductsResponseModel {
final bool success;
  final BrandCategoryProductsData? data;

  BrandCategoryProductsResponseModel({
    required this.success,
    required this.data,
  });

  factory BrandCategoryProductsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoryProductsResponseModelFromJson(json);
  
}

@JsonSerializable(createToJson: false)
class BrandCategoryProductsData {
  final List<ProductModel>? products;
  final PaginationModel? pagination;

  BrandCategoryProductsData({
    required this.products,
    required this.pagination,
  });

  factory BrandCategoryProductsData.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoryProductsDataFromJson(json);
}