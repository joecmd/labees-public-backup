// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cancel_order_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CancelledOrderModel _$CancelledOrderModelFromJson(Map<String, dynamic> json) =>
    CancelledOrderModel(
      id: json['id'] as String,
      status: json['status'] as String,
      message: json['message'] as String,
    );

Map<String, dynamic> _$CancelledOrderModelToJson(
  CancelledOrderModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': instance.status,
  'message': instance.message,
};

CancelOrderDataModel _$CancelOrderDataModelFromJson(
  Map<String, dynamic> json,
) => CancelOrderDataModel(
  order: CancelledOrderModel.fromJson(json['order'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CancelOrderDataModelToJson(
  CancelOrderDataModel instance,
) => <String, dynamic>{'order': instance.order};

CancelOrderResponseModel _$CancelOrderResponseModelFromJson(
  Map<String, dynamic> json,
) => CancelOrderResponseModel(
  success: json['success'] as bool,
  data: CancelOrderDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CancelOrderResponseModelToJson(
  CancelOrderResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
