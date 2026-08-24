// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItemModel _$CartItemModelFromJson(Map<String, dynamic> json) =>
    CartItemModel(
      id: json['id'] as String?,
      product: json['product'] == null
          ? null
          : CartProductModel.fromJson(json['product'] as Map<String, dynamic>),
      variantIndex: (json['variantIndex'] as num?)?.toInt(),
      variantDetails: json['variantDetails'] == null
          ? null
          : CartVariantDetailsModel.fromJson(
              json['variantDetails'] as Map<String, dynamic>,
            ),
      measurements: json['measurements'] == null
          ? null
          : CartMeasurementsModel.fromJson(
              json['measurements'] as Map<String, dynamic>,
            ),
      quantity: (json['quantity'] as num?)?.toInt(),
      unitPrice: (json['unitPrice'] as num?)?.toDouble(),
      priceAtAdd: (json['priceAtAdd'] as num?)?.toDouble(),
      priceChanged: json['priceChanged'] as bool?,
      lineTotal: (json['lineTotal'] as num?)?.toDouble(),
      inStock: json['inStock'] as bool?,
      availableStock: (json['availableStock'] as num?)?.toInt(),
    );
