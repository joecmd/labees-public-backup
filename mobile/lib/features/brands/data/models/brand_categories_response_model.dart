import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/category_model.dart';

part 'brand_categories_response_model.g.dart';

@JsonSerializable(createToJson: false)
class BrandCategoriesResponseModel {
  final bool? success;
  final BrandCategoriesDataModel? data;

  BrandCategoriesResponseModel({this.success, this.data});

  factory BrandCategoriesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoriesResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class BrandCategoriesDataModel {
  final BrandModel? brand;
  final List<CategoryModel>? categories;

  BrandCategoriesDataModel({this.brand, this.categories});

  factory BrandCategoriesDataModel.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoriesDataModelFromJson(json);
}
