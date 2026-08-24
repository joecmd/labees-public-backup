// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_preview_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderPreviewModel _$OrderPreviewModelFromJson(Map<String, dynamic> json) =>
    OrderPreviewModel(
      id: json['id'] as String?,
      trackingId: json['trackingId'] as String?,
      brand: json['brand'] == null
          ? null
          : OrderBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      previewItem: json['previewItem'] == null
          ? null
          : OrderItemModel.fromJson(
              json['previewItem'] as Map<String, dynamic>,
            ),
      itemCount: (json['itemCount'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toDouble(),
      status: OrderStatus.fromString(json['status'] as String?),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );
