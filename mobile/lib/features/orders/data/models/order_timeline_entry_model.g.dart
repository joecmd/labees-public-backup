// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_timeline_entry_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderTimelineEntryModel _$OrderTimelineEntryModelFromJson(
  Map<String, dynamic> json,
) => OrderTimelineEntryModel(
  status: OrderStatus.fromString(json['status'] as String?),
  timestamp: json['timestamp'] == null
      ? null
      : DateTime.parse(json['timestamp'] as String),
);
