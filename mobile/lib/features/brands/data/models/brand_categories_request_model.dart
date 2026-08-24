import 'package:json_annotation/json_annotation.dart';

// part 'brand_categories_request_model.g.dart';

@JsonSerializable(createToJson: false, createFactory: false)
class BrandCategoriesRequestModel {
  final String brandId;

  BrandCategoriesRequestModel({required this.brandId});
}
