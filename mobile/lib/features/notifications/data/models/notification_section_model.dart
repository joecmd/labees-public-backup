import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/notifications/data/models/notification_model.dart';

part 'notification_section_model.g.dart';

@JsonSerializable()
class NotificationSectionModel {
  final String type;
  final String label;
  final int unreadCount;
  final List<NotificationModel> notifications;

  NotificationSectionModel({
    required this.type,
    required this.label,
    required this.unreadCount,
    required this.notifications,
  });

  factory NotificationSectionModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationSectionModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSectionModelToJson(this);
}
