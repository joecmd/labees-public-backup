// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'decline_order_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeclineOrderRequestModel _$DeclineOrderRequestModelFromJson(
  Map<String, dynamic> json,
) => DeclineOrderRequestModel(
  reason: json['reason'] as String?,
  comments: json['comments'] as String?,
);

Map<String, dynamic> _$DeclineOrderRequestModelToJson(
  DeclineOrderRequestModel instance,
) => <String, dynamic>{
  'reason': ?instance.reason,
  'comments': ?instance.comments,
};
