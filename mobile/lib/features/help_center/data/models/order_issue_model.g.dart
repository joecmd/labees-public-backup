// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_issue_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderIssueModel _$OrderIssueModelFromJson(Map<String, dynamic> json) =>
    OrderIssueModel(
      id: json['id'] as String,
      type: json['type'] as String,
      status: json['status'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      orderItemIndex: (json['orderItemIndex'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      fileIds: (json['fileIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$OrderIssueModelToJson(OrderIssueModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'status': ?instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'orderItemIndex': ?instance.orderItemIndex,
      'notes': ?instance.notes,
      'fileIds': ?instance.fileIds,
    };
