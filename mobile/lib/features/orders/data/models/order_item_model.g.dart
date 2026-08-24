// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    OrderItemModel(
      id: json['id'] as String?,
      product: json['product'] == null
          ? null
          : OrderProductModel.fromJson(json['product'] as Map<String, dynamic>),
      variantDetails: json['variantDetails'] == null
          ? null
          : VariantDetailsModel.fromJson(
              json['variantDetails'] as Map<String, dynamic>,
            ),
      quantity: (json['quantity'] as num?)?.toInt(),
      priceAtPurchase: (json['priceAtPurchase'] as num?)?.toDouble(),
      lineTotal: (json['lineTotal'] as num?)?.toDouble(),
    );
