import 'package:json_annotation/json_annotation.dart';

part 'favorite_product_model.g.dart';

// Generated model for favorite products
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T058)

@JsonSerializable(createToJson: false)
class FavoriteProductModel {
  final String id;
  final String name;
  @JsonKey(name: 'originalPrice')
  final double originalPrice;
  final double? discount;
  final String? discountType;
  final List<String> imagePaths;
  final FavoriteProductBrandModel brand;

  FavoriteProductModel({
    required this.id,
    required this.name,
    required this.originalPrice,
    this.discount,
    this.discountType,
    required this.imagePaths,
    required this.brand,
  });

  factory FavoriteProductModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProductModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FavoriteProductBrandModel {
  final String id;
  final String name;

  FavoriteProductBrandModel({required this.id, required this.name});

  factory FavoriteProductBrandModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProductBrandModelFromJson(json);
}
