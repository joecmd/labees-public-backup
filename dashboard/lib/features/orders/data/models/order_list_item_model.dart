import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_customer_model.dart';

part 'order_list_item_model.g.dart';

@JsonSerializable()
class OrderListItemModel {
  final String id;
  final String trackingId;
  final OrderStatus status;
  final double total;
  final OrderBrandModel brand;
  final OrderCustomerModel customer;
  final int itemCount;
  final DateTime createdAt;

  const OrderListItemModel({
    required this.id,
    required this.trackingId,
    required this.status,
    required this.total,
    required this.brand,
    required this.customer,
    required this.itemCount,
    required this.createdAt,
  });

  factory OrderListItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderListItemModelToJson(this);
}

@JsonSerializable()
class OrdersListResponseModel {
  final List<OrderListItemModel> orders;
  final PaginationModel pagination;

  const OrdersListResponseModel({
    required this.orders,
    required this.pagination,
  });

  factory OrdersListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$OrdersListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrdersListResponseModelToJson(this);
}

@JsonSerializable()
class OrdersListApiResponse {
  final bool? success;
  final OrdersListResponseModel? data;

  const OrdersListApiResponse({this.success, this.data});

  factory OrdersListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$OrdersListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OrdersListApiResponseToJson(this);
}
