// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_order_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorOrderPreviewProduct _$VendorOrderPreviewProductFromJson(
  Map<String, dynamic> json,
) => VendorOrderPreviewProduct(
  id: json['id'] as String,
  name: json['name'] as String,
  imagePath: json['imagePath'] as String?,
);

Map<String, dynamic> _$VendorOrderPreviewProductToJson(
  VendorOrderPreviewProduct instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'imagePath': instance.imagePath,
};

VendorOrderPreviewItem _$VendorOrderPreviewItemFromJson(
  Map<String, dynamic> json,
) => VendorOrderPreviewItem(
  product: VendorOrderPreviewProduct.fromJson(
    json['product'] as Map<String, dynamic>,
  ),
  quantity: (json['quantity'] as num).toInt(),
  priceAtPurchase: (json['priceAtPurchase'] as num).toDouble(),
  lineTotal: (json['lineTotal'] as num).toDouble(),
);

Map<String, dynamic> _$VendorOrderPreviewItemToJson(
  VendorOrderPreviewItem instance,
) => <String, dynamic>{
  'product': instance.product,
  'quantity': instance.quantity,
  'priceAtPurchase': instance.priceAtPurchase,
  'lineTotal': instance.lineTotal,
};

VendorOrderCustomer _$VendorOrderCustomerFromJson(Map<String, dynamic> json) =>
    VendorOrderCustomer(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$VendorOrderCustomerToJson(
  VendorOrderCustomer instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
};

VendorOrderListItem _$VendorOrderListItemFromJson(Map<String, dynamic> json) =>
    VendorOrderListItem(
      id: json['id'] as String,
      trackingId: json['trackingId'] as String,
      brand: json['brand'] == null
          ? null
          : OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      customer: VendorOrderCustomer.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      previewItem: json['previewItem'] == null
          ? null
          : VendorOrderPreviewItem.fromJson(
              json['previewItem'] as Map<String, dynamic>,
            ),
      itemCount: (json['itemCount'] as num).toInt(),
      total: (json['total'] as num).toDouble(),
      status: $enumDecode(_$OrderStatusEnumMap, json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$VendorOrderListItemToJson(
  VendorOrderListItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'trackingId': instance.trackingId,
  'brand': instance.brand,
  'customer': instance.customer,
  'previewItem': instance.previewItem,
  'itemCount': instance.itemCount,
  'total': instance.total,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.cancellationRequested: 'cancellation_requested',
  OrderStatus.outForDelivery: 'out_for_delivery',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

VendorOrdersListData _$VendorOrdersListDataFromJson(
  Map<String, dynamic> json,
) => VendorOrdersListData(
  orders: (json['orders'] as List<dynamic>)
      .map((e) => VendorOrderListItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: PaginationModel.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$VendorOrdersListDataToJson(
  VendorOrdersListData instance,
) => <String, dynamic>{
  'orders': instance.orders,
  'pagination': instance.pagination,
};

VendorOrdersListApiResponse _$VendorOrdersListApiResponseFromJson(
  Map<String, dynamic> json,
) => VendorOrdersListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : VendorOrdersListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$VendorOrdersListApiResponseToJson(
  VendorOrdersListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
