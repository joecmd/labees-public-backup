// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_info_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactInfoResponseModel _$ContactInfoResponseModelFromJson(
  Map<String, dynamic> json,
) => ContactInfoResponseModel(
  success: json['success'] as bool,
  data: ContactInfoModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ContactInfoResponseModelToJson(
  ContactInfoResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
