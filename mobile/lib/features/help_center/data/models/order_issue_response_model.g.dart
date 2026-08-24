// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_issue_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderIssueResponseModel _$OrderIssueResponseModelFromJson(
  Map<String, dynamic> json,
) => OrderIssueResponseModel(
  success: json['success'] as bool,
  data: OrderIssueModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OrderIssueResponseModelToJson(
  OrderIssueResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
