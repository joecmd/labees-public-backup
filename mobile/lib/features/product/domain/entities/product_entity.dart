import 'package:labees/core/models/brand_model.dart';

class ProductEntity {
  final String id;
  final String name;
  final String description;
  final double originalPrice;
  final double price;
  final num discount;
  final String discountType;
  final BrandModel brand;
  final List<String> imagePaths;
  final List<ProductVariant> variants;
  final ProductVariantsIndexes indexes;
  final bool madeToOrder;
  final List<String> measurementFields;
  final String? sizeGuideUrl;

  ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.originalPrice,
    required this.price,
    required this.discount,
    required this.discountType,
    required this.brand,
    required this.imagePaths,
    required this.variants,
    required this.indexes,
    this.madeToOrder = false,
    this.measurementFields = const [],
    this.sizeGuideUrl,
  });
}

class ProductVariant {
  final String size;
  final String color;
  final String? colorName;
  final double price;
  final int stock;
  final List<String> imagePaths;

  ProductVariant({
    required this.size,
    required this.color,
    this.colorName,
    required this.price,
    required this.stock,
    required this.imagePaths,
  });
}

/// This is a model that has the indexes of variants according to the attributes they have.
class ProductVariantsIndexes {
  final Map<String, Set<int>> colors;
  final Map<String, Set<int>> sizes;

  ProductVariantsIndexes({required this.colors, required this.sizes});
}
