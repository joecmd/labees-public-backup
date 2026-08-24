import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';

part 'brand_detail_model.g.dart';

// `name`/`description` are the bilingual `{en,ar}` object (mirrors [BrandModel];
// `/brands/me` is fetched with `localized=false`) so the edit form can show and
// update both languages. contact/location/social round-trip from [BrandModel].
@JsonSerializable()
class BrandDetailModel {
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

  const BrandDetailModel({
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

  factory BrandDetailModel.fromJson(Map<String, dynamic> json) =>
      _$BrandDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandDetailModelToJson(this);
}
