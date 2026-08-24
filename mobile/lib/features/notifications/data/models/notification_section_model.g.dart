// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_section_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSectionModel _$NotificationSectionModelFromJson(
  Map<String, dynamic> json,
) => NotificationSectionModel(
  type: json['type'] as String,
  label: json['label'] as String,
  unreadCount: (json['unreadCount'] as num).toInt(),
  notifications: (json['notifications'] as List<dynamic>)
      .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NotificationSectionModelToJson(
  NotificationSectionModel instance,
) => <String, dynamic>{
  'type': instance.type,
  'label': instance.label,
  'unreadCount': instance.unreadCount,
  'notifications': instance.notifications,
};
