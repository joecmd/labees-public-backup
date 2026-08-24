import 'package:json_annotation/json_annotation.dart';

part 'brand_products_request_model.g.dart';

@JsonSerializable(createFactory: false)
class BrandProductsRequestModel {
  final String brandId;
  // Optional: restrict a brand's products to one category (brand profile tabs).
  final String? categoryId;

  BrandProductsRequestModel({required this.brandId, this.categoryId});

  Map<String, dynamic> toJson() => _$BrandProductsRequestModelToJson(this);
}
