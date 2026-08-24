import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/models/product_model.dart';

part 'search_response_model.g.dart';

@JsonSerializable(createToJson: false)
class SearchResponseModel {
  final bool? success;
  final SearchDataModel? data;

  SearchResponseModel({required this.success, required this.data});

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SearchResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SearchDataModel {
  final List<ProductModel>? products;
  final List<BrandModel>? brands;
  final List<CategoryModel>? categories;
  final SearchMetaModel? meta;

  SearchDataModel({
    required this.products,
    required this.brands,
    required this.categories,
    required this.meta,
  });

  factory SearchDataModel.fromJson(Map<String, dynamic> json) =>
      _$SearchDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SearchMetaModel {
  final String? query;
  final int? totalResults;
  final int? timing;

  SearchMetaModel({
    required this.query,
    required this.totalResults,
    required this.timing,
  });

  factory SearchMetaModel.fromJson(Map<String, dynamic> json) =>
      _$SearchMetaModelFromJson(json);
}
