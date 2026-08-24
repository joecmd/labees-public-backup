// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_order_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetOrderDetailsResponseModel _$GetOrderDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => GetOrderDetailsResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : OrderDetailsModel.fromJson(json['data'] as Map<String, dynamic>),
);
