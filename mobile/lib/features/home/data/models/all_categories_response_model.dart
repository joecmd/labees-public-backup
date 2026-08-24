import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/models/pagination_model.dart';

part 'all_categories_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AllCategoriesResponseModel {
  final bool? success;
  final String? message;
  final AllCategoriesDataModel? data;

  AllCategoriesResponseModel({this.success, this.message, this.data});

  factory AllCategoriesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AllCategoriesResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AllCategoriesDataModel {
  final List<CategoryModel>? mainCategories;
  final List<CategoryModel>? subCategories;
  final PaginationModel? pagination;

  AllCategoriesDataModel({this.mainCategories, this.subCategories, this.pagination});

  factory AllCategoriesDataModel.fromJson(Map<String, dynamic> json) =>
      _$AllCategoriesDataModelFromJson(json);
}