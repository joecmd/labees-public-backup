import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'customer_list_item_model.g.dart';

/// Matches a single item from GET /admin/customers list.
@JsonSerializable()
class CustomerListItemModel {
  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final int? totalOrders;
  final double? totalSpent;
  final DateTime createdAt;

  const CustomerListItemModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.totalOrders,
    this.totalSpent,
    required this.createdAt,
  });

  factory CustomerListItemModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerListItemModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "customers": [...], "pagination": {...} }`.
@JsonSerializable()
class CustomerListData {
  final List<CustomerListItemModel>? customers;
  final PaginationModel? pagination;

  const CustomerListData({this.customers, this.pagination});

  factory CustomerListData.fromJson(Map<String, dynamic> json) =>
      _$CustomerListDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerListDataToJson(this);
}

@JsonSerializable()
class CustomerListApiResponse {
  final bool? success;
  final CustomerListData? data;

  const CustomerListApiResponse({this.success, this.data});

  factory CustomerListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerListApiResponseToJson(this);
}
