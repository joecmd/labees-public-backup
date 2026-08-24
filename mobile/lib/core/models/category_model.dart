import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

@JsonSerializable(createToJson: false)
class CategoryModel {
  final String? id;
  final String? name;
  final String? imageUrl;
  final String? slug;
  final String? content;
  final int? productCount;
  @JsonKey(name: 'parentId')
  final String? parentId;
  final int? level;
  final bool? isActive;
  final int? sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CategoryModel({
    this.id,
    this.name,
    this.imageUrl,
    this.slug,
    this.content,
    this.productCount,
    this.parentId,
    this.level,
    this.isActive,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
}