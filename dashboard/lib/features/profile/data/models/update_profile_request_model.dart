import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/profile/data/models/notification_preferences_model.dart';

part 'update_profile_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateProfileRequestModel {
  final String? fullName;
  final String? phoneNumber;
  final String? dob; // "yyyy-MM-dd" format
  final Gender? gender;
  final String? avatarUrl;
  final NotificationPreferences? notificationPreferences;

  const UpdateProfileRequestModel({
    this.fullName,
    this.phoneNumber,
    this.dob,
    this.gender,
    this.avatarUrl,
    this.notificationPreferences,
  });

  factory UpdateProfileRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProfileRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProfileRequestModelToJson(this);
}
