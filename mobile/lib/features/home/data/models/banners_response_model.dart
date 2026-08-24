import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/home/data/models/banner_model.dart';

part 'banners_response_model.g.dart';

@JsonSerializable(createToJson: false)
class BannersResponseModel {
  final bool? success;
  final List<BannerModel>? data;

  BannersResponseModel({required this.success, required this.data});

  factory BannersResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BannersResponseModelFromJson(json);
}
