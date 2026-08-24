import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_brand_owner_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateBrandOwnerRequestModel {
  final String? fullName;
  final String? phoneNumber;
  final Gender? gender;

  const UpdateBrandOwnerRequestModel({
    this.fullName,
    this.phoneNumber,
    this.gender,
  });

  factory UpdateBrandOwnerRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateBrandOwnerRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateBrandOwnerRequestModelToJson(this);
}
