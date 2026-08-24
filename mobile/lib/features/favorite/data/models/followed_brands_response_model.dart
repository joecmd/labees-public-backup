import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart'
    show PaginationModel;

part 'followed_brands_response_model.g.dart';

// Response model for followed brands list
// Part of Phase 7 — User Story 4: View & Manage Followed Brands (T079)

@JsonSerializable(createToJson: false)
class FollowedBrandsResponseModel {
  final bool success;
  final FollowedBrandsDataModel data;

  FollowedBrandsResponseModel({required this.success, required this.data});

  factory FollowedBrandsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$FollowedBrandsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FollowedBrandsDataModel {
  final List<FollowedBrandModel> brands;
  final PaginationModel? pagination;

  FollowedBrandsDataModel({required this.brands, this.pagination});

  factory FollowedBrandsDataModel.fromJson(Map<String, dynamic> json) =>
      _$FollowedBrandsDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class FollowedBrandModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? coverImageUrl;
  final bool isFollowing;

  FollowedBrandModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.coverImageUrl,
    required this.isFollowing,
  });

  factory FollowedBrandModel.fromJson(Map<String, dynamic> json) =>
      _$FollowedBrandModelFromJson(json);
}
