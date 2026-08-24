import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/product_model.dart';

part 'home_section_entry_model.g.dart';

@JsonSerializable(createToJson: false)
class HomeSectionEntryModel {
  final String? id;
  final String? section;
  final String? entityId;
  final String? imageUrl;
  final bool? isActive;
  final int? order;
  final BrandModel? brand;
  final ProductModel? product;

  const HomeSectionEntryModel({
    this.id,
    this.section,
    this.entityId,
    this.imageUrl,
    this.isActive,
    this.order,
    this.brand,
    this.product,
  });

  factory HomeSectionEntryModel.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionEntryModelFromJson(json);
}
