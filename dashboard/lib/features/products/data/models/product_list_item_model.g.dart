// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductBrandRef _$ProductBrandRefFromJson(Map<String, dynamic> json) =>
    ProductBrandRef(id: json['id'] as String, name: json['name'] as String?);

Map<String, dynamic> _$ProductBrandRefToJson(ProductBrandRef instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

ProductCategoryRef _$ProductCategoryRefFromJson(Map<String, dynamic> json) =>
    ProductCategoryRef(id: json['id'] as String, name: json['name'] as String?);

Map<String, dynamic> _$ProductCategoryRefToJson(ProductCategoryRef instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

ProductListItem _$ProductListItemFromJson(Map<String, dynamic> json) =>
    ProductListItem(
      id: json['id'] as String,
      name: json['name'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      stock: (json['stock'] as num?)?.toInt(),
      inventoryTracked: json['inventoryTracked'] as bool?,
      lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt(),
      totalStock: (json['totalStock'] as num?)?.toInt(),
      inStock: json['inStock'] as bool?,
      lowStock: json['lowStock'] as bool?,
      imageUrl: json['imageUrl'] as String?,
      brand: json['brand'] == null
          ? null
          : ProductBrandRef.fromJson(json['brand'] as Map<String, dynamic>),
      category: json['category'] == null
          ? null
          : ProductCategoryRef.fromJson(
              json['category'] as Map<String, dynamic>,
            ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ProductListItemToJson(ProductListItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price': instance.price,
      'stock': instance.stock,
      'inventoryTracked': instance.inventoryTracked,
      'lowStockThreshold': instance.lowStockThreshold,
      'totalStock': instance.totalStock,
      'inStock': instance.inStock,
      'lowStock': instance.lowStock,
      'imageUrl': instance.imageUrl,
      'brand': instance.brand,
      'category': instance.category,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

ProductsListData _$ProductsListDataFromJson(Map<String, dynamic> json) =>
    ProductsListData(
      products: (json['products'] as List<dynamic>)
          .map((e) => ProductListItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$ProductsListDataToJson(ProductsListData instance) =>
    <String, dynamic>{
      'products': instance.products,
      'pagination': instance.pagination,
    };

ProductsListApiResponse _$ProductsListApiResponseFromJson(
  Map<String, dynamic> json,
) => ProductsListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : ProductsListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProductsListApiResponseToJson(
  ProductsListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
