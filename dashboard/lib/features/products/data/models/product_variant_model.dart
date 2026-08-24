import 'package:json_annotation/json_annotation.dart';

part 'product_variant_model.g.dart';

// The backend detail response uses `_id`; some other payloads use `id`.
// Read whichever is present so the variant id is never silently null.
Object? _readVariantId(Map<dynamic, dynamic> json, String key) =>
    json['_id'] ?? json['id'];

@JsonSerializable()
class ProductVariantModel {
  // The detail response sends the variant id as `_id`; accept `id` too for
  // tolerance. Without this the id loads null and the edit-save reconcile
  // (_reconcileVariants) can never match/delete existing variants.
  @JsonKey(name: '_id', readValue: _readVariantId)
  final String? id;
  final String? size;
  final String? color;
  final String? colorHex;
  // Nullable so the model never throws if the backend omits these. Stock is
  // edited in the product form's inventory matrix and price currently falls
  // back to the product price when a new variant is generated.
  final int? stock;
  final double? price;
  final List<String>? imagePaths;
  final String? sku;

  const ProductVariantModel({
    this.id,
    this.size,
    this.color,
    this.colorHex,
    this.stock,
    this.price,
    this.imagePaths,
    this.sku,
  });

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductVariantModelToJson(this);
}
