import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/pagination_model.dart';
import 'package:labees/core/models/product_model.dart';

part 'all_products_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AllProductsResponseModel {
  final bool? success;
  final AllProductsDataModel? data;

  AllProductsResponseModel({required this.success, required this.data});

  factory AllProductsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AllProductsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AllProductsDataModel {
  final List<ProductModel>? products;
  final PaginationModel? pagination;

  AllProductsDataModel({required this.products, required this.pagination});

  factory AllProductsDataModel.fromJson(Map<String, dynamic> json) =>
      _$AllProductsDataModelFromJson(json);
}
