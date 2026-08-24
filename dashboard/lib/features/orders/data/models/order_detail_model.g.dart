// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderAdminNoteModel _$OrderAdminNoteModelFromJson(Map<String, dynamic> json) =>
    OrderAdminNoteModel(
      text: json['text'] as String,
      adminId: json['adminId'] as String,
      adminName: json['adminName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$OrderAdminNoteModelToJson(
  OrderAdminNoteModel instance,
) => <String, dynamic>{
  'text': instance.text,
  'adminId': instance.adminId,
  'adminName': instance.adminName,
  'createdAt': instance.createdAt.toIso8601String(),
};

OrderDetailModel _$OrderDetailModelFromJson(Map<String, dynamic> json) =>
    OrderDetailModel(
      id: json['id'] as String,
      trackingId: json['trackingId'] as String,
      status: $enumDecode(_$OrderStatusEnumMap, json['status']),
      subtotal: (json['subtotal'] as num).toDouble(),
      shippingCost: (json['shippingCost'] as num).toDouble(),
      freeShippingCouponCode: json['freeShippingCouponCode'] as String?,
      total: (json['total'] as num).toDouble(),
      estimatedDeliveryDate: json['estimatedDeliveryDate'] == null
          ? null
          : DateTime.parse(json['estimatedDeliveryDate'] as String),
      adminNotes:
          (json['adminNotes'] as List<dynamic>?)
              ?.map(
                (e) => OrderAdminNoteModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      brand: OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      customer: OrderCustomerModel.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      shippingAddress: ShippingAddressModel.fromJson(
        json['shippingAddress'] as Map<String, dynamic>,
      ),
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeline: (json['timeline'] as List<dynamic>)
          .map((e) => OrderTimelineModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$OrderDetailModelToJson(
  OrderDetailModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'trackingId': instance.trackingId,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'subtotal': instance.subtotal,
  'shippingCost': instance.shippingCost,
  'freeShippingCouponCode': instance.freeShippingCouponCode,
  'total': instance.total,
  'estimatedDeliveryDate': instance.estimatedDeliveryDate?.toIso8601String(),
  'adminNotes': instance.adminNotes,
  'brand': instance.brand,
  'customer': instance.customer,
  'shippingAddress': instance.shippingAddress,
  'items': instance.items,
  'timeline': instance.timeline,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

OrderDetailApiResponse _$OrderDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => OrderDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : OrderDetailModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OrderDetailApiResponseToJson(
  OrderDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
