import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/notifications/data/models/notification_cta_model.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class NotificationModel {
  final String badge;
  final String title;
  final String body;
  final NotificationCtaModel? cta;
  final String? imageUrl;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.badge,
    required this.title,
    required this.body,
    this.cta,
    this.imageUrl,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);
}
