import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/home/data/models/home_section_entry_model.dart';

part 'home_sections_response_model.g.dart';

@JsonSerializable(createToJson: false)
class HomeSectionsResponseModel {
  final bool? success;
  final HomeSectionsDataModel? data;

  const HomeSectionsResponseModel({this.success, this.data});

  factory HomeSectionsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class HomeSectionsDataModel {
  final List<HomeSectionEntryModel> curatedCampaign;
  final List<HomeSectionEntryModel> popularBrands;
  final List<HomeSectionEntryModel> hotPicks;
  final List<HomeSectionEntryModel> latestDrops;

  const HomeSectionsDataModel({
    this.curatedCampaign = const [],
    this.popularBrands = const [],
    this.hotPicks = const [],
    this.latestDrops = const [],
  });

  factory HomeSectionsDataModel.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionsDataModelFromJson(json);
}
