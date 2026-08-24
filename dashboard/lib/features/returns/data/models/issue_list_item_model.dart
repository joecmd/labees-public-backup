import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'issue_list_item_model.g.dart';

@JsonSerializable()
class IssueCustomerModel {
  final String id;
  final String fullName;

  const IssueCustomerModel({required this.id, required this.fullName});

  factory IssueCustomerModel.fromJson(Map<String, dynamic> json) =>
      _$IssueCustomerModelFromJson(json);

  Map<String, dynamic> toJson() => _$IssueCustomerModelToJson(this);
}

@JsonSerializable()
class IssueListItemModel {
  final String id;
  final String ticketNumber;
  final IssueType? type;
  final IssueStatus status;
  final String orderId;
  final String trackingId;
  final String? productName;
  final DateTime orderCreatedAt;
  final IssueCustomerModel customer;
  final DateTime createdAt;

  const IssueListItemModel({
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

  factory IssueListItemModel.fromJson(Map<String, dynamic> json) =>
      _$IssueListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$IssueListItemModelToJson(this);
}

@JsonSerializable()
class IssuesListResponseModel {
  final List<IssueListItemModel> issues;
  final PaginationModel pagination;

  const IssuesListResponseModel({
    required this.issues,
    required this.pagination,
  });

  factory IssuesListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$IssuesListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$IssuesListResponseModelToJson(this);
}

@JsonSerializable()
class IssueListApiResponse {
  final bool? success;
  final IssuesListResponseModel? data;

  const IssueListApiResponse({this.success, this.data});

  factory IssueListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$IssueListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$IssueListApiResponseToJson(this);
}
