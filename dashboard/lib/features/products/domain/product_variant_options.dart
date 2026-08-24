/// A size/color combination selected by a vendor while building a product.
/// Either value may be absent, but an option is never empty on both sides.
class ProductVariantOption {
  const ProductVariantOption({this.size, this.colorHex});

  final String? size;
  final String? colorHex;
}

/// Builds the valid product options for all supported product types:
/// size-only, color-only, size + color, or no variants.
List<ProductVariantOption> buildProductVariantOptions({
  required Iterable<String> sizes,
  required Iterable<String> colorHexes,
}) {
  final sizeList = sizes.toList();
  final colorList = colorHexes.toList();

  if (sizeList.isEmpty && colorList.isEmpty) {
    return const [];
  }
  if (colorList.isEmpty) {
    return sizeList.map((size) => ProductVariantOption(size: size)).toList();
  }
  if (sizeList.isEmpty) {
    return colorList
        .map((colorHex) => ProductVariantOption(colorHex: colorHex))
        .toList();
  }

  return [
    for (final size in sizeList)
      for (final colorHex in colorList)
        ProductVariantOption(size: size, colorHex: colorHex),
  ];
}
