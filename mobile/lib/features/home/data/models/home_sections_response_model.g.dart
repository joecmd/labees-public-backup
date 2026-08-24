// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_sections_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeSectionsResponseModel _$HomeSectionsResponseModelFromJson(
  Map<String, dynamic> json,
) => HomeSectionsResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : HomeSectionsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

HomeSectionsDataModel _$HomeSectionsDataModelFromJson(
  Map<String, dynamic> json,
) => HomeSectionsDataModel(
  curatedCampaign:
      (json['curatedCampaign'] as List<dynamic>?)
          ?.map(
            (e) => HomeSectionEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  popularBrands:
      (json['popularBrands'] as List<dynamic>?)
          ?.map(
            (e) => HomeSectionEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  hotPicks:
      (json['hotPicks'] as List<dynamic>?)
          ?.map(
            (e) => HomeSectionEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  latestDrops:
      (json['latestDrops'] as List<dynamic>?)
          ?.map(
            (e) => HomeSectionEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);
