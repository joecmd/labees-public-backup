// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_order_status_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateOrderStatusRequestModel _$UpdateOrderStatusRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateOrderStatusRequestModel(
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
);

Map<String, dynamic> _$UpdateOrderStatusRequestModelToJson(
  UpdateOrderStatusRequestModel instance,
) => <String, dynamic>{'status': _$OrderStatusEnumMap[instance.status]!};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};
