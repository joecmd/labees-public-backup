import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/favorite/data/models/favorite_product_model.dart';

part 'favorite_products_response_model.g.dart';

// Generated response model for favorite products list
// Part of Phase 6 — User Story 3: View & Manage Favorite Products (T059)

@JsonSerializable(createToJson: false)
class FavoriteProductsResponseModel {
  final bool success;
  final FavoriteProductsDataModel data;

  FavoriteProductsResponseModel({required this.success, required this.data});

  factory FavoriteProductsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProductsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FavoriteProductsDataModel {
  final List<FavoriteProductModel> products;
  final PaginationModel pagination;

  FavoriteProductsDataModel({required this.products, required this.pagination});

  factory FavoriteProductsDataModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteProductsDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class PaginationModel {
  @JsonKey(fromJson: _parseInt)
  final int currentPage;
  @JsonKey(fromJson: _parseInt)
  final int totalPages;
  @JsonKey(name: "limit", fromJson: _parseInt)
  final int pageSize;
  @JsonKey(name: "totalItems", fromJson: _parseInt)
  final int totalCount;

  PaginationModel({
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.totalCount,
  });

  // Helper: safely parses both String and int values from the backend to int
  static int _parseInt(dynamic value) => int.parse(value.toString());

  factory PaginationModel.fromJson(Map<String, dynamic> json) =>
      _$PaginationModelFromJson(json);
}
