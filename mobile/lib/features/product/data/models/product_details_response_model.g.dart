// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDetailsResponseModel _$ProductDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => ProductDetailsResponseModel(
  success: json['success'] as bool,
  productData: ProductData.fromJson(json['data'] as Map<String, dynamic>),
);

ProductData _$ProductDataFromJson(Map<String, dynamic> json) => ProductData(
  product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
);
