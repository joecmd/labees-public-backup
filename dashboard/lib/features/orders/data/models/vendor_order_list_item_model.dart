import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'vendor_order_list_item_model.g.dart';

@JsonSerializable()
class VendorOrderPreviewProduct {
  final String id;
  final String name;
  final String? imagePath;

  const VendorOrderPreviewProduct({
    required this.id,
    required this.name,
    this.imagePath,
  });

  factory VendorOrderPreviewProduct.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderPreviewProductFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderPreviewProductToJson(this);
}

@JsonSerializable()
class VendorOrderPreviewItem {
  final VendorOrderPreviewProduct product;
  final int quantity;
  final double priceAtPurchase;
  final double lineTotal;

  const VendorOrderPreviewItem({
    required this.product,
    required this.quantity,
    required this.priceAtPurchase,
    required this.lineTotal,
  });

  factory VendorOrderPreviewItem.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderPreviewItemFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderPreviewItemToJson(this);
}

@JsonSerializable()
class VendorOrderCustomer {
  final String id;
  final String fullName;
  final String email;

  const VendorOrderCustomer({
    required this.id,
    required this.fullName,
    required this.email,
  });

  factory VendorOrderCustomer.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderCustomerFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderCustomerToJson(this);
}

@JsonSerializable()
class VendorOrderListItem {
  final String id;
  final String trackingId;
  final OrderBrandModel? brand;
  final VendorOrderCustomer customer;
  final VendorOrderPreviewItem? previewItem;
  final int itemCount;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;

  const VendorOrderListItem({
    required this.id,
    required this.trackingId,
    this.brand,
    required this.customer,
    this.previewItem,
    required this.itemCount,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  factory VendorOrderListItem.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderListItemFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderListItemToJson(this);
}

@JsonSerializable()
class VendorOrdersListData {
  final List<VendorOrderListItem> orders;
  final PaginationModel pagination;

  const VendorOrdersListData({
    required this.orders,
    required this.pagination,
  });

  factory VendorOrdersListData.fromJson(Map<String, dynamic> json) =>
      _$VendorOrdersListDataFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrdersListDataToJson(this);
}

@JsonSerializable()
class VendorOrdersListApiResponse {
  final bool? success;
  final VendorOrdersListData? data;

  const VendorOrdersListApiResponse({this.success, this.data});

  factory VendorOrdersListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorOrdersListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrdersListApiResponseToJson(this);
}
