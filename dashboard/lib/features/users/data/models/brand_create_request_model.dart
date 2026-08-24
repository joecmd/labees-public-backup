import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';

part 'brand_create_request_model.g.dart';

/// Arabic name is intentionally omitted at creation per spec —
/// populated with English-only: BrandName(en: BrandNameLocale(name: storeName), ar: BrandNameLocale(name: ''))
@JsonSerializable(includeIfNull: false)
class BrandCreateRequestModel {
  final BrandName name;
  final BrandName? description;
  final String? logoUrl;
  final List<String> categoryIds;
  final BrandContact? contact;
  final BrandLocation? location;
  final List<SocialLink>? socialLinks;

  /// Id of the brand owner user this brand belongs to. Set by the cubit from
  /// the user created by `POST /admin/brand-owners`, then sent with
  /// `POST /brands` so the backend links the brand to that owner. Required —
  /// a brand cannot be created without an owner to attach it to.
  final String ownerId;

  /// The vendor's commission tier. Required by the backend on brand creation;
  /// serialized as its wire value (e.g. `tier_15`).
  final CommissionPlan commissionPlan;

  const BrandCreateRequestModel({
    required this.name,
    this.description,
    this.logoUrl,
    required this.categoryIds,
    this.contact,
    this.location,
    this.socialLinks,
    required this.ownerId,
    required this.commissionPlan,
  });

  factory BrandCreateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$BrandCreateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandCreateRequestModelToJson(this);
}
