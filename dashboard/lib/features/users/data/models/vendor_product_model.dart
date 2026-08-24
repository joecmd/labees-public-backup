import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'vendor_product_model.g.dart';

/// Matches GET /brands/:brandId/products response item.
/// API fields: id, name, price, imageUrl, brand, category, createdAt
@JsonSerializable()
class VendorProductModel {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final DateTime? createdAt;

  const VendorProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.createdAt,
  });

  factory VendorProductModel.fromJson(Map<String, dynamic> json) =>
      _$VendorProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorProductModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "products": [...], "pagination": {...} }`.
@JsonSerializable()
class VendorProductsListData {
  final List<VendorProductModel>? products;
  final PaginationModel? pagination;

  const VendorProductsListData({this.products, this.pagination});

  factory VendorProductsListData.fromJson(Map<String, dynamic> json) =>
      _$VendorProductsListDataFromJson(json);

  Map<String, dynamic> toJson() => _$VendorProductsListDataToJson(this);
}

@JsonSerializable()
class VendorProductsListApiResponse {
  final bool? success;
  final VendorProductsListData? data;

  const VendorProductsListApiResponse({this.success, this.data});

  factory VendorProductsListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorProductsListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorProductsListApiResponseToJson(this);
}
