import 'package:json_annotation/json_annotation.dart';

part 'product_stats_model.g.dart';

@JsonSerializable()
class TopSellingProductModel {
  final String? productId;
  final String? name;
  final int? soldCount;

  const TopSellingProductModel({this.productId, this.name, this.soldCount});

  factory TopSellingProductModel.fromJson(Map<String, dynamic> json) =>
      _$TopSellingProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$TopSellingProductModelToJson(this);
}

@JsonSerializable()
class ProductStatsModel {
  final int? totalProducts;
  final int? lowStockProducts;
  final int? outOfStockProducts;
  final List<TopSellingProductModel>? topSelling;
  final double? averageRating;

  const ProductStatsModel({
    this.totalProducts,
    this.lowStockProducts,
    this.outOfStockProducts,
    this.topSelling,
    this.averageRating,
  });

  factory ProductStatsModel.fromJson(Map<String, dynamic> json) =>
      _$ProductStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductStatsModelToJson(this);
}

@JsonSerializable()
class ProductStatsApiResponse {
  final bool? success;
  final ProductStatsModel? data;

  const ProductStatsApiResponse({this.success, this.data});

  factory ProductStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductStatsApiResponseToJson(this);
}
