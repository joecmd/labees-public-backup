import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'product_list_item_model.g.dart';

@JsonSerializable()
class ProductBrandRef {
  final String id;
  final String? name;

  const ProductBrandRef({required this.id, this.name});

  factory ProductBrandRef.fromJson(Map<String, dynamic> json) =>
      _$ProductBrandRefFromJson(json);

  Map<String, dynamic> toJson() => _$ProductBrandRefToJson(this);
}

@JsonSerializable()
class ProductCategoryRef {
  final String id;
  final String? name;

  const ProductCategoryRef({required this.id, this.name});

  factory ProductCategoryRef.fromJson(Map<String, dynamic> json) =>
      _$ProductCategoryRefFromJson(json);

  Map<String, dynamic> toJson() => _$ProductCategoryRefToJson(this);
}

@JsonSerializable()
class ProductListItem {
  final String id;
  final String? name;
  final double? price;
  final int? stock;
  final bool? inventoryTracked;
  final int? lowStockThreshold;
  final int? totalStock;
  final bool? inStock;
  final bool? lowStock;
  final String? imageUrl;
  final ProductBrandRef? brand;
  final ProductCategoryRef? category;
  final DateTime? createdAt;

  const ProductListItem({
    required this.id,
    this.name,
    this.price,
    this.stock,
    this.inventoryTracked,
    this.lowStockThreshold,
    this.totalStock,
    this.inStock,
    this.lowStock,
    this.imageUrl,
    this.brand,
    this.category,
    this.createdAt,
  });

  factory ProductListItem.fromJson(Map<String, dynamic> json) =>
      _$ProductListItemFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListItemToJson(this);
}

@JsonSerializable()
class ProductsListData {
  final List<ProductListItem> products;
  final PaginationModel? pagination;

  const ProductsListData({required this.products, this.pagination});

  factory ProductsListData.fromJson(Map<String, dynamic> json) =>
      _$ProductsListDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProductsListDataToJson(this);
}

@JsonSerializable()
class ProductsListApiResponse {
  final bool? success;
  final ProductsListData? data;

  const ProductsListApiResponse({this.success, this.data});

  factory ProductsListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductsListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductsListApiResponseToJson(this);
}
