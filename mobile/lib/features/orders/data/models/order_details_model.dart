import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

import 'order_brand_model.dart';
import 'order_item_model.dart';
import 'order_timeline_entry_model.dart';
import 'shipping_address_model.dart';

part 'order_details_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderDetailsModel {
  final String? id;
  final String? trackingId;
  final OrderBrandModel? brand;
  final List<OrderItemModel>? items;
  final double? subtotal;
  final double? shippingCost;
  final String? freeShippingCouponCode;
  final double? total;
  @JsonKey(fromJson: OrderStatus.fromString)
  final OrderStatus? status;
  final ShippingAddressModel? shippingAddress;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderTimelineEntryModel>? timeline;

  OrderDetailsModel({
    this.id,
    this.trackingId,
    this.brand,
    this.items,
    this.subtotal,
    this.shippingCost,
    this.freeShippingCouponCode,
    this.total,
    this.status,
    this.shippingAddress,
    this.createdAt,
    this.updatedAt,
    this.timeline,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$OrderDetailsModelFromJson(json);
}
