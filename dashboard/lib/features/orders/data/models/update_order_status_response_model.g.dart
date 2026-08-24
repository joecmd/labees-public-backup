// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_order_status_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateOrderStatusResponseModel _$UpdateOrderStatusResponseModelFromJson(
  Map<String, dynamic> json,
) => UpdateOrderStatusResponseModel(
  orderId: json['orderId'] as String?,
  previousStatus: $enumDecodeNullable(
    _$OrderStatusEnumMap,
    json['previousStatus'],
  ),
  newStatus: $enumDecodeNullable(_$OrderStatusEnumMap, json['newStatus']),
);

Map<String, dynamic> _$UpdateOrderStatusResponseModelToJson(
  UpdateOrderStatusResponseModel instance,
) => <String, dynamic>{
  'orderId': instance.orderId,
  'previousStatus': _$OrderStatusEnumMap[instance.previousStatus],
  'newStatus': _$OrderStatusEnumMap[instance.newStatus],
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

UpdateOrderStatusApiResponse _$UpdateOrderStatusApiResponseFromJson(
  Map<String, dynamic> json,
) => UpdateOrderStatusApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : UpdateOrderStatusResponseModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UpdateOrderStatusApiResponseToJson(
  UpdateOrderStatusApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
