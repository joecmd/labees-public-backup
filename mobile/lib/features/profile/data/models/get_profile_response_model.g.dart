// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_profile_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetProfileResponseModel _$GetProfileResponseModelFromJson(
  Map<String, dynamic> json,
) => GetProfileResponseModel(
  responseData: json['data'] == null
      ? null
      : GetProfileDataModel.fromJson(json['data'] as Map<String, dynamic>),
  success: json['success'] as bool?,
  message: json['message'] as String?,
);

GetProfileDataModel _$GetProfileDataModelFromJson(Map<String, dynamic> json) =>
    GetProfileDataModel(
      userData: json['user'] == null
          ? null
          : UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
