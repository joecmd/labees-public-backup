// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'broadcast_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BroadcastRequestModel _$BroadcastRequestModelFromJson(
  Map<String, dynamic> json,
) => BroadcastRequestModel(
  title: json['title'] as String,
  body: json['body'] as String,
  targetType: json['targetType'] as String? ?? 'none',
  targetId: json['targetId'] as String?,
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$BroadcastRequestModelToJson(
  BroadcastRequestModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'body': instance.body,
  'targetType': instance.targetType,
  'targetId': ?instance.targetId,
  'imageUrl': ?instance.imageUrl,
};
