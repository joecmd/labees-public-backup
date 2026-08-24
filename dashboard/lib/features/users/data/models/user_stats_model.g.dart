// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserStatsModel _$UserStatsModelFromJson(Map<String, dynamic> json) =>
    UserStatsModel(
      period: $enumDecodeNullable(_$DashboardPeriodEnumMap, json['period']),
      totalCustomers: (json['totalCustomers'] as num).toInt(),
      totalBrandOwners: (json['totalBrandOwners'] as num).toInt(),
      totalAdmins: (json['totalAdmins'] as num).toInt(),
      suspendedUsers: (json['suspendedUsers'] as num).toInt(),
      newRegistrations: (json['newRegistrations'] as num).toInt(),
    );

Map<String, dynamic> _$UserStatsModelToJson(UserStatsModel instance) =>
    <String, dynamic>{
      'period': _$DashboardPeriodEnumMap[instance.period],
      'totalCustomers': instance.totalCustomers,
      'totalBrandOwners': instance.totalBrandOwners,
      'totalAdmins': instance.totalAdmins,
      'suspendedUsers': instance.suspendedUsers,
      'newRegistrations': instance.newRegistrations,
    };

const _$DashboardPeriodEnumMap = {
  DashboardPeriod.daily: 'daily',
  DashboardPeriod.weekly: 'weekly',
  DashboardPeriod.monthly: 'monthly',
  DashboardPeriod.yearly: 'yearly',
};

UserStatsApiResponse _$UserStatsApiResponseFromJson(
  Map<String, dynamic> json,
) => UserStatsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : UserStatsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserStatsApiResponseToJson(
  UserStatsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
