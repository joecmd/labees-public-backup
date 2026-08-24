// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_password_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChangePasswordResponseModel _$ChangePasswordResponseModelFromJson(
  Map<String, dynamic> json,
) => ChangePasswordResponseModel(
  success: json['success'] as bool,
  data: ChangePasswordData.fromJson(json['data'] as Map<String, dynamic>),
);

ChangePasswordData _$ChangePasswordDataFromJson(Map<String, dynamic> json) =>
    ChangePasswordData(message: json['message'] as String);
