// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderListItemModel _$OrderListItemModelFromJson(Map<String, dynamic> json) =>
    OrderListItemModel(
      id: json['id'] as String,
      trackingId: json['trackingId'] as String,
      status: $enumDecode(_$OrderStatusEnumMap, json['status']),
      total: (json['total'] as num).toDouble(),
      brand: OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      customer: OrderCustomerModel.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      itemCount: (json['itemCount'] as num).toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$OrderListItemModelToJson(OrderListItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackingId': instance.trackingId,
      'status': _$OrderStatusEnumMap[instance.status]!,
      'total': instance.total,
      'brand': instance.brand,
      'customer': instance.customer,
      'itemCount': instance.itemCount,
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

OrdersListResponseModel _$OrdersListResponseModelFromJson(
  Map<String, dynamic> json,
) => OrdersListResponseModel(
  orders: (json['orders'] as List<dynamic>)
      .map((e) => OrderListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$OrdersListResponseModelToJson(
  OrdersListResponseModel instance,
) => <String, dynamic>{
  'orders': instance.orders,
  'pagination': instance.pagination,
};

OrdersListApiResponse _$OrdersListApiResponseFromJson(
  Map<String, dynamic> json,
) => OrdersListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : OrdersListResponseModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OrdersListApiResponseToJson(
  OrdersListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
