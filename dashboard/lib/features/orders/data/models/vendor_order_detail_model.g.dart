// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderDetailCustomer _$VendorOrderDetailCustomerFromJson(
  Map<String, dynamic> json,
) => VendorOrderDetailCustomer(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$VendorOrderDetailCustomerToJson(
  VendorOrderDetailCustomer instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
  'phone': instance.phone,
};

VendorOrderDetailModel _$VendorOrderDetailModelFromJson(
  Map<String, dynamic> json,
) => VendorOrderDetailModel(
  id: json['id'] as String,
  trackingId: json['trackingId'] as String,
  brand: json['brand'] == null
      ? null
      : OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  customer: VendorOrderDetailCustomer.fromJson(
    json['customer'] as Map<String, dynamic>,
  ),
  items: (json['items'] as List<dynamic>)
      .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  subtotal: (json['subtotal'] as num).toDouble(),
  shippingCost: (json['shippingCost'] as num).toDouble(),
  freeShippingCouponCode: json['freeShippingCouponCode'] as String?,
  total: (json['total'] as num).toDouble(),
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
  shippingAddress: ShippingAddressModel.fromJson(
    json['shippingAddress'] as Map<String, dynamic>,
  ),
  timeline: (json['timeline'] as List<dynamic>)
      .map((e) => OrderTimelineModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$VendorOrderDetailModelToJson(
  VendorOrderDetailModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'trackingId': instance.trackingId,
  'brand': instance.brand,
  'customer': instance.customer,
  'items': instance.items,
  'subtotal': instance.subtotal,
  'shippingCost': instance.shippingCost,
  'freeShippingCouponCode': instance.freeShippingCouponCode,
  'total': instance.total,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'shippingAddress': instance.shippingAddress,
  'timeline': instance.timeline,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

VendorOrderDetailApiResponse _$VendorOrderDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorOrderDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorOrderDetailModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorOrderDetailApiResponseToJson(
  VendorOrderDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
