import 'package:json_annotation/json_annotation.dart';

part 'product_variant_request_model.g.dart';

// includeIfNull: false so unset fields (e.g. color name, sku) are omitted from
// the payload rather than sent as explicit nulls.
@JsonSerializable(includeIfNull: false)
class ProductVariantBody {
  final String? size;
  final String? color;
  final String? colorHex;
  final int? stock;
  final double? price;
  final List<String>? imagePaths;
  final String? sku;

  const ProductVariantBody({
    this.size,
    this.color,
    this.colorHex,
    this.stock,
    this.price,
    this.imagePaths,
    this.sku,
  });

  factory ProductVariantBody.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantBodyFromJson(json);

  Map<String, dynamic> toJson() => _$ProductVariantBodyToJson(this);
}

@JsonSerializable()
class CreateVariantRequestModel {
  final String productId;
  final ProductVariantBody variant;

  const CreateVariantRequestModel({
    required this.productId,
    required this.variant,
  });

  factory CreateVariantRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateVariantRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateVariantRequestModelToJson(this);
}

@JsonSerializable()
class UpdateVariantRequestModel {
  final String productId;
  final int variantIndex;
  final ProductVariantBody variant;

  const UpdateVariantRequestModel({
    required this.productId,
    required this.variantIndex,
    required this.variant,
  });

  factory UpdateVariantRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateVariantRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateVariantRequestModelToJson(this);
}

@JsonSerializable()
class DeleteVariantRequestModel {
  final String productId;
  final int variantIndex;

  const DeleteVariantRequestModel({
    required this.productId,
    required this.variantIndex,
  });

  factory DeleteVariantRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DeleteVariantRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteVariantRequestModelToJson(this);
}
