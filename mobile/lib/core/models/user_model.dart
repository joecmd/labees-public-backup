import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/features/profile/domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  String? id;
  String? fullName;
  String? email;
  String? gender;
  String? phoneNumber;
  DateTime? dob;
  String? role;
  DateTime? updatedAt;
  DateTime? createdAt;

  UserModel({
    this.id,
    this.fullName,
    this.email,
    this.gender,
    this.phoneNumber,
    this.dob,
    this.role,
    this.updatedAt,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toUser() {
    return UserEntity(
      id: id ?? '',
      fullName: fullName ?? '',
      email: email ?? '',
      gender: Gender.fromString(gender ?? ''),
      phoneNumber: phoneNumber ?? '',
      dateOfBirth: dob ?? DateTime.now(),
    );
  }
}
