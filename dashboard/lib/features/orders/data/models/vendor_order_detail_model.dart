import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';
import 'package:labees_dashboard/features/orders/data/models/order_timeline_model.dart';
import 'package:labees_dashboard/features/orders/data/models/shipping_address_model.dart';

part 'vendor_order_detail_model.g.dart';

@JsonSerializable()
class VendorOrderDetailCustomer {
  final String id;
  final String fullName;
  final String email;
  final String? phone;

  const VendorOrderDetailCustomer({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
  });

  factory VendorOrderDetailCustomer.fromJson(Map<String, dynamic> json) =>
      VendorOrderDetailCustomer(
        id: orderString(json['id'] ?? json['_id']),
        fullName: orderString(
          json['fullName'] ?? json['name'],
          fallback: 'Customer',
        ),
        email: orderString(json['email']),
        phone: nullableOrderString(json['phone'] ?? json['phoneNumber']),
      );

  Map<String, dynamic> toJson() => _$VendorOrderDetailCustomerToJson(this);
}

@JsonSerializable()
class VendorOrderDetailModel {
  final String id;
  final String trackingId;
  final OrderBrandModel? brand;
  final VendorOrderDetailCustomer customer;
  final List<OrderItemModel> items;
  final double subtotal;
  final double shippingCost;
  final String? freeShippingCouponCode;
  final double total;
  final OrderStatus status;
  final ShippingAddressModel shippingAddress;
  final List<OrderTimelineModel> timeline;
  final DateTime createdAt;

  const VendorOrderDetailModel({
    required this.id,
    required this.trackingId,
    this.brand,
    required this.customer,
    required this.items,
    required this.subtotal,
    required this.shippingCost,
    this.freeShippingCouponCode,
    required this.total,
    required this.status,
    required this.shippingAddress,
    required this.timeline,
    required this.createdAt,
  });

  factory VendorOrderDetailModel.fromJson(Map<String, dynamic> json) {
    final itemMaps = orderMapList(json['items']);
    final timelineMaps = orderMapList(json['timeline'] ?? json['statusHistory']);
    final items = itemMaps.map(OrderItemModel.fromJson).toList();
    final subtotal = orderDouble(json['subtotal']);
    final shipping = orderDouble(json['shippingCost'] ?? json['shippingFee']);
    return VendorOrderDetailModel(
      id: orderString(json['id'] ?? json['_id']),
      trackingId: orderString(
        json['trackingId'] ?? json['orderNumber'],
        fallback: orderString(json['id'] ?? json['_id']),
      ),
      brand: json['brand'] is Map
          ? OrderBrandModel.fromJson(orderMap(json['brand']))
          : null,
      customer: VendorOrderDetailCustomer.fromJson(
        orderMap(json['customer']),
      ),
      items: items,
      subtotal: subtotal,
      shippingCost: shipping,
      freeShippingCouponCode: nullableOrderString(
        json['freeShippingCouponCode'],
      ),
      total: orderDouble(
        json['total'],
        fallback: subtotal + shipping,
      ),
      status: orderStatus(json['status']),
      shippingAddress: ShippingAddressModel.fromJson(
        orderMap(json['shippingAddress'] ?? json['address']),
      ),
      timeline: timelineMaps.map(OrderTimelineModel.fromJson).toList(),
      createdAt: orderDate(json['createdAt'] ?? json['date']),
    );
  }

  Map<String, dynamic> toJson() => _$VendorOrderDetailModelToJson(this);
}

@JsonSerializable()
class VendorOrderDetailApiResponse {
  final bool? success;
  final VendorOrderDetailModel? data;

  const VendorOrderDetailApiResponse({this.success, this.data});

  factory VendorOrderDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderDetailApiResponseToJson(this);
}
