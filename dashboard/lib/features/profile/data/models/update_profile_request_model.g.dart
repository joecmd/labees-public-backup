// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_profile_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProfileRequestModel _$UpdateProfileRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateProfileRequestModel(
  fullName: json['fullName'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  dob: json['dob'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  avatarUrl: json['avatarUrl'] as String?,
  notificationPreferences: json['notificationPreferences'] == null
      ? null
      : NotificationPreferences.fromJson(
          json['notificationPreferences'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$UpdateProfileRequestModelToJson(
  UpdateProfileRequestModel instance,
) => <String, dynamic>{
  'fullName': ?instance.fullName,
  'phoneNumber': ?instance.phoneNumber,
  'dob': ?instance.dob,
  'gender': ?_$GenderEnumMap[instance.gender],
  'avatarUrl': ?instance.avatarUrl,
  'notificationPreferences': ?instance.notificationPreferences,
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};
