// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_order_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerOrderSummaryModel _$CustomerOrderSummaryModelFromJson(
  Map<String, dynamic> json,
) => CustomerOrderSummaryModel(
  id: json['id'] as String,
  trackingId: json['trackingId'] as String,
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
  total: (json['total'] as num).toDouble(),
  brand: OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  itemCount: (json['itemCount'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CustomerOrderSummaryModelToJson(
  CustomerOrderSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'trackingId': instance.trackingId,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'total': instance.total,
  'brand': instance.brand,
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

CustomerOrdersData _$CustomerOrdersDataFromJson(Map<String, dynamic> json) =>
    CustomerOrdersData(
      orders: (json['orders'] as List<dynamic>?)
          ?.map(
            (e) =>
                CustomerOrderSummaryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CustomerOrdersDataToJson(CustomerOrdersData instance) =>
    <String, dynamic>{
      'orders': instance.orders,
      'pagination': instance.pagination,
    };

CustomerOrdersApiResponse _$CustomerOrdersApiResponseFromJson(
  Map<String, dynamic> json,
) => CustomerOrdersApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CustomerOrdersData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerOrdersApiResponseToJson(
  CustomerOrdersApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
