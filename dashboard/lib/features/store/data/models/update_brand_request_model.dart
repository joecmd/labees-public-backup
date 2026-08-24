import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';

part 'update_brand_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateBrandRequestModel {
  final BrandName? name;
  final BrandName? description;
  final String? imageUrl;
  final String? logoUrl;
  final String? coverUrl;
  final List<String>? categoryIds;
  final BrandContact? contact;
  final BrandLocation? location;
  final List<SocialLink>? socialLinks;
  final bool? onboardingComplete;

  const UpdateBrandRequestModel({
    this.name,
    this.description,
    this.imageUrl,
    this.logoUrl,
    this.coverUrl,
    this.categoryIds,
    this.contact,
    this.location,
    this.socialLinks,
    this.onboardingComplete,
  });

  factory UpdateBrandRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateBrandRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBrandRequestModelToJson(this);
}

@JsonSerializable()
class UpdateBrandApiResponse {
  final bool? success;

  const UpdateBrandApiResponse({this.success});

  factory UpdateBrandApiResponse.fromJson(Map<String, dynamic> json) =>
      _$UpdateBrandApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBrandApiResponseToJson(this);
}
