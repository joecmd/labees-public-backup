import 'package:json_annotation/json_annotation.dart';

part 'product_autofill_model.g.dart';

/// One colour suggestion from AI autofill.
@JsonSerializable()
class AutofillColor {
  final String? name;
  final String? hex;

  const AutofillColor({this.name, this.hex});

  factory AutofillColor.fromJson(Map<String, dynamic> json) =>
      _$AutofillColorFromJson(json);

  Map<String, dynamic> toJson() => _$AutofillColorToJson(this);
}

/// Response of POST /products/ai/autofill → `{ success, data: {...} }`.
@JsonSerializable()
class ProductAutofillModel {
  @JsonKey(defaultValue: '')
  final String nameEn;
  @JsonKey(defaultValue: '')
  final String nameAr;
  @JsonKey(defaultValue: '')
  final String descriptionEn;
  @JsonKey(defaultValue: '')
  final String descriptionAr;
  @JsonKey(defaultValue: [])
  final List<AutofillColor> colors;
  @JsonKey(defaultValue: [])
  final List<String> sizes;
  @JsonKey(defaultValue: '')
  final String categoryHint;
  @JsonKey(defaultValue: [])
  final List<String> labels;

  const ProductAutofillModel({
    this.nameEn = '',
    this.nameAr = '',
    this.descriptionEn = '',
    this.descriptionAr = '',
    this.colors = const [],
    this.sizes = const [],
    this.categoryHint = '',
    this.labels = const [],
  });

  factory ProductAutofillModel.fromJson(Map<String, dynamic> json) =>
      _$ProductAutofillModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductAutofillModelToJson(this);
}

@JsonSerializable()
class ProductAutofillApiResponse {
  final bool? success;
  final ProductAutofillModel? data;

  const ProductAutofillApiResponse({this.success, this.data});

  factory ProductAutofillApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductAutofillApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductAutofillApiResponseToJson(this);
}
