// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'missing_item_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MissingItemRequestModel _$MissingItemRequestModelFromJson(
  Map<String, dynamic> json,
) => MissingItemRequestModel(
  orderItemIndex: (json['orderItemIndex'] as num).toInt(),
  notes: json['notes'] as String?,
  fileIds: (json['fileIds'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$MissingItemRequestModelToJson(
  MissingItemRequestModel instance,
) => <String, dynamic>{
  'orderItemIndex': instance.orderItemIndex,
  'notes': ?instance.notes,
  'fileIds': ?instance.fileIds,
};
