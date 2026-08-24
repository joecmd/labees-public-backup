// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_brands_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AllBrandsResponseModel _$AllBrandsResponseModelFromJson(
  Map<String, dynamic> json,
) => AllBrandsResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AllBrandsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

AllBrandsDataModel _$AllBrandsDataModelFromJson(Map<String, dynamic> json) =>
    AllBrandsDataModel(
      brands: (json['brands'] as List<dynamic>?)
          ?.map((e) => BrandModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );
