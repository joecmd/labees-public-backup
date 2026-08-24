// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_brand_group_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartBrandGroupModel _$CartBrandGroupModelFromJson(Map<String, dynamic> json) =>
    CartBrandGroupModel(
      brand: json['brand'] == null
          ? null
          : CartBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      shippingCost: (json['shippingCost'] as num?)?.toDouble(),
      total: (json['total'] as num?)?.toDouble(),
      itemCount: (json['itemCount'] as num?)?.toInt(),
    );
