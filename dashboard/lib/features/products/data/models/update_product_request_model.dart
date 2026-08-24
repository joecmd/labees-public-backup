import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';

part 'update_product_request_model.g.dart';

/// Request body for `PUT /products/{productId}` — partial update. Every field is
/// optional and `includeIfNull: false` omits the untouched ones, so editing in
/// one locale never wipes the other (the caller also omits empty locales inside
/// [name]/[description]). No `brandId` — a product's brand is not reassignable.
@JsonSerializable(includeIfNull: false)
class UpdateProductRequestModel {
  final BrandName? name;
  final BrandName? description;
  final double? originalPrice;
  final num? discount;
  final DiscountType? discountType;
  final int? stock;
  final bool? inventoryTracked;
  final int? lowStockThreshold;
  // Fulfilment metadata. `deliveryTime` carries the backend wire value
  // ('1-3'|'4-7'|'14-21'|'custom'); 0 for min/max means "no limit".
  final String? deliveryTime;
  final String? deliveryNotes;
  final int? minOrderQty;
  final int? maxOrderQty;
  // Made-to-order flag + the measurement-field labels this product asks for.
  final bool? madeToOrder;
  final List<String>? measurementFields;
  final String? sizeGuideUrl;
  // Vendor-managed label ids applied to this product (e.g. "New Collection").
  final List<String>? labels;
  final String? categoryId;
  final List<String>? images;

  const UpdateProductRequestModel({
    this.name,
    this.description,
    this.originalPrice,
    this.discount,
    this.discountType,
    this.stock,
    this.inventoryTracked,
    this.lowStockThreshold,
    this.deliveryTime,
    this.deliveryNotes,
    this.minOrderQty,
    this.maxOrderQty,
    this.madeToOrder,
    this.measurementFields,
    this.sizeGuideUrl,
    this.labels,
    this.categoryId,
    this.images,
  });

  factory UpdateProductRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateProductRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateProductRequestModelToJson(this);
}
