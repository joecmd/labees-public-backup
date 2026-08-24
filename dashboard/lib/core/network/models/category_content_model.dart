import 'package:json_annotation/json_annotation.dart';

part 'category_content_model.g.dart';

@JsonSerializable()
class CategoryLocaleContent {
  final String? name;
  final String? description;

  const CategoryLocaleContent({this.name, this.description});

  factory CategoryLocaleContent.fromJson(Map<String, dynamic> json) =>
      _$CategoryLocaleContentFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryLocaleContentToJson(this);
}

@JsonSerializable()
class CategoryContent {
  final CategoryLocaleContent? en;
  final CategoryLocaleContent? ar;

  const CategoryContent({this.en, this.ar});

  factory CategoryContent.fromJson(Map<String, dynamic> json) =>
      _$CategoryContentFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryContentToJson(this);
}
