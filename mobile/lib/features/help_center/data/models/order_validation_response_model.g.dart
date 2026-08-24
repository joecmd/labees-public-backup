// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_validation_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderValidationProductModel _$OrderValidationProductModelFromJson(
  Map<String, dynamic> json,
) => OrderValidationProductModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
);

Map<String, dynamic> _$OrderValidationProductModelToJson(
  OrderValidationProductModel instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

OrderValidationItemModel _$OrderValidationItemModelFromJson(
  Map<String, dynamic> json,
) => OrderValidationItemModel(
  product: json['product'] == null
      ? null
      : OrderValidationProductModel.fromJson(
          json['product'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$OrderValidationItemModelToJson(
  OrderValidationItemModel instance,
) => <String, dynamic>{'product': instance.product};

OrderValidationBrandModel _$OrderValidationBrandModelFromJson(
  Map<String, dynamic> json,
) => OrderValidationBrandModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
);

Map<String, dynamic> _$OrderValidationBrandModelToJson(
  OrderValidationBrandModel instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

OrderValidationModel _$OrderValidationModelFromJson(
  Map<String, dynamic> json,
) => OrderValidationModel(
  id: json['id'] as String?,
  brand: json['brand'] == null
      ? null
      : OrderValidationBrandModel.fromJson(
          json['brand'] as Map<String, dynamic>,
        ),
  items: (json['items'] as List<dynamic>?)
      ?.map((e) => OrderValidationItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$OrderValidationModelToJson(
  OrderValidationModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'brand': instance.brand,
  'items': instance.items,
};

OrderValidationResponseModel _$OrderValidationResponseModelFromJson(
  Map<String, dynamic> json,
) => OrderValidationResponseModel(
  success: json['success'] as bool,
  message: json['message'] as String?,
  data: OrderValidationModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OrderValidationResponseModelToJson(
  OrderValidationResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
};
