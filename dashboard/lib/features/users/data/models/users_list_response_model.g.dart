// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'users_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UsersListResponseModel _$UsersListResponseModelFromJson(
  Map<String, dynamic> json,
) => UsersListResponseModel(
  users: (json['users'] as List<dynamic>)
      .map((e) => AdminUserModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$UsersListResponseModelToJson(
  UsersListResponseModel instance,
) => <String, dynamic>{
  'users': instance.users,
  'pagination': instance.pagination,
};

AdminUsersListApiResponse _$AdminUsersListApiResponseFromJson(
  Map<String, dynamic> json,
) => AdminUsersListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : UsersListResponseModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AdminUsersListApiResponseToJson(
  AdminUsersListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
