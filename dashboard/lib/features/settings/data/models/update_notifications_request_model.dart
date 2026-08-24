import 'package:json_annotation/json_annotation.dart';

part 'update_notifications_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class NotificationChannels {
  final bool? email;
  final bool? push;
  final bool? sms;

  const NotificationChannels({this.email, this.push, this.sms});

  factory NotificationChannels.fromJson(Map<String, dynamic> json) =>
      _$NotificationChannelsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationChannelsToJson(this);
}

@JsonSerializable(includeIfNull: false)
class NotificationTemplates {
  final bool? orderConfirmation;
  final bool? statusUpdate;

  const NotificationTemplates({this.orderConfirmation, this.statusUpdate});

  factory NotificationTemplates.fromJson(Map<String, dynamic> json) =>
      _$NotificationTemplatesFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationTemplatesToJson(this);
}

@JsonSerializable(includeIfNull: false)
class UpdateNotificationsRequestModel {
  final NotificationChannels? channels;
  final NotificationTemplates? templates;

  const UpdateNotificationsRequestModel({this.channels, this.templates});

  factory UpdateNotificationsRequestModel.fromJson(
    Map<String, dynamic> json,
  ) => _$UpdateNotificationsRequestModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UpdateNotificationsRequestModelToJson(this);
}
