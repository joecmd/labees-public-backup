// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDetailModel _$ProductDetailModelFromJson(
  Map<String, dynamic> json,
) => ProductDetailModel(
  id: json['id'] as String,
  name: const TolerantBrandNameConverter().fromJson(json['name']),
  description: const TolerantBrandNameConverter().fromJson(json['description']),
  price: (json['price'] as num?)?.toDouble(),
  originalPrice: (json['originalPrice'] as num?)?.toDouble(),
  discount: json['discount'] as num?,
  discountType: $enumDecodeNullable(
    _$DiscountTypeEnumMap,
    json['discountType'],
  ),
  stock: (json['stock'] as num?)?.toInt(),
  inventoryTracked: json['inventoryTracked'] as bool?,
  lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt(),
  deliveryTime: json['deliveryTime'] as String?,
  deliveryNotes: json['deliveryNotes'] as String?,
  minOrderQty: (json['minOrderQty'] as num?)?.toInt(),
  maxOrderQty: (json['maxOrderQty'] as num?)?.toInt(),
  madeToOrder: json['madeToOrder'] as bool?,
  measurementFields: (json['measurementFields'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  sizeGuideUrl: json['sizeGuideUrl'] as String?,
  labels: (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList(),
  imageUrl: json['imageUrl'] as String?,
  imagePaths: (json['imagePaths'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
  imageUrls: (json['imageUrls'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  categoryId: json['categoryId'] as String?,
  brand: json['brand'] == null
      ? null
      : ProductDetailBrandRef.fromJson(json['brand'] as Map<String, dynamic>),
  category: json['category'] == null
      ? null
      : ProductCategoryRef.fromJson(json['category'] as Map<String, dynamic>),
  variants: (json['variants'] as List<dynamic>?)
      ?.map((e) => ProductVariantModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ProductDetailModelToJson(ProductDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': const TolerantBrandNameConverter().toJson(instance.name),
      'description': const TolerantBrandNameConverter().toJson(
        instance.description,
      ),
      'price': instance.price,
      'originalPrice': instance.originalPrice,
      'discount': instance.discount,
      'discountType': _$DiscountTypeEnumMap[instance.discountType],
      'stock': instance.stock,
      'inventoryTracked': instance.inventoryTracked,
      'lowStockThreshold': instance.lowStockThreshold,
      'deliveryTime': instance.deliveryTime,
      'deliveryNotes': instance.deliveryNotes,
      'minOrderQty': instance.minOrderQty,
      'maxOrderQty': instance.maxOrderQty,
      'madeToOrder': instance.madeToOrder,
      'measurementFields': instance.measurementFields,
      'sizeGuideUrl': instance.sizeGuideUrl,
      'labels': instance.labels,
      'imageUrl': instance.imageUrl,
      'imagePaths': instance.imagePaths,
      'images': instance.images,
      'imageUrls': instance.imageUrls,
      'categoryId': instance.categoryId,
      'brand': instance.brand,
      'category': instance.category,
      'variants': instance.variants,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

const _$DiscountTypeEnumMap = {
  DiscountType.percentage: 'percentage',
  DiscountType.fixed: 'fixed',
};

ProductDetailBrandRef _$ProductDetailBrandRefFromJson(
  Map<String, dynamic> json,
) => ProductDetailBrandRef(
  id: json['id'] as String,
  name: const TolerantBrandNameConverter().fromJson(json['name']),
  description: const TolerantBrandNameConverter().fromJson(json['description']),
);

Map<String, dynamic> _$ProductDetailBrandRefToJson(
  ProductDetailBrandRef instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': const TolerantBrandNameConverter().toJson(instance.name),
  'description': const TolerantBrandNameConverter().toJson(
    instance.description,
  ),
};

ProductDetailData _$ProductDetailDataFromJson(Map<String, dynamic> json) =>
    ProductDetailData(
      product: json['product'] == null
          ? null
          : ProductDetailModel.fromJson(
              json['product'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ProductDetailDataToJson(ProductDetailData instance) =>
    <String, dynamic>{'product': instance.product};

ProductDetailApiResponse _$ProductDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => ProductDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : ProductDetailData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProductDetailApiResponseToJson(
  ProductDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
