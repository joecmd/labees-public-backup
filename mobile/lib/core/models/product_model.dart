import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/brand_model.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';

part 'product_model.g.dart';

@JsonSerializable(createToJson: false)
class ProductModel {
  final String? id;
  final String? name;
  final String? description;
  final double? originalPrice;
  final double? price;
  final BrandModel? brand;
  final CategoryModel? category;
  final List<String>? imagePaths;
  final List<ProductVariantsModel>? variants;
  final num? discount;
  final String? discountType;
  final String? brandId;
  final bool? madeToOrder;
  final List<String>? measurementFields;
  final String? sizeGuideUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductModel({
    this.id,
    this.name,
    this.description,
    this.originalPrice,
    this.price,
    this.brand,
    this.category,
    this.imagePaths,
    this.variants,
    this.discount,
    this.discountType,
    this.brandId,
    this.madeToOrder,
    this.measurementFields,
    this.sizeGuideUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  ProductEntity toEntity() {
    final entityVariants = variants?.map((e) => e.toEntity()).toList() ?? [];
    final colorIndexes = <String, Set<int>>{};
    final sizeIndexes = <String, Set<int>>{};
    for (final entry in entityVariants.indexed) {
      colorIndexes.putIfAbsent(entry.$2.color, () => {}).add(entry.$1);
      sizeIndexes.putIfAbsent(entry.$2.size, () => {}).add(entry.$1);
    }

    return ProductEntity(
      id: id ?? "",
      name: name ?? "",
      description: description ?? "",
      originalPrice: originalPrice ?? 0.0,
      price: price ?? originalPrice ?? 0.0,
      discount: discount ?? 0,
      discountType: discountType ?? "",
      brand: brand ?? BrandModel(),
      imagePaths: imagePaths ?? [],
      variants: entityVariants,
      indexes: ProductVariantsIndexes(colors: colorIndexes, sizes: sizeIndexes),
      madeToOrder: madeToOrder ?? false,
      measurementFields: measurementFields ?? const [],
      sizeGuideUrl: sizeGuideUrl,
    );
  }
}

@JsonSerializable(createToJson: false)
class ProductVariantsModel {
  final String? size;
  final String? color;
  final String? colorHex;
  final double? price;
  final int? stock;
  final List<String>? imagePaths;

  ProductVariantsModel({
    required this.size,
    required this.color,
    required this.colorHex,
    required this.price,
    required this.stock,
    required this.imagePaths,
  });

  factory ProductVariantsModel.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantsModelFromJson(json);

  ProductVariant toEntity() => ProductVariant(
    size: size ?? "",
    color: _canonicalColorKey(color, colorHex),
    colorName: _isHexColor(color) ? null : color,
    price: price ?? 0.0,
    stock: stock ?? 0,
    imagePaths: imagePaths ?? [],
  );
}

bool _isHexColor(String? value) =>
    value != null && RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(value.trim());

String _canonicalColorKey(String? name, String? hex) {
  final normalizedName = name?.trim().toLowerCase();
  // Vendors sometimes saved the same black/white option once as a raw hex and
  // once as a named colour with a slightly different shade. Present one clear
  // choice without deleting or reordering the stored variants (cart lines use
  // their indexes).
  if (normalizedName == 'black' ||
      normalizedName == 'أسود' ||
      normalizedName == 'اسود') {
    return '#000000';
  }
  if (normalizedName == 'white' ||
      normalizedName == 'أبيض' ||
      normalizedName == 'ابيض') {
    return '#FFFFFF';
  }

  final candidate = (hex?.trim().isNotEmpty == true ? hex : name) ?? '';
  final value = candidate.startsWith('#') ? candidate : '#$candidate';
  return value.toUpperCase();
}
