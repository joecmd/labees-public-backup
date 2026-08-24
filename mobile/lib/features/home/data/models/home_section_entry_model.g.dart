// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_section_entry_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeSectionEntryModel _$HomeSectionEntryModelFromJson(
  Map<String, dynamic> json,
) => HomeSectionEntryModel(
  id: json['id'] as String?,
  section: json['section'] as String?,
  entityId: json['entityId'] as String?,
  imageUrl: json['imageUrl'] as String?,
  isActive: json['isActive'] as bool?,
  order: (json['order'] as num?)?.toInt(),
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  product: json['product'] == null
      ? null
      : ProductModel.fromJson(json['product'] as Map<String, dynamic>),
);
