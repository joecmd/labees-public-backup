import 'package:json_annotation/json_annotation.dart';

part 'brand_name_model.g.dart';

@JsonSerializable()
class BrandNameLocale {
  final String? name;
  final String? description;

  const BrandNameLocale({this.name, this.description});

  factory BrandNameLocale.fromJson(Map<String, dynamic> json) =>
      _$BrandNameLocaleFromJson(json);

  Map<String, dynamic> toJson() => _$BrandNameLocaleToJson(this);
}

@JsonSerializable()
class BrandName {
  final BrandNameLocale? en;
  final BrandNameLocale? ar;

  const BrandName({this.en, this.ar});

  factory BrandName.fromJson(Map<String, dynamic> json) =>
      _$BrandNameFromJson(json);

  Map<String, dynamic> toJson() => _$BrandNameToJson(this);
}

/// Tolerant converter for fields the backend sometimes sends as a bilingual
/// `{en:{name},ar:{name}}` object and sometimes as a plain String.
///
/// Why: `ProductMapper.getLocalizedContent` (backend) early-returns the raw
/// value untouched when it was stored as a String, even for `localized=false`
/// requests — so a product whose `name`/`description` was saved as a plain
/// string arrives here as a String, not an object. Parsing it directly as a
/// `Map` throws a `TypeError` that surfaces as the generic edit-product error
/// screen. This converter accepts both shapes: a String becomes the `en` value
/// (Arabic left null), an object parses normally.
class TolerantBrandNameConverter
    implements JsonConverter<BrandName?, Object?> {
  const TolerantBrandNameConverter();

  @override
  BrandName? fromJson(Object? json) {
    if (json == null) return null;
    if (json is String) {
      return BrandName(en: BrandNameLocale(name: json));
    }
    if (json is Map<String, dynamic>) {
      return BrandName.fromJson(json);
    }
    return null;
  }

  @override
  Object? toJson(BrandName? object) => object?.toJson();
}
