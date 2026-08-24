import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_customer_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';
import 'package:labees_dashboard/features/orders/data/models/order_timeline_model.dart';
import 'package:labees_dashboard/features/orders/data/models/shipping_address_model.dart';

part 'order_detail_model.g.dart';

@JsonSerializable()
class OrderAdminNoteModel {
  final String text;
  final String adminId;
  final String adminName;
  final DateTime createdAt;

  const OrderAdminNoteModel({
    required this.text,
    required this.adminId,
    required this.adminName,
    required this.createdAt,
  });

  factory OrderAdminNoteModel.fromJson(Map<String, dynamic> json) =>
      OrderAdminNoteModel(
        text: orderString(json['text'] ?? json['note']),
        adminId: orderString(json['adminId'] ?? json['userId']),
        adminName: orderString(json['adminName'] ?? json['name']),
        createdAt: orderDate(json['createdAt']),
      );

  Map<String, dynamic> toJson() => _$OrderAdminNoteModelToJson(this);
}

@JsonSerializable()
class OrderDetailModel {
  final String id;
  final String trackingId;
  final OrderStatus status;
  final double subtotal;
  final double shippingCost;
  final String? freeShippingCouponCode;
  final double total;
  final DateTime? estimatedDeliveryDate;
  final List<OrderAdminNoteModel> adminNotes;
  final OrderBrandModel brand;
  final OrderCustomerModel customer;
  final ShippingAddressModel shippingAddress;
  final List<OrderItemModel> items;
  final List<OrderTimelineModel> timeline;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderDetailModel({
    required this.id,
    required this.trackingId,
    required this.status,
    required this.subtotal,
    required this.shippingCost,
    this.freeShippingCouponCode,
    required this.total,
    this.estimatedDeliveryDate,
    this.adminNotes = const [],
    required this.brand,
    required this.customer,
    required this.shippingAddress,
    required this.items,
    required this.timeline,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) {
    final itemMaps = orderMapList(json['items']);
    final timelineMaps = orderMapList(json['timeline'] ?? json['statusHistory']);
    final subtotal = orderDouble(json['subtotal']);
    final shipping = orderDouble(json['shippingCost'] ?? json['shippingFee']);
    return OrderDetailModel(
      id: orderString(json['id'] ?? json['_id']),
      trackingId: orderString(
        json['trackingId'] ?? json['orderNumber'],
        fallback: orderString(json['id'] ?? json['_id']),
      ),
      status: orderStatus(json['status']),
      subtotal: subtotal,
      shippingCost: shipping,
      freeShippingCouponCode: nullableOrderString(
        json['freeShippingCouponCode'],
      ),
      total: orderDouble(json['total'], fallback: subtotal + shipping),
      estimatedDeliveryDate: json['estimatedDeliveryDate'] == null
          ? null
          : orderDate(json['estimatedDeliveryDate']),
      adminNotes: orderMapList(json['adminNotes'])
          .map(OrderAdminNoteModel.fromJson)
          .toList(),
      brand: OrderBrandModel.fromJson(orderMap(json['brand'])),
      customer: OrderCustomerModel.fromJson(orderMap(json['customer'])),
      shippingAddress: ShippingAddressModel.fromJson(
        orderMap(json['shippingAddress'] ?? json['address']),
      ),
      items: itemMaps.map(OrderItemModel.fromJson).toList(),
      timeline: timelineMaps.map(OrderTimelineModel.fromJson).toList(),
      createdAt: orderDate(json['createdAt'] ?? json['date']),
      updatedAt: orderDate(json['updatedAt'] ?? json['createdAt'] ?? json['date']),
    );
  }

  Map<String, dynamic> toJson() => _$OrderDetailModelToJson(this);
}

@JsonSerializable()
class OrderDetailApiResponse {
  final bool? success;
  final OrderDetailModel? data;

  const OrderDetailApiResponse({this.success, this.data});

  factory OrderDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OrderDetailApiResponseToJson(this);
}
