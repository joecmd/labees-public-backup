import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/pagination_model.dart';

part 'all_brands_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AllBrandsResponseModel {
  final bool? success;
  final AllBrandsDataModel? data;

  AllBrandsResponseModel({required this.success, required this.data});

  factory AllBrandsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AllBrandsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AllBrandsDataModel {
  final List<BrandModel>? brands;
  final PaginationModel? pagination;

  AllBrandsDataModel({required this.brands, required this.pagination});

  factory AllBrandsDataModel.fromJson(Map<String, dynamic> json) =>
      _$AllBrandsDataModelFromJson(json);
}
