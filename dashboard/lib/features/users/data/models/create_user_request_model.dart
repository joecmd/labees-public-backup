import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'create_user_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CreateUserRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final String phoneNumber;
  final Gender? gender;
  final String? dob;
  final UserRole role;

  const CreateUserRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.phoneNumber,
    this.gender,
    this.dob,
    required this.role,
  });

  factory CreateUserRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateUserRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserRequestModelToJson(this);
}

@JsonSerializable()
class CreateUserResponseModel {
  final String id;
  final String fullName;
  final String email;

  const CreateUserResponseModel({
    required this.id,
    required this.fullName,
    required this.email,
  });

  factory CreateUserResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CreateUserResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserResponseModelToJson(this);
}

@JsonSerializable()
class CreateUserResponseDataModel {
  final CreateUserResponseModel? user;

  const CreateUserResponseDataModel({this.user});

  factory CreateUserResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$CreateUserResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserResponseDataModelToJson(this);
}

@JsonSerializable()
class CreateUserApiResponse {
  final bool? success;
  final CreateUserResponseDataModel? data;

  const CreateUserApiResponse({this.success, this.data});

  factory CreateUserApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateUserApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserApiResponseToJson(this);
}
