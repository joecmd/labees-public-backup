import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/product_model.dart';

part 'product_details_response_model.g.dart';

@JsonSerializable(createToJson: false)
class ProductDetailsResponseModel {
  final bool success;
  @JsonKey(name: 'data')
  final ProductData productData;

  ProductDetailsResponseModel({required this.success, required this.productData});

  factory ProductDetailsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class ProductData {
  final ProductModel product;

  ProductData({required this.product});

  factory ProductData.fromJson(Map<String, dynamic> json) =>
      _$ProductDataFromJson(json);
}
