// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_owner_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandOwnerListItemModel _$BrandOwnerListItemModelFromJson(
  Map<String, dynamic> json,
) => BrandOwnerListItemModel(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  phoneNumber: json['phoneNumber'] as String?,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$BrandOwnerListItemModelToJson(
  BrandOwnerListItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
  'phoneNumber': instance.phoneNumber,
  'role': _$UserRoleEnumMap[instance.role]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
  UserRole.brandOwner: 'brand_owner',
  UserRole.brandMember: 'brand_member',
  UserRole.customer: 'customer',
};

BrandOwnersListResponseModel _$BrandOwnersListResponseModelFromJson(
  Map<String, dynamic> json,
) => BrandOwnersListResponseModel(
  brandOwners: (json['brandOwners'] as List<dynamic>)
      .map((e) => BrandOwnerListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$BrandOwnersListResponseModelToJson(
  BrandOwnersListResponseModel instance,
) => <String, dynamic>{
  'brandOwners': instance.brandOwners,
  'pagination': instance.pagination,
};

BrandOwnersListApiResponse _$BrandOwnersListApiResponseFromJson(
  Map<String, dynamic> json,
) => BrandOwnersListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandOwnersListResponseModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$BrandOwnersListApiResponseToJson(
  BrandOwnersListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
