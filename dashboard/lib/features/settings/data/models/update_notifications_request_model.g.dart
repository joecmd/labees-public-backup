// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_notifications_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationChannels _$NotificationChannelsFromJson(
  Map<String, dynamic> json,
) => NotificationChannels(
  email: json['email'] as bool?,
  push: json['push'] as bool?,
  sms: json['sms'] as bool?,
);

Map<String, dynamic> _$NotificationChannelsToJson(
  NotificationChannels instance,
) => <String, dynamic>{
  'email': ?instance.email,
  'push': ?instance.push,
  'sms': ?instance.sms,
};

NotificationTemplates _$NotificationTemplatesFromJson(
  Map<String, dynamic> json,
) => NotificationTemplates(
  orderConfirmation: json['orderConfirmation'] as bool?,
  statusUpdate: json['statusUpdate'] as bool?,
);

Map<String, dynamic> _$NotificationTemplatesToJson(
  NotificationTemplates instance,
) => <String, dynamic>{
  'orderConfirmation': ?instance.orderConfirmation,
  'statusUpdate': ?instance.statusUpdate,
};

UpdateNotificationsRequestModel _$UpdateNotificationsRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateNotificationsRequestModel(
  channels: json['channels'] == null
      ? null
      : NotificationChannels.fromJson(json['channels'] as Map<String, dynamic>),
  templates: json['templates'] == null
      ? null
      : NotificationTemplates.fromJson(
          json['templates'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UpdateNotificationsRequestModelToJson(
  UpdateNotificationsRequestModel instance,
) => <String, dynamic>{
  'channels': ?instance.channels,
  'templates': ?instance.templates,
};
