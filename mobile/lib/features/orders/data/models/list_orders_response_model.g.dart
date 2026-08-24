// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_orders_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListOrdersResponseModel _$ListOrdersResponseModelFromJson(
  Map<String, dynamic> json,
) => ListOrdersResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : OrdersDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

OrdersDataModel _$OrdersDataModelFromJson(Map<String, dynamic> json) =>
    OrdersDataModel(
      orders: (json['orders'] as List<dynamic>?)
          ?.map((e) => OrderPreviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : PaginationModel.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );
