import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/user_model.dart';

part 'get_profile_response_model.g.dart';

@JsonSerializable(createToJson: false)
class GetProfileResponseModel {
  bool? success;
  @JsonKey(name: "data")
  GetProfileDataModel? responseData;
  String? message;

  GetProfileResponseModel({this.responseData, this.success, this.message});

  factory GetProfileResponseModel.fromJson(Map<String, dynamic> json) =>
      _$GetProfileResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class GetProfileDataModel {
  @JsonKey(name: "user")
  UserModel? userData;

  GetProfileDataModel({this.userData});

  factory GetProfileDataModel.fromJson(Map<String, dynamic> json) =>
      _$GetProfileDataModelFromJson(json);
}
