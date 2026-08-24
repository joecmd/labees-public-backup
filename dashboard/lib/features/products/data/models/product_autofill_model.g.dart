// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_autofill_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AutofillColor _$AutofillColorFromJson(Map<String, dynamic> json) =>
    AutofillColor(name: json['name'] as String?, hex: json['hex'] as String?);

Map<String, dynamic> _$AutofillColorToJson(AutofillColor instance) =>
    <String, dynamic>{'name': instance.name, 'hex': instance.hex};

ProductAutofillModel _$ProductAutofillModelFromJson(
  Map<String, dynamic> json,
) => ProductAutofillModel(
  nameEn: json['nameEn'] as String? ?? '',
  nameAr: json['nameAr'] as String? ?? '',
  descriptionEn: json['descriptionEn'] as String? ?? '',
  descriptionAr: json['descriptionAr'] as String? ?? '',
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => AutofillColor.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  sizes:
      (json['sizes'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
  categoryHint: json['categoryHint'] as String? ?? '',
  labels:
      (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      [],
);

Map<String, dynamic> _$ProductAutofillModelToJson(
  ProductAutofillModel instance,
) => <String, dynamic>{
  'nameEn': instance.nameEn,
  'nameAr': instance.nameAr,
  'descriptionEn': instance.descriptionEn,
  'descriptionAr': instance.descriptionAr,
  'colors': instance.colors,
  'sizes': instance.sizes,
  'categoryHint': instance.categoryHint,
  'labels': instance.labels,
};

ProductAutofillApiResponse _$ProductAutofillApiResponseFromJson(
  Map<String, dynamic> json,
) => ProductAutofillApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : ProductAutofillModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProductAutofillApiResponseToJson(
  ProductAutofillApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
