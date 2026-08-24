// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_timeline_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderTimelineModel _$OrderTimelineModelFromJson(Map<String, dynamic> json) =>
    OrderTimelineModel(
      status: $enumDecode(_$OrderStatusEnumMap, json['status']),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$OrderTimelineModelToJson(OrderTimelineModel instance) =>
    <String, dynamic>{
      'status': _$OrderStatusEnumMap[instance.status]!,
      'timestamp': instance.timestamp.toIso8601String(),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};
