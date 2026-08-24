import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'brand_owner_list_item_model.g.dart';

@JsonSerializable()
class BrandOwnerListItemModel {
  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final UserRole role;
  final DateTime createdAt;

  const BrandOwnerListItemModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    required this.role,
    required this.createdAt,
  });

  factory BrandOwnerListItemModel.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnerListItemModelToJson(this);
}

@JsonSerializable()
class BrandOwnersListResponseModel {
  final List<BrandOwnerListItemModel> brandOwners;
  final PaginationModel pagination;

  const BrandOwnersListResponseModel({
    required this.brandOwners,
    required this.pagination,
  });

  factory BrandOwnersListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnersListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnersListResponseModelToJson(this);
}

@JsonSerializable()
class BrandOwnersListApiResponse {
  final bool? success;
  final BrandOwnersListResponseModel? data;

  const BrandOwnersListApiResponse({this.success, this.data});

  factory BrandOwnersListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnersListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BrandOwnersListApiResponseToJson(this);
}
