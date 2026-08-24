// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    OrderItemModel(
      product: OrderProductModel.fromJson(
        json['product'] as Map<String, dynamic>,
      ),
      variantDetails: json['variantDetails'] == null
          ? null
          : VariantDetailsModel.fromJson(
              json['variantDetails'] as Map<String, dynamic>,
            ),
      measurements: json['measurements'] == null
          ? null
          : ProductSnapshotMeasurementsModel.fromJson(
              json['measurements'] as Map<String, dynamic>,
            ),
      quantity: (json['quantity'] as num).toInt(),
      priceAtPurchase: (json['priceAtPurchase'] as num).toDouble(),
      lineTotal: (json['lineTotal'] as num).toDouble(),
    );

Map<String, dynamic> _$OrderItemModelToJson(OrderItemModel instance) =>
    <String, dynamic>{
      'product': instance.product,
      'variantDetails': instance.variantDetails,
      'measurements': instance.measurements,
      'quantity': instance.quantity,
      'priceAtPurchase': instance.priceAtPurchase,
      'lineTotal': instance.lineTotal,
    };

ProductSnapshotMeasurementsModel _$ProductSnapshotMeasurementsModelFromJson(
  Map<String, dynamic> json,
) => ProductSnapshotMeasurementsModel(
  values: Map<String, String>.from(json['values'] as Map),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$ProductSnapshotMeasurementsModelToJson(
  ProductSnapshotMeasurementsModel instance,
) => <String, dynamic>{'values': instance.values, 'notes': instance.notes};
