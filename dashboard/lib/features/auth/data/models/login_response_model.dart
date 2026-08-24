import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginUserModel {
  final String id;
  final String fullName;
  final String email;
  final Gender? gender;
  final String? phoneNumber;
  final DateTime? dob;
  final UserRole? role;
  final DateTime? createdAt;

  const LoginUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.gender,
    this.phoneNumber,
    this.dob,
    this.role,
    this.createdAt,
  });

  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginUserModelToJson(this);
}

@JsonSerializable()
class LoginResponseModel {
  final LoginUserModel user;
  final String token;
  final bool brandSetupRequired;

  const LoginResponseModel({
    required this.user,
    required this.token,
    this.brandSetupRequired = false,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseModelToJson(this);
}

/// Top-level API envelope: { "success": true, "data": { ... } }
@JsonSerializable()
class LoginApiResponse {
  final bool? success;
  final LoginResponseModel? data;

  const LoginApiResponse({this.success, this.data});

  factory LoginApiResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginApiResponseToJson(this);
}
