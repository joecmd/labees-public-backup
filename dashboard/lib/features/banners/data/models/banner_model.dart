import 'package:json_annotation/json_annotation.dart';

part 'banner_model.g.dart';

/// Admin banner list item (`GET /banners/admin`).
@JsonSerializable(createToJson: false)
class BannerModel {
  final String id;
  final String imageUrl;
  final String surface;
  final String mediaType;
  final String placement;
  final String? title;
  final String? subtitle;
  final String? buttonLabel;
  final String? linkUrl;
  final String? entityType; // 'product' | 'brand' | null (plain promo)
  final String? entityId;
  final bool isActive;
  final int order;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    this.surface = 'mobile',
    this.mediaType = 'image',
    this.placement = 'mobileHome',
    this.title,
    this.subtitle,
    this.buttonLabel,
    this.linkUrl,
    this.entityType,
    this.entityId,
    this.isActive = true,
    this.order = 0,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);
}

/// Envelope: `{ success, data: { banners: [...], pagination } }`.
@JsonSerializable(createToJson: false)
class BannersListResponse {
  final bool? success;
  final BannersListData? data;

  const BannersListResponse({this.success, this.data});

  factory BannersListResponse.fromJson(Map<String, dynamic> json) =>
      _$BannersListResponseFromJson(json);
}

@JsonSerializable(createToJson: false)
class BannersListData {
  final List<BannerModel>? banners;

  const BannersListData({this.banners});

  factory BannersListData.fromJson(Map<String, dynamic> json) =>
      _$BannersListDataFromJson(json);
}
