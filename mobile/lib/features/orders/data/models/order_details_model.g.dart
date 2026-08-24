// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDetailsModel _$OrderDetailsModelFromJson(Map<String, dynamic> json) =>
    OrderDetailsModel(
      id: json['id'] as String?,
      trackingId: json['trackingId'] as String?,
      brand: json['brand'] == null
          ? null
          : OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      shippingCost: (json['shippingCost'] as num?)?.toDouble(),
      freeShippingCouponCode: json['freeShippingCouponCode'] as String?,
      total: (json['total'] as num?)?.toDouble(),
      status: OrderStatus.fromString(json['status'] as String?),
      shippingAddress: json['shippingAddress'] == null
          ? null
          : ShippingAddressModel.fromJson(
              json['shippingAddress'] as Map<String, dynamic>,
            ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map(
            (e) => OrderTimelineEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
