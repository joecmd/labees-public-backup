enum ProductSizeKind { clothing, footwear, volume }

const clothingSizeOptions = <String>['XS', 'S', 'M', 'L', 'XL', 'XXL'];

const footwearSizeOptions = <String>[
  'EU 35',
  'EU 36',
  'EU 37',
  'EU 38',
  'EU 39',
  'EU 40',
  'EU 41',
  'EU 42',
  'EU 43',
  'EU 44',
  'EU 45',
  'EU 46',
  'EU 47',
  'EU 48',
];

const volumeSizeOptions = <String>[
  '15 ML',
  '30 ML',
  '50 ML',
  '75 ML',
  '100 ML',
  '150 ML',
  '200 ML',
  '250 ML',
  '500 ML',
  '1 L',
];

ProductSizeKind productSizeKindForCollection(String? collectionSlug) {
  return switch (collectionSlug?.trim().toLowerCase()) {
    'footwear' => ProductSizeKind.footwear,
    'beauty' => ProductSizeKind.volume,
    _ => ProductSizeKind.clothing,
  };
}

List<String> productSizeOptionsForCollection(String? collectionSlug) {
  return switch (productSizeKindForCollection(collectionSlug)) {
    ProductSizeKind.clothing => clothingSizeOptions,
    ProductSizeKind.footwear => footwearSizeOptions,
    ProductSizeKind.volume => volumeSizeOptions,
  };
}
