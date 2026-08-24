import 'package:json_annotation/json_annotation.dart';

part 'change_password_request_body_model.g.dart';

@JsonSerializable(createFactory: false)
class ChangePasswordRequestBodyModel {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequestBodyModel({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => _$ChangePasswordRequestBodyModelToJson(this);
}
