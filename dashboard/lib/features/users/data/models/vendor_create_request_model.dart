import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';

part 'vendor_create_request_model.g.dart';

@JsonSerializable()
class VendorCreateRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final String phoneNumber;
  final Gender gender;
  final String dob;

  const VendorCreateRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.phoneNumber,
    required this.gender,
    required this.dob,
  });

  factory VendorCreateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$VendorCreateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorCreateRequestModelToJson(this);
}

/// Response for `POST /admin/brand-owners`. The payload mirrors
/// `GET /admin/brand-owners/:id` exactly — `data: { brandOwner: {...} }` — so it
/// reuses [BrandOwnerDetailData] / [BrandOwnerDetailModel] rather than a
/// duplicate model. `brandId`/`brand` are `null` at creation (the brand is
/// created separately via `POST /brands`).
@JsonSerializable()
class CreateBrandOwnerApiResponse {
  final bool? success;
  final BrandOwnerDetailData? data;

  const CreateBrandOwnerApiResponse({this.success, this.data});

  factory CreateBrandOwnerApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateBrandOwnerApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateBrandOwnerApiResponseToJson(this);
}
