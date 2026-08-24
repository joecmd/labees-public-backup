// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banners_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannersResponseModel _$BannersResponseModelFromJson(
  Map<String, dynamic> json,
) => BannersResponseModel(
  success: json['success'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);
