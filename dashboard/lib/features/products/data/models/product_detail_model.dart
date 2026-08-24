import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_list_item_model.dart';
import 'package:labees_dashboard/features/products/data/models/product_variant_model.dart';

part 'product_detail_model.g.dart';

@JsonSerializable()
class ProductDetailModel {
  final String id;
  // Fetched with `localized=false`, so name/description normally come back as
  // the bilingual `{en,ar}` object (same shape used in create/update requests),
  // letting the edit form prefill both languages. But products whose name was
  // stored as a plain String come back as a String (backend mapper early-return)
  // — the tolerant converter accepts both shapes so edit never crashes.
  @TolerantBrandNameConverter()
  final BrandName? name;
  @TolerantBrandNameConverter()
  final BrandName? description;
  final double? price;
  final double? originalPrice;
  final num? discount;
  final DiscountType? discountType;
  final int? stock;
  final bool? inventoryTracked;
  final int? lowStockThreshold;
  // Fulfilment metadata (backend wire value for deliveryTime).
  final String? deliveryTime;
  final String? deliveryNotes;
  final int? minOrderQty;
  final int? maxOrderQty;
  // Made-to-order flag + measurement-field labels, used to prefill the form.
  final bool? madeToOrder;
  final List<String>? measurementFields;
  final String? sizeGuideUrl;
  // Vendor-managed label ids applied to this product, used to prefill the form.
  final List<String>? labels;
  final String? imageUrl;
  // `imagePaths` is the actual detail-response key; `images`/`imageUrls` kept
  // for tolerance — read `imagePaths ?? images ?? imageUrls` downstream.
  final List<String>? imagePaths;
  final List<String>? images;
  final List<String>? imageUrls;
  // `categoryId` is the flat key some endpoints send; the detail response nests
  // it under `category.id` — read `categoryId ?? category?.id` downstream.
  final String? categoryId;
  // Detail-local brand ref: the detail response sends `brand.name`/`description`
  // as bilingual objects, unlike the localized string on the shared list ref.
  final ProductDetailBrandRef? brand;
  final ProductCategoryRef? category;
  final List<ProductVariantModel>? variants;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductDetailModel({
    required this.id,
    this.name,
    this.description,
    this.price,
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
    this.imageUrl,
    this.imagePaths,
    this.images,
    this.imageUrls,
    this.categoryId,
    this.brand,
    this.category,
    this.variants,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDetailModelToJson(this);
}

// Detail-only brand ref. Separate from the shared list ref so parsing the
// detail response's bilingual `name`/`description` objects never touches (or
// breaks) `ProductBrandRef`, which the localized products list still uses.
@JsonSerializable()
class ProductDetailBrandRef {
  final String id;
  @TolerantBrandNameConverter()
  final BrandName? name;
  @TolerantBrandNameConverter()
  final BrandName? description;

  const ProductDetailBrandRef({required this.id, this.name, this.description});

  factory ProductDetailBrandRef.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailBrandRefFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDetailBrandRefToJson(this);
}

// The backend nests the product under `data.product` (mirrors the brand
// `data.brand` envelope) — read `data.product` downstream.
@JsonSerializable()
class ProductDetailData {
  final ProductDetailModel? product;

  const ProductDetailData({this.product});

  factory ProductDetailData.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDetailDataToJson(this);
}

@JsonSerializable()
class ProductDetailApiResponse {
  final bool? success;
  final ProductDetailData? data;

  const ProductDetailApiResponse({this.success, this.data});

  factory ProductDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDetailApiResponseToJson(this);
}
