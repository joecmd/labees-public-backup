// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_password_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePasswordRequestModel _$ChangePasswordRequestModelFromJson(
  Map<String, dynamic> json,
) => ChangePasswordRequestModel(
  currentPassword: json['currentPassword'] as String,
  newPassword: json['newPassword'] as String,
);

Map<String, dynamic> _$ChangePasswordRequestModelToJson(
  ChangePasswordRequestModel instance,
) => <String, dynamic>{
  'currentPassword': instance.currentPassword,
  'newPassword': instance.newPassword,
};

ChangePasswordApiResponse _$ChangePasswordApiResponseFromJson(
  Map<String, dynamic> json,
) => ChangePasswordApiResponse(success: json['success'] as bool?);

Map<String, dynamic> _$ChangePasswordApiResponseToJson(
  ChangePasswordApiResponse instance,
) => <String, dynamic>{'success': instance.success};
