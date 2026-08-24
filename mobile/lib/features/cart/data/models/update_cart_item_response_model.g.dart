// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_cart_item_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCartItemResponseModel _$UpdateCartItemResponseModelFromJson(
  Map<String, dynamic> json,
) => UpdateCartItemResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : UpdateCartItemDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

UpdateCartItemDataModel _$UpdateCartItemDataModelFromJson(
  Map<String, dynamic> json,
) => UpdateCartItemDataModel(
  item: json['item'] == null
      ? null
      : CartItemModel.fromJson(json['item'] as Map<String, dynamic>),
  cartSummary: json['cartSummary'] == null
      ? null
      : CartSummaryModel.fromJson(json['cartSummary'] as Map<String, dynamic>),
);
