import 'package:json_annotation/json_annotation.dart';

part 'change_password_request_model.g.dart';

@JsonSerializable()
class ChangePasswordRequestModel {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordRequestModel({
    required this.currentPassword,
    required this.newPassword,
  });

  factory ChangePasswordRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordRequestModelToJson(this);
}

/// Wraps `{ success, data: { message } }` from `POST /auth/change-password`.
@JsonSerializable()
class ChangePasswordApiResponse {
  final bool? success;

  const ChangePasswordApiResponse({this.success});

  factory ChangePasswordApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChangePasswordApiResponseToJson(this);
}
