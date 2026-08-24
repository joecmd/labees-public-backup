import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';

part 'brand_model.g.dart';

// `name`/`description` are the bilingual `{en:{name,description}, ar:{…}}`
// object — `GET /brands/me` is fetched with `localized=false` so both languages
// round-trip to the store-profile edit form. Per the v5 contract the read
// response nests the description inside `name.{locale}.description`; the
// separate `description` field is parsed too when the backend provides it.
@JsonSerializable()
class BrandModel {
  final String id;
  final BrandName? name;
  final BrandName? description;
  // Logo may arrive as `imageUrl` or `logoUrl` depending on the endpoint —
  // read `effectiveImageUrl` downstream to tolerate both.
  final String? imageUrl;
  final String? logoUrl;
  final String? coverUrl;
  final String? owner;
  final List<String>? categoryIds;
  final BrandContact? contact;
  final BrandLocation? location;
  final List<SocialLink>? socialLinks;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The logo URL, tolerant to the `imageUrl` / `logoUrl` key divergence.
  String? get effectiveImageUrl => imageUrl ?? logoUrl;

  const BrandModel({
    required this.id,
    this.name,
    this.description,
    this.imageUrl,
    this.logoUrl,
    this.coverUrl,
    this.owner,
    this.categoryIds,
    this.contact,
    this.location,
    this.socialLinks,
    this.createdAt,
    this.updatedAt,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandModelToJson(this);
}

@JsonSerializable()
class GetMyBrandData {
  final BrandModel brand;

  const GetMyBrandData({required this.brand});

  factory GetMyBrandData.fromJson(Map<String, dynamic> json) =>
      _$GetMyBrandDataFromJson(json);

  Map<String, dynamic> toJson() => _$GetMyBrandDataToJson(this);
}

@JsonSerializable()
class GetMyBrandApiResponse {
  final bool? success;

  @JsonKey(name: 'data')
  final GetMyBrandData? data;

  const GetMyBrandApiResponse({this.success, this.data});

  factory GetMyBrandApiResponse.fromJson(Map<String, dynamic> json) =>
      _$GetMyBrandApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetMyBrandApiResponseToJson(this);
}
