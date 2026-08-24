import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';
import 'package:labees_dashboard/features/users/data/models/admin_user_model.dart';

part 'users_list_response_model.g.dart';

@JsonSerializable()
class UsersListResponseModel {
  final List<AdminUserModel> users;
  final PaginationModel pagination;

  const UsersListResponseModel({required this.users, required this.pagination});

  factory UsersListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$UsersListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$UsersListResponseModelToJson(this);
}

@JsonSerializable()
class AdminUsersListApiResponse {
  final bool? success;
  final UsersListResponseModel? data;

  const AdminUsersListApiResponse({this.success, this.data});

  factory AdminUsersListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminUsersListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUsersListApiResponseToJson(this);
}
