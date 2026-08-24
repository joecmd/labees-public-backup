// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signup_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignupResponseModel _$SignupResponseModelFromJson(Map<String, dynamic> json) =>
    SignupResponseModel(
      success: json['success'] as bool?,
      responseData: json['data'] == null
          ? null
          : SignupDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );

SignupDataModel _$SignupDataModelFromJson(Map<String, dynamic> json) =>
    SignupDataModel(
      token: json['token'] as String?,
      userData: json['user'] == null
          ? null
          : UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
