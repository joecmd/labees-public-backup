import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_request_model.dart';

part 'create_product_request_model.g.dart';

/// Request body for `POST /products`. Name/description are the bilingual
/// `{en:{name}, ar:{name}}` envelope (request-only — the response returns a
/// single localized string). Empty locales are omitted by the caller so they
/// are not sent.
@JsonSerializable(includeIfNull: false)
class CreateProductRequestModel {
  final BrandName name;
  final BrandName? description;
  final double originalPrice;
  final num discount;
  final DiscountType discountType;
  // Base stock is used when the product has no variants. The explicit flag
  // lets legacy products remain unlimited while new vendors opt into tracking.
  final int? stock;
  final bool? inventoryTracked;
  final int? lowStockThreshold;
  // Fulfilment metadata. `deliveryTime` carries the backend wire value
  // ('1-3'|'4-7'|'14-21'|'custom'); 0 for min/max means "no limit".
  final String? deliveryTime;
  final String? deliveryNotes;
  final int? minOrderQty;
  final int? maxOrderQty;
  // Made-to-order: when true, the product is tailored to the customer's
  // measurements and `measurementFields` lists the labels it asks for
  // (e.g. ['Length','Shoulder']). Backend rejects made-to-order with no fields.
  final bool? madeToOrder;
  final List<String>? measurementFields;
  final String? sizeGuideUrl;
  // Vendor-managed label ids applied to this product (e.g. "New Collection").
  final List<String>? labels;
  final String brandId;
  final String categoryId;
  final List<String> images;

  /// Variants generated from the selected sizes × colors, sent inline on create
  /// (the create endpoint accepts them; PUT does not). Omitted when empty.
  final List<ProductVariantBody>? variants;

  const CreateProductRequestModel({
    required this.name,
    this.description,
    required this.originalPrice,
    this.discount = 0,
    this.discountType = DiscountType.percentage,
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
    required this.brandId,
    required this.categoryId,
    required this.images,
    this.variants,
  });

  factory CreateProductRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateProductRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateProductRequestModelToJson(this);
}
