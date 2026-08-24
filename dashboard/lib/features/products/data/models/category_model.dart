import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'category_model.g.dart';

@JsonSerializable()
class CategoryLocale {
  final String? name;
  final String? description;

  const CategoryLocale({this.name, this.description});

  factory CategoryLocale.fromJson(Map<String, dynamic> json) =>
      _$CategoryLocaleFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryLocaleToJson(this);
}

@JsonSerializable()
class CategoryContent {
  final CategoryLocale? en;
  final CategoryLocale? ar;

  const CategoryContent({this.en, this.ar});

  factory CategoryContent.fromJson(Map<String, dynamic> json) =>
      _$CategoryContentFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryContentToJson(this);
}

@JsonSerializable()
class CategoryModel {
  final String id;
  final String? slug;
  final CategoryContent? content;

  const CategoryModel({required this.id, this.slug, this.content});

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}

@JsonSerializable()
class CategoriesListData {
  final List<CategoryModel> categories;
  final PaginationModel? pagination;

  const CategoriesListData({required this.categories, this.pagination});

  factory CategoriesListData.fromJson(Map<String, dynamic> json) =>
      _$CategoriesListDataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoriesListDataToJson(this);
}

@JsonSerializable()
class CategoriesListApiResponse {
  final bool? success;
  final CategoriesListData? data;

  const CategoriesListApiResponse({this.success, this.data});

  factory CategoriesListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CategoriesListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CategoriesListApiResponseToJson(this);
}
