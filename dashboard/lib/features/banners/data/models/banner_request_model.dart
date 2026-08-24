import 'package:json_annotation/json_annotation.dart';

part 'banner_request_model.g.dart';

/// Body for `POST /banners/admin` and `PUT /banners/admin/:id`.
/// entityType/entityId are optional — omit for a plain promo banner.
@JsonSerializable(createFactory: false)
class BannerRequestModel {
  final String imageUrl;
  final String surface;
  final String mediaType;
  final String placement;
  @JsonKey(includeIfNull: false)
  final String? title;
  @JsonKey(includeIfNull: false)
  final String? subtitle;
  @JsonKey(includeIfNull: false)
  final String? buttonLabel;
  @JsonKey(includeIfNull: false)
  final String? linkUrl;
  final String? entityType;
  final String? entityId;
  final bool isActive;
  final int order;

  const BannerRequestModel({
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

  Map<String, dynamic> toJson() => _$BannerRequestModelToJson(this);
}
