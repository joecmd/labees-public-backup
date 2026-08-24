import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

import 'order_brand_model.dart';
import 'order_item_model.dart';

part 'order_preview_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderPreviewModel {
  final String? id;
  final String? trackingId;
  final OrderBrandModel? brand;
  final OrderItemModel? previewItem;
  final int? itemCount;
  final double? total;
  @JsonKey(fromJson: OrderStatus.fromString)
  final OrderStatus? status;
  final DateTime? createdAt;

  OrderPreviewModel({
    this.id,
    this.trackingId,
    this.brand,
    this.previewItem,
    this.itemCount,
    this.total,
    this.status,
    this.createdAt,
  });

  factory OrderPreviewModel.fromJson(Map<String, dynamic> json) =>
      _$OrderPreviewModelFromJson(json);
}
