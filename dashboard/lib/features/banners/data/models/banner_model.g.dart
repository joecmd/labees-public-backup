// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => BannerModel(
  id: json['id'] as String,
  imageUrl: json['imageUrl'] as String,
  surface: json['surface'] as String? ?? 'mobile',
  mediaType: json['mediaType'] as String? ?? 'image',
  placement: json['placement'] as String? ?? 'mobileHome',
  title: json['title'] as String?,
  subtitle: json['subtitle'] as String?,
  buttonLabel: json['buttonLabel'] as String?,
  linkUrl: json['linkUrl'] as String?,
  entityType: json['entityType'] as String?,
  entityId: json['entityId'] as String?,
  isActive: json['isActive'] as bool? ?? true,
  order: (json['order'] as num?)?.toInt() ?? 0,
);

BannersListResponse _$BannersListResponseFromJson(Map<String, dynamic> json) =>
    BannersListResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : BannersListData.fromJson(json['data'] as Map<String, dynamic>),
    );

BannersListData _$BannersListDataFromJson(Map<String, dynamic> json) =>
    BannersListData(
      banners: (json['banners'] as List<dynamic>?)
          ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
