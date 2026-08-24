// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IssueOrderItemModel _$IssueOrderItemModelFromJson(Map<String, dynamic> json) =>
    IssueOrderItemModel(
      name: json['name'] as String,
      imagePath: json['imagePath'] as String?,
      variantDetails: json['variantDetails'] == null
          ? null
          : VariantDetailsModel.fromJson(
              json['variantDetails'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$IssueOrderItemModelToJson(
  IssueOrderItemModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'imagePath': instance.imagePath,
  'variantDetails': instance.variantDetails,
};

IssueDetailModel _$IssueDetailModelFromJson(Map<String, dynamic> json) =>
    IssueDetailModel(
      id: json['id'] as String,
      ticketNumber: json['ticketNumber'] as String,
      type: $enumDecodeNullable(_$IssueTypeEnumMap, json['type']),
      status: $enumDecode(_$IssueStatusEnumMap, json['status']),
      resolution: json['resolution'] as String?,
      orderItem: json['orderItem'] == null
          ? null
          : IssueOrderItemModel.fromJson(
              json['orderItem'] as Map<String, dynamic>,
            ),
      orderCreatedAt: DateTime.parse(json['orderCreatedAt'] as String),
      priceAtPurchase: (json['priceAtPurchase'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      attachmentUrls: (json['attachmentUrls'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      adminNote: json['adminNote'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$IssueDetailModelToJson(IssueDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ticketNumber': instance.ticketNumber,
      'type': _$IssueTypeEnumMap[instance.type],
      'status': _$IssueStatusEnumMap[instance.status]!,
      'resolution': instance.resolution,
      'orderItem': instance.orderItem,
      'orderCreatedAt': instance.orderCreatedAt.toIso8601String(),
      'priceAtPurchase': instance.priceAtPurchase,
      'notes': instance.notes,
      'attachmentUrls': instance.attachmentUrls,
      'adminNote': instance.adminNote,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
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

IssueDetailDataWrapper _$IssueDetailDataWrapperFromJson(
  Map<String, dynamic> json,
) => IssueDetailDataWrapper(
  issue: json['issue'] == null
      ? null
      : IssueDetailModel.fromJson(json['issue'] as Map<String, dynamic>),
);

Map<String, dynamic> _$IssueDetailDataWrapperToJson(
  IssueDetailDataWrapper instance,
) => <String, dynamic>{'issue': instance.issue};

IssueDetailApiResponse _$IssueDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => IssueDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : IssueDetailDataWrapper.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$IssueDetailApiResponseToJson(
  IssueDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
