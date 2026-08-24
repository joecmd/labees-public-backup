// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      badge: json['badge'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      cta: json['cta'] == null
          ? null
          : NotificationCtaModel.fromJson(json['cta'] as Map<String, dynamic>),
      imageUrl: json['imageUrl'] as String?,
      isRead: json['isRead'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'badge': instance.badge,
      'title': instance.title,
      'body': instance.body,
      'cta': instance.cta,
      'imageUrl': instance.imageUrl,
      'isRead': instance.isRead,
      'createdAt': instance.createdAt.toIso8601String(),
    };
