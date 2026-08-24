import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

part 'order_timeline_entry_model.g.dart';

/// A single status change in an order's history, as returned by the backend
/// `timeline` array (status + timestamp). Powers the tracking timeline's
/// per-step timestamps and elapsed-time display.
@JsonSerializable(createToJson: false)
class OrderTimelineEntryModel {
  @JsonKey(fromJson: OrderStatus.fromString)
  final OrderStatus? status;
  final DateTime? timestamp;

  OrderTimelineEntryModel({this.status, this.timestamp});

  factory OrderTimelineEntryModel.fromJson(Map<String, dynamic> json) =>
      _$OrderTimelineEntryModelFromJson(json);
}
