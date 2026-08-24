import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/category_content_model.dart';

part 'category_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CreateCategoryRequestModel {
  final CategoryContent content;
  final String slug;
  final String? imageUrl;
  final String? parentId;
  final int? sortOrder;

  const CreateCategoryRequestModel({
    required this.content,
    required this.slug,
    this.imageUrl,
    this.parentId,
    this.sortOrder,
  });

  factory CreateCategoryRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateCategoryRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCategoryRequestModelToJson(this);
}

@JsonSerializable(includeIfNull: false)
class UpdateCategoryRequestModel {
  final CategoryContent? content;
  final String? slug;
  final String? imageUrl;
  final bool? isActive;
  final int? sortOrder;

  const UpdateCategoryRequestModel({
    this.content,
    this.slug,
    this.imageUrl,
    this.isActive,
    this.sortOrder,
  });

  factory UpdateCategoryRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateCategoryRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCategoryRequestModelToJson(this);
}
