import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'order_timeline_model.g.dart';

@JsonSerializable()
class OrderTimelineModel {
  final OrderStatus status;
  final DateTime timestamp;

  const OrderTimelineModel({required this.status, required this.timestamp});

  factory OrderTimelineModel.fromJson(Map<String, dynamic> json) =>
      OrderTimelineModel(
        status: orderStatus(json['status']),
        timestamp: orderDate(json['timestamp'] ?? json['createdAt']),
      );

  Map<String, dynamic> toJson() => _$OrderTimelineModelToJson(this);
}
