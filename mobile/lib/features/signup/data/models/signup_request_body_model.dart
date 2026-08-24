import 'package:json_annotation/json_annotation.dart';

part 'signup_request_body_model.g.dart';

@JsonSerializable(createFactory: false, includeIfNull: false)
class SignupRequestBodyModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String password;
  final String confirmPassword;
  final String firebaseIdToken;

  SignupRequestBodyModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.confirmPassword,
    required this.firebaseIdToken,
  });

  Map<String, dynamic> toJson() => _$SignupRequestBodyModelToJson(this);
}
