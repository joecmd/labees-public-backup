// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => BannerModel(
  id: json['id'] as String?,
  imageUrl: json['imageUrl'] as String?,
  action: json['action'] == null
      ? null
      : BannerActionModel.fromJson(json['action'] as Map<String, dynamic>),
  isActive: json['isActive'] as bool?,
  order: (json['order'] as num?)?.toInt(),
);

BannerActionModel _$BannerActionModelFromJson(Map<String, dynamic> json) =>
    BannerActionModel(
      type: json['type'] as String?,
      entityId: json['entityId'] as String?,
    );
