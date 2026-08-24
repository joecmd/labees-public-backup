import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/variant_details_model.dart';

part 'issue_detail_model.g.dart';

@JsonSerializable()
class IssueOrderItemModel {
  final String name;
  final String? imagePath;
  final VariantDetailsModel? variantDetails;

  const IssueOrderItemModel({
    required this.name,
    this.imagePath,
    this.variantDetails,
  });

  factory IssueOrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$IssueOrderItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$IssueOrderItemModelToJson(this);
}

@JsonSerializable()
class IssueDetailModel {
  final String id;
  final String ticketNumber;
  final IssueType? type;
  final IssueStatus status;
  final String? resolution;
  final IssueOrderItemModel? orderItem;
  final DateTime orderCreatedAt;
  final double? priceAtPurchase;
  final String? notes;
  final List<String> attachmentUrls;
  final String? adminNote;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const IssueDetailModel({
    required this.id,
    required this.ticketNumber,
    this.type,
    required this.status,
    this.resolution,
    this.orderItem,
    required this.orderCreatedAt,
    this.priceAtPurchase,
    this.notes,
    required this.attachmentUrls,
    this.adminNote,
    required this.createdAt,
    this.updatedAt,
  });

  factory IssueDetailModel.fromJson(Map<String, dynamic> json) =>
      _$IssueDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$IssueDetailModelToJson(this);
}

/// Wraps `data.issue` nesting from the API response.
@JsonSerializable()
class IssueDetailDataWrapper {
  final IssueDetailModel? issue;

  const IssueDetailDataWrapper({this.issue});

  factory IssueDetailDataWrapper.fromJson(Map<String, dynamic> json) =>
      _$IssueDetailDataWrapperFromJson(json);

  Map<String, dynamic> toJson() => _$IssueDetailDataWrapperToJson(this);
}

@JsonSerializable()
class IssueDetailApiResponse {
  final bool? success;
  final IssueDetailDataWrapper? data;

  const IssueDetailApiResponse({this.success, this.data});

  factory IssueDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$IssueDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$IssueDetailApiResponseToJson(this);
}
