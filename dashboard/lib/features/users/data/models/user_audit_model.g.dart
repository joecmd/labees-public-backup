// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_audit_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAuditModel _$UserAuditModelFromJson(Map<String, dynamic> json) =>
    UserAuditModel(
      id: json['id'] as String,
      action: json['action'] as String,
      actorId: json['actorId'] as String,
      actorName: json['actorName'] as String,
      details: json['details'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$UserAuditModelToJson(UserAuditModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'action': instance.action,
      'actorId': instance.actorId,
      'actorName': instance.actorName,
      'details': instance.details,
      'createdAt': instance.createdAt.toIso8601String(),
    };

UserAuditData _$UserAuditDataFromJson(Map<String, dynamic> json) =>
    UserAuditData(
      audit:
          (json['audit'] as List<dynamic>?)
              ?.map((e) => UserAuditModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$UserAuditDataToJson(UserAuditData instance) =>
    <String, dynamic>{'audit': instance.audit};

UserAuditApiResponse _$UserAuditApiResponseFromJson(
  Map<String, dynamic> json,
) => UserAuditApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : UserAuditData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserAuditApiResponseToJson(
  UserAuditApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
