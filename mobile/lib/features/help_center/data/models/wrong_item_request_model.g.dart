// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wrong_item_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WrongItemRequestModel _$WrongItemRequestModelFromJson(
  Map<String, dynamic> json,
) => WrongItemRequestModel(
  orderItemIndex: (json['orderItemIndex'] as num).toInt(),
  resolution: $enumDecode(_$WrongItemResolutionEnumMap, json['resolution']),
  fileIds: (json['fileIds'] as List<dynamic>).map((e) => e as String).toList(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$WrongItemRequestModelToJson(
  WrongItemRequestModel instance,
) => <String, dynamic>{
  'orderItemIndex': instance.orderItemIndex,
  'resolution': _$WrongItemResolutionEnumMap[instance.resolution]!,
  'fileIds': instance.fileIds,
  'notes': ?instance.notes,
};

const _$WrongItemResolutionEnumMap = {
  WrongItemResolution.exchange: 'exchange',
  WrongItemResolution.refund: 'refund',
};
