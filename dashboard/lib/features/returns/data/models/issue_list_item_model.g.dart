// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssueCustomerModel _$IssueCustomerModelFromJson(Map<String, dynamic> json) =>
    IssueCustomerModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
    );

Map<String, dynamic> _$IssueCustomerModelToJson(IssueCustomerModel instance) =>
    <String, dynamic>{'id': instance.id, 'fullName': instance.fullName};

IssueListItemModel _$IssueListItemModelFromJson(Map<String, dynamic> json) =>
    IssueListItemModel(
      id: json['id'] as String,
      ticketNumber: json['ticketNumber'] as String,
      type: $enumDecodeNullable(_$IssueTypeEnumMap, json['type']),
      status: $enumDecode(_$IssueStatusEnumMap, json['status']),
      orderId: json['orderId'] as String,
      trackingId: json['trackingId'] as String,
      productName: json['productName'] as String?,
      orderCreatedAt: DateTime.parse(json['orderCreatedAt'] as String),
      customer: IssueCustomerModel.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$IssueListItemModelToJson(IssueListItemModel instance) =>
    <String, dynamic>{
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

IssuesListResponseModel _$IssuesListResponseModelFromJson(
  Map<String, dynamic> json,
) => IssuesListResponseModel(
  issues: (json['issues'] as List<dynamic>)
      .map((e) => IssueListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$IssuesListResponseModelToJson(
  IssuesListResponseModel instance,
) => <String, dynamic>{
  'issues': instance.issues,
  'pagination': instance.pagination,
};

IssueListApiResponse _$IssueListApiResponseFromJson(
  Map<String, dynamic> json,
) => IssueListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : IssuesListResponseModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$IssueListApiResponseToJson(
  IssueListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
