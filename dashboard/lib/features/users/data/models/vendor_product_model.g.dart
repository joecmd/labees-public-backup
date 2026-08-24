// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorProductModel _$VendorProductModelFromJson(Map<String, dynamic> json) =>
    VendorProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$VendorProductModelToJson(VendorProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price': instance.price,
      'imageUrl': instance.imageUrl,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

VendorProductsListData _$VendorProductsListDataFromJson(
  Map<String, dynamic> json,
) => VendorProductsListData(
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => VendorProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorProductsListDataToJson(
  VendorProductsListData instance,
) => <String, dynamic>{
  'products': instance.products,
  'pagination': instance.pagination,
};

VendorProductsListApiResponse _$VendorProductsListApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorProductsListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorProductsListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorProductsListApiResponseToJson(
  VendorProductsListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
