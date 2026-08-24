// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remove_cart_item_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RemoveCartItemResponseModel _$RemoveCartItemResponseModelFromJson(
  Map<String, dynamic> json,
) => RemoveCartItemResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : RemoveCartItemDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

RemoveCartItemDataModel _$RemoveCartItemDataModelFromJson(
  Map<String, dynamic> json,
) => RemoveCartItemDataModel(
  cartSummary: json['cartSummary'] == null
      ? null
      : CartSummaryModel.fromJson(json['cartSummary'] as Map<String, dynamic>),
);
