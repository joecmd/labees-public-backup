import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'brand_owner_detail_model.g.dart';

@JsonSerializable()
class BrandSummaryModel {
  final String id;
  final String name;
  final bool couponsEnabled;

  const BrandSummaryModel({
    required this.id,
    required this.name,
    this.couponsEnabled = false,
  });

  factory BrandSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$BrandSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandSummaryModelToJson(this);
}

@JsonSerializable()
class BrandOwnerDetailModel {
  final String id;
  final String fullName;
  final String email;
  final Gender? gender;
  final String? phoneNumber;
  final DateTime? dob;
  final UserRole role;

  /// Top-level brandId returned alongside the nested brand object.
  final String? brandId;
  final BrandSummaryModel? brand;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BrandOwnerDetailModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.gender,
    this.phoneNumber,
    this.dob,
    required this.role,
    this.brandId,
    this.brand,
    required this.createdAt,
    this.updatedAt,
  });

  factory BrandOwnerDetailModel.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerDetailModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "brandOwner": {...} }`.
@JsonSerializable()
class BrandOwnerDetailData {
  final BrandOwnerDetailModel? brandOwner;

  const BrandOwnerDetailData({this.brandOwner});

  factory BrandOwnerDetailData.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerDetailDataToJson(this);
}

@JsonSerializable()
class BrandOwnerDetailApiResponse {
  final bool? success;
  final BrandOwnerDetailData? data;

  const BrandOwnerDetailApiResponse({this.success, this.data});

  factory BrandOwnerDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerDetailApiResponseToJson(this);
}
