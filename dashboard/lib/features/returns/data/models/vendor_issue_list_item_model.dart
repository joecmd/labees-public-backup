import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'vendor_issue_list_item_model.g.dart';

@JsonSerializable()
class VendorIssueCustomerRef {
  final String id;
  final String fullName;

  const VendorIssueCustomerRef({required this.id, required this.fullName});

  factory VendorIssueCustomerRef.fromJson(Map<String, dynamic> json) =>
      _$VendorIssueCustomerRefFromJson(json);

  Map<String, dynamic> toJson() => _$VendorIssueCustomerRefToJson(this);
}

@JsonSerializable()
class VendorIssueListItemModel {
  final String id;
  final String ticketNumber;
  final IssueType? type;
  final IssueStatus status;
  final String orderId;
  final String trackingId;
  final String? productName;
  final DateTime orderCreatedAt;
  final VendorIssueCustomerRef customer;
  final DateTime createdAt;

  const VendorIssueListItemModel({
    required this.id,
    required this.ticketNumber,
    this.type,
    required this.status,
    required this.orderId,
    required this.trackingId,
    this.productName,
    required this.orderCreatedAt,
    required this.customer,
    required this.createdAt,
  });

  factory VendorIssueListItemModel.fromJson(Map<String, dynamic> json) =>
      _$VendorIssueListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorIssueListItemModelToJson(this);
}

@JsonSerializable()
class VendorIssuesListData {
  final List<VendorIssueListItemModel> issues;
  final PaginationModel pagination;

  const VendorIssuesListData({required this.issues, required this.pagination});

  factory VendorIssuesListData.fromJson(Map<String, dynamic> json) =>
      _$VendorIssuesListDataFromJson(json);

  Map<String, dynamic> toJson() => _$VendorIssuesListDataToJson(this);
}

@JsonSerializable()
class VendorIssuesListApiResponse {
  final bool? success;
  final VendorIssuesListData? data;

  const VendorIssuesListApiResponse({this.success, this.data});

  factory VendorIssuesListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$VendorIssuesListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$VendorIssuesListApiResponseToJson(this);
}
