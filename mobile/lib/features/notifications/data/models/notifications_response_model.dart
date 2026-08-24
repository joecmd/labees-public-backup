import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/notifications/data/models/notification_section_model.dart';

part 'notifications_response_model.g.dart';

@JsonSerializable()
class NotificationsResponseModel {
  final bool success;
  final NotificationsDataModel data;

  NotificationsResponseModel({
    required this.success,
    required this.data,
  });

  factory NotificationsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationsResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationsResponseModelToJson(this);
}

@JsonSerializable()
class NotificationsDataModel {
  final int totalUnreadCount;
  final List<NotificationSectionModel> sections;

  NotificationsDataModel({
    required this.totalUnreadCount,
    required this.sections,
  });

  factory NotificationsDataModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationsDataModelToJson(this);
}
