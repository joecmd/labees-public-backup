import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/user_model.dart';

part 'update_profile_response_model.g.dart';

@JsonSerializable(createToJson: false)
class UpdateProfileResponseModel {
  bool? success;
  @JsonKey(name: "data")
  UpdateProfileDataModel? responseData;
  String? message;

  UpdateProfileResponseModel({this.responseData, this.success, this.message});

  factory UpdateProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class UpdateProfileDataModel {
  @JsonKey(name: "user")
  UserModel? userData;

  UpdateProfileDataModel({this.userData});

  factory UpdateProfileDataModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileDataModelFromJson(json);
}
