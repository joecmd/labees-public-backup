// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSettingsModel _$AdminSettingsModelFromJson(Map<String, dynamic> json) =>
    AdminSettingsModel(
      shippingFee: (json['shippingFee'] as num).toDouble(),
      supportPhone: json['supportPhone'] as String,
      supportEmail: json['supportEmail'] as String,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$AdminSettingsModelToJson(AdminSettingsModel instance) =>
    <String, dynamic>{
      'shippingFee': instance.shippingFee,
      'supportPhone': instance.supportPhone,
      'supportEmail': instance.supportEmail,
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

AdminSettingsApiResponse _$AdminSettingsApiResponseFromJson(
  Map<String, dynamic> json,
) => AdminSettingsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AdminSettingsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdminSettingsApiResponseToJson(
  AdminSettingsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
