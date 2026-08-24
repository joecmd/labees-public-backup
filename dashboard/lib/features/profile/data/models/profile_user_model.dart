import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/profile/data/models/notification_preferences_model.dart';

part 'profile_user_model.g.dart';

@JsonSerializable()
class ProfileUserModel {
  final String id;
  final String fullName;
  final String email;
  final Gender? gender;
  final String? phoneNumber;
  final DateTime? dob;
  final String? avatarUrl;
  final NotificationPreferences? notificationPreferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProfileUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.gender,
    this.phoneNumber,
    this.dob,
    this.avatarUrl,
    this.notificationPreferences,
    this.createdAt,
    this.updatedAt,
  });

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileUserModelToJson(this);
}

/// Wraps the `data.user` nesting from `GET /users/profile` and `PUT /users/profile`.
@JsonSerializable()
class ProfileUserDataWrapper {
  final ProfileUserModel? user;

  const ProfileUserDataWrapper({this.user});

  factory ProfileUserDataWrapper.fromJson(Map<String, dynamic> json) =>
      _$ProfileUserDataWrapperFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileUserDataWrapperToJson(this);
}

@JsonSerializable()
class ProfileApiResponse {
  final bool? success;
  final ProfileUserDataWrapper? data;

  const ProfileApiResponse({this.success, this.data});

  factory ProfileApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ProfileApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileApiResponseToJson(this);
}
