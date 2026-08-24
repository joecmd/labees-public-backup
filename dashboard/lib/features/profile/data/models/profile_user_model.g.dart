// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileUserModel _$ProfileUserModelFromJson(Map<String, dynamic> json) =>
    ProfileUserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      phoneNumber: json['phoneNumber'] as String?,
      dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
      avatarUrl: json['avatarUrl'] as String?,
      notificationPreferences: json['notificationPreferences'] == null
          ? null
          : NotificationPreferences.fromJson(
              json['notificationPreferences'] as Map<String, dynamic>,
            ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ProfileUserModelToJson(ProfileUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'email': instance.email,
      'gender': _$GenderEnumMap[instance.gender],
      'phoneNumber': instance.phoneNumber,
      'dob': instance.dob?.toIso8601String(),
      'avatarUrl': instance.avatarUrl,
      'notificationPreferences': instance.notificationPreferences,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

ProfileUserDataWrapper _$ProfileUserDataWrapperFromJson(
  Map<String, dynamic> json,
) => ProfileUserDataWrapper(
  user: json['user'] == null
      ? null
      : ProfileUserModel.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileUserDataWrapperToJson(
  ProfileUserDataWrapper instance,
) => <String, dynamic>{'user': instance.user};

ProfileApiResponse _$ProfileApiResponseFromJson(Map<String, dynamic> json) =>
    ProfileApiResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : ProfileUserDataWrapper.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ProfileApiResponseToJson(ProfileApiResponse instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};
