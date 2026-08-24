import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'user_stats_model.g.dart';

@JsonSerializable()
class UserStatsModel {
  final DashboardPeriod? period;
  final int totalCustomers;
  final int totalBrandOwners;
  final int totalAdmins;
  final int suspendedUsers;
  final int newRegistrations;

  const UserStatsModel({
    required this.period,
    required this.totalCustomers,
    required this.totalBrandOwners,
    required this.totalAdmins,
    required this.suspendedUsers,
    required this.newRegistrations,
  });

  factory UserStatsModel.fromJson(Map<String, dynamic> json) =>
      _$UserStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserStatsModelToJson(this);
}

@JsonSerializable()
class UserStatsApiResponse {
  final bool? success;
  final UserStatsModel? data;

  const UserStatsApiResponse({this.success, this.data});

  factory UserStatsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$UserStatsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserStatsApiResponseToJson(this);
}
