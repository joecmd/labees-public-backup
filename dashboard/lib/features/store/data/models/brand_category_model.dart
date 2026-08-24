import 'package:json_annotation/json_annotation.dart';

part 'brand_category_model.g.dart';

@JsonSerializable()
class BrandCategoryModel {
  final String id;
  final String? slug;
  final String? content;
  final int? productCount;

  const BrandCategoryModel({
    required this.id,
    this.slug,
    this.content,
    this.productCount,
  });

  factory BrandCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandCategoryModelToJson(this);
}

@JsonSerializable()
class BrandCategoriesData {
  final List<BrandCategoryModel>? categories;

  const BrandCategoriesData({this.categories});

  factory BrandCategoriesData.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoriesDataFromJson(json);

  Map<String, dynamic> toJson() => _$BrandCategoriesDataToJson(this);
}

@JsonSerializable()
class BrandCategoriesApiResponse {
  final bool? success;
  final BrandCategoriesData? data;

  const BrandCategoriesApiResponse({this.success, this.data});

  factory BrandCategoriesApiResponse.fromJson(Map<String, dynamic> json) =>
      _$BrandCategoriesApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BrandCategoriesApiResponseToJson(this);
}
