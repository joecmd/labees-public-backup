// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_products_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavoriteProductsResponseModel _$FavoriteProductsResponseModelFromJson(
  Map<String, dynamic> json,
) => FavoriteProductsResponseModel(
  success: json['success'] as bool,
  data: FavoriteProductsDataModel.fromJson(
    json['data'] as Map<String, dynamic>,
  ),
);

FavoriteProductsDataModel _$FavoriteProductsDataModelFromJson(
  Map<String, dynamic> json,
) => FavoriteProductsDataModel(
  products: (json['products'] as List<dynamic>)
      .map((e) => FavoriteProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

PaginationModel _$PaginationModelFromJson(Map<String, dynamic> json) =>
    PaginationModel(
      currentPage: PaginationModel._parseInt(json['currentPage']),
      totalPages: PaginationModel._parseInt(json['totalPages']),
      pageSize: PaginationModel._parseInt(json['limit']),
      totalCount: PaginationModel._parseInt(json['totalItems']),
    );
