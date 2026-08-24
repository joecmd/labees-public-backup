/// Keeps color-specific imagery first without hiding the remaining product
/// gallery. A LinkedHashSet literal preserves order while removing duplicates.
List<String> productGalleryImages({
  required List<String> productImages,
  List<String>? variantImages,
}) => <String>{
  ...?variantImages,
  ...productImages,
}.where((image) => image.isNotEmpty).toList();
