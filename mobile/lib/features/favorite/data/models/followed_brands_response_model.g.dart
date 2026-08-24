// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'followed_brands_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FollowedBrandsResponseModel _$FollowedBrandsResponseModelFromJson(
  Map<String, dynamic> json,
) => FollowedBrandsResponseModel(
  success: json['success'] as bool,
  data: FollowedBrandsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

FollowedBrandsDataModel _$FollowedBrandsDataModelFromJson(
  Map<String, dynamic> json,
) => FollowedBrandsDataModel(
  brands: (json['brands'] as List<dynamic>)
      .map((e) => FollowedBrandModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);

FollowedBrandModel _$FollowedBrandModelFromJson(Map<String, dynamic> json) =>
    FollowedBrandModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      isFollowing: json['isFollowing'] as bool,
    );
