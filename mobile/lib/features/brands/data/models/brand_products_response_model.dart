import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/pagination_model.dart';
import 'package:labees/core/models/product_model.dart';

part 'brand_products_response_model.g.dart';

@JsonSerializable(createToJson: false)
class BrandProductsResponseModel {
final bool? success;
  final BrandProductsDataModel? data;

  BrandProductsResponseModel({required this.success, required this.data});

  factory BrandProductsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BrandProductsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class BrandProductsDataModel {
  final List<ProductModel>? products;
  final PaginationModel? pagination;

  BrandProductsDataModel({required this.products, required this.pagination});

  factory BrandProductsDataModel.fromJson(Map<String, dynamic> json) =>
      _$BrandProductsDataModelFromJson(json);
}