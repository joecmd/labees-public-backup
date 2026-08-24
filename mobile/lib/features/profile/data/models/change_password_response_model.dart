import 'package:json_annotation/json_annotation.dart';

part 'change_password_response_model.g.dart';

@JsonSerializable(createToJson: false)
class ChangePasswordResponseModel {
  final bool success;
  final ChangePasswordData data;

  ChangePasswordResponseModel({required this.success, required this.data});

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class ChangePasswordData {
  final String message;

  ChangePasswordData({required this.message});

  factory ChangePasswordData.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordDataFromJson(json);
}
