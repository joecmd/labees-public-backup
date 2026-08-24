// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_settings_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateSettingsRequestModel _$UpdateSettingsRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateSettingsRequestModel(
  shippingFee: (json['shippingFee'] as num?)?.toDouble(),
  supportPhone: json['supportPhone'] as String?,
  supportEmail: json['supportEmail'] as String?,
);

Map<String, dynamic> _$UpdateSettingsRequestModelToJson(
  UpdateSettingsRequestModel instance,
) => <String, dynamic>{
  'shippingFee': ?instance.shippingFee,
  'supportPhone': ?instance.supportPhone,
  'supportEmail': ?instance.supportEmail,
};
