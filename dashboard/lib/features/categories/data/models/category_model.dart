import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/network/models/category_content_model.dart';
import 'package:labees_dashboard/core/network/models/pagination_model.dart';

part 'category_model.g.dart';

/// `content` is parsed tolerantly because the same `GET /categories` endpoint
/// returns either shape depending on the `localized` query param:
/// - `localized=true` (product pickers, default) → a flat localized `String`.
/// - `localized=false` (categories management) → the bilingual `{en,ar}` object.
/// [content] holds the string form (only mapped field for the `content` key);
/// [contentObject] holds the bilingual form, populated in [CategoryModel.fromJson]
/// to avoid two fields claiming the same JSON key.
String? _contentStringOrNull(Object? value) => value is String ? value : null;

@JsonSerializable()
class CategoryModel {
  final String id;
  final String slug;
  @JsonKey(fromJson: _contentStringOrNull)
  final String? content;

  /// Bilingual content, populated only when the response is non-localized
  /// (`localized=false`). Excluded from (de)serialization; set from the raw
  /// `content` map in [fromJson].
  @JsonKey(includeFromJson: false, includeToJson: false)
  final CategoryContent? contentObject;
  final String? imageUrl;
  final String? parent;
  @JsonKey(defaultValue: 0)
  final int level;
  final bool? isActive;
  final int? sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CategoryModel({
    required this.id,
    required this.slug,
    this.content,
    this.contentObject,
    this.imageUrl,
    this.parent,
    required this.level,
    this.isActive,
    this.sortOrder,
    this.createdAt,
    this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final model = _$CategoryModelFromJson(json);
    final raw = json['content'];
    if (raw is! Map) return model;
    return model._withContentObject(
      CategoryContent.fromJson(Map<String, dynamic>.from(raw)),
    );
  }

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);

  CategoryModel _withContentObject(CategoryContent value) => CategoryModel(
    id: id,
    slug: slug,
    content: content,
    contentObject: value,
    imageUrl: imageUrl,
    parent: parent,
    level: level,
    isActive: isActive,
    sortOrder: sortOrder,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

@JsonSerializable()
class CategoriesListData {
  final List<CategoryModel>? categories;
  final PaginationModel? pagination;

  const CategoriesListData({this.categories, this.pagination});

  factory CategoriesListData.fromJson(Map<String, dynamic> json) =>
      _$CategoriesListDataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoriesListDataToJson(this);
}

@JsonSerializable()
class CategoriesListApiResponse {
  final bool? success;
  final CategoriesListData? data;

  const CategoriesListApiResponse({this.success, this.data});

  factory CategoriesListApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CategoriesListApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CategoriesListApiResponseToJson(this);
}
