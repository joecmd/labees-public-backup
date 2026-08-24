import 'package:json_annotation/json_annotation.dart';

// part 'brand_category_products_request_model.g.dart';

@JsonSerializable(createFactory: false, createToJson: false)
class BrandCategoryProductsRequestModel {
  final String categoryId;

  BrandCategoryProductsRequestModel({required this.categoryId});
}
