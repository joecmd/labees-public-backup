// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'damaged_item_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DamagedItemRequestModel _$DamagedItemRequestModelFromJson(
  Map<String, dynamic> json,
) => DamagedItemRequestModel(
  orderItemIndex: (json['orderItemIndex'] as num).toInt(),
  fileIds: (json['fileIds'] as List<dynamic>).map((e) => e as String).toList(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$DamagedItemRequestModelToJson(
  DamagedItemRequestModel instance,
) => <String, dynamic>{
  'orderItemIndex': instance.orderItemIndex,
  'fileIds': instance.fileIds,
  'notes': ?instance.notes,
};
