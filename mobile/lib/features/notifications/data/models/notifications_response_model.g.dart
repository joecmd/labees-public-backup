// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationsResponseModel _$NotificationsResponseModelFromJson(
  Map<String, dynamic> json,
) => NotificationsResponseModel(
  success: json['success'] as bool,
  data: NotificationsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$NotificationsResponseModelToJson(
  NotificationsResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

NotificationsDataModel _$NotificationsDataModelFromJson(
  Map<String, dynamic> json,
) => NotificationsDataModel(
  totalUnreadCount: (json['totalUnreadCount'] as num).toInt(),
  sections: (json['sections'] as List<dynamic>)
      .map((e) => NotificationSectionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NotificationsDataModelToJson(
  NotificationsDataModel instance,
) => <String, dynamic>{
  'totalUnreadCount': instance.totalUnreadCount,
  'sections': instance.sections,
};
