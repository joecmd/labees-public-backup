import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/variant_details_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';
import 'package:labees_dashboard/features/orders/data/models/order_product_model.dart';

part 'order_item_model.g.dart';

@JsonSerializable()
class OrderItemModel {
  final OrderProductModel product;
  final VariantDetailsModel? variantDetails;
  final ProductSnapshotMeasurementsModel? measurements;
  final int quantity;
  final double priceAtPurchase;
  final double lineTotal;

  const OrderItemModel({
    required this.product,
    this.variantDetails,
    this.measurements,
    required this.quantity,
    required this.priceAtPurchase,
    required this.lineTotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    product: OrderProductModel.fromJson(orderMap(json['product'])),
    variantDetails: json['variantDetails'] is Map
        ? VariantDetailsModel.fromJson(orderMap(json['variantDetails']))
        : null,
    measurements: json['measurements'] is Map
        ? ProductSnapshotMeasurementsModel.fromJson(
            orderMap(json['measurements']),
          )
        : null,
    quantity: orderInt(json['quantity'], fallback: 1),
    priceAtPurchase: orderDouble(json['priceAtPurchase'] ?? json['price']),
    lineTotal: orderDouble(
      json['lineTotal'],
      fallback: orderDouble(json['priceAtPurchase'] ?? json['price']) *
          orderInt(json['quantity'], fallback: 1),
    ),
  );

  Map<String, dynamic> toJson() => _$OrderItemModelToJson(this);
}

@JsonSerializable()
class ProductSnapshotMeasurementsModel {
  final Map<String, String> values;
  final String? notes;

  const ProductSnapshotMeasurementsModel({required this.values, this.notes});

  factory ProductSnapshotMeasurementsModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawValues = json['values'];
    final values = rawValues is Map
        ? rawValues.map(
            (key, value) => MapEntry(key.toString(), orderString(value)),
          )
        : <String, String>{};
    return ProductSnapshotMeasurementsModel(
      values: values,
      notes: nullableOrderString(json['notes']),
    );
  }

  Map<String, dynamic> toJson() =>
      _$ProductSnapshotMeasurementsModelToJson(this);
}
