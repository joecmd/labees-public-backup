// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_issue_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorIssueCustomerRef _$VendorIssueCustomerRefFromJson(
  Map<String, dynamic> json,
) => VendorIssueCustomerRef(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
);

Map<String, dynamic> _$VendorIssueCustomerRefToJson(
  VendorIssueCustomerRef instance,
) => <String, dynamic>{'id': instance.id, 'fullName': instance.fullName};

VendorIssueListItemModel _$VendorIssueListItemModelFromJson(
  Map<String, dynamic> json,
) => VendorIssueListItemModel(
  id: json['id'] as String,
  ticketNumber: json['ticketNumber'] as String,
  type: $enumDecodeNullable(_$IssueTypeEnumMap, json['type']),
  status: $enumDecode(_$IssueStatusEnumMap, json['status']),
  orderId: json['orderId'] as String,
  trackingId: json['trackingId'] as String,
  productName: json['productName'] as String?,
  orderCreatedAt: DateTime.parse(json['orderCreatedAt'] as String),
  customer: VendorIssueCustomerRef.fromJson(
    json['customer'] as Map<String, dynamic>,
  ),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$VendorIssueListItemModelToJson(
  VendorIssueListItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'ticketNumber': instance.ticketNumber,
  'type': _$IssueTypeEnumMap[instance.type],
  'status': _$IssueStatusEnumMap[instance.status]!,
  'orderId': instance.orderId,
  'trackingId': instance.trackingId,
  'productName': instance.productName,
  'orderCreatedAt': instance.orderCreatedAt.toIso8601String(),
  'customer': instance.customer,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$IssueTypeEnumMap = {
  IssueType.missingItem: 'missing_item',
  IssueType.wrongItem: 'wrong_item',
  IssueType.damagedItem: 'damaged_item',
  IssueType.lateOrder: 'late_order',
};

const _$IssueStatusEnumMap = {
  IssueStatus.submitted: 'submitted',
  IssueStatus.underReview: 'under_review',
  IssueStatus.resolved: 'resolved',
  IssueStatus.rejected: 'rejected',
};

VendorIssuesListData _$VendorIssuesListDataFromJson(
  Map<String, dynamic> json,
) => VendorIssuesListData(
  issues: (json['issues'] as List<dynamic>)
      .map((e) => VendorIssueListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$VendorIssuesListDataToJson(
  VendorIssuesListData instance,
) => <String, dynamic>{
  'issues': instance.issues,
  'pagination': instance.pagination,
};

VendorIssuesListApiResponse _$VendorIssuesListApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorIssuesListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorIssuesListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorIssuesListApiResponseToJson(
  VendorIssuesListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
