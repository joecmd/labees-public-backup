import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'customer_order_summary_model.g.dart';

/// Matches a single order item from GET /admin/customers/:customerId/orders.
/// API fields: id, trackingId, status, total, brand, itemCount, createdAt
@JsonSerializable()
class CustomerOrderSummaryModel {
  final String id;
  final String trackingId;
  final OrderStatus status;
  final double total;
  final OrderBrandModel brand;
  final int itemCount;
  final DateTime createdAt;

  const CustomerOrderSummaryModel({
    required this.id,
    required this.trackingId,
    required this.status,
    required this.total,
    required this.brand,
    required this.itemCount,
    required this.createdAt,
  });

  factory CustomerOrderSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerOrderSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOrderSummaryModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "orders": [...], "pagination": {...} }`.
@JsonSerializable()
class CustomerOrdersData {
  final List<CustomerOrderSummaryModel>? orders;
  final PaginationModel? pagination;

  const CustomerOrdersData({this.orders, this.pagination});

  factory CustomerOrdersData.fromJson(Map<String, dynamic> json) =>
      _$CustomerOrdersDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOrdersDataToJson(this);
}

@JsonSerializable()
class CustomerOrdersApiResponse {
  final bool? success;
  final CustomerOrdersData? data;

  const CustomerOrdersApiResponse({this.success, this.data});

  factory CustomerOrdersApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerOrdersApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOrdersApiResponseToJson(this);
}
