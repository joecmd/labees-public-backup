import 'package:json_annotation/json_annotation.dart';

part 'banner_model.g.dart';

@JsonSerializable(createToJson: false)
class BannerModel {
  final String? id;
  final String? imageUrl;
  final BannerActionModel? action;
  final bool? isActive;
  final int? order;

  BannerModel({this.id, this.imageUrl, this.action, this.isActive, this.order});

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class BannerActionModel {
  final String? type; // "product" or "brand"
  final String? entityId;

  BannerActionModel({this.type, this.entityId});

  factory BannerActionModel.fromJson(Map<String, dynamic> json) =>
      _$BannerActionModelFromJson(json);
}
