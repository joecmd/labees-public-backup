import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/user_model.dart';

part 'login_response_model.g.dart';

@JsonSerializable(createToJson: false)
class LoginResponseModel {
  bool? success;
  @JsonKey(name: "data")
  LoginDataModel? responseData;

  LoginResponseModel({this.responseData, this.success});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class LoginDataModel {
  String? token;
  @JsonKey(name: "user")
  UserModel? userData;

  LoginDataModel({this.token, this.userData});

  factory LoginDataModel.fromJson(Map<String, dynamic> json) =>
      _$LoginDataModelFromJson(json);
}
