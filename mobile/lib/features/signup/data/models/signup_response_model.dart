import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/models/user_model.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';

part 'signup_response_model.g.dart';

@JsonSerializable(createToJson: false)
class SignupResponseModel {
  bool? success;
  @JsonKey(name: "data")
  SignupDataModel? responseData;

  SignupResponseModel({this.success, this.responseData});

  factory SignupResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SignupResponseModelFromJson(json);

  UserEntity toUser() {
    return UserEntity(
      id: responseData?.userData?.id ?? '',
      fullName: responseData?.userData?.fullName ?? '',
      email: responseData?.userData?.email ?? '',
      gender: Gender.fromString(responseData?.userData?.gender ?? ''),
      phoneNumber: responseData?.userData?.phoneNumber ?? '',
      dateOfBirth: responseData?.userData?.dob ?? DateTime.now(),
    );
  }
}

@JsonSerializable(createToJson: false)
class SignupDataModel {
  String? token;
  @JsonKey(name: "user")
  UserModel? userData;

  SignupDataModel({this.token, this.userData});

  factory SignupDataModel.fromJson(Map<String, dynamic> json) =>
      _$SignupDataModelFromJson(json);
}
