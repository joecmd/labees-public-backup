// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_to_cart_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddToCartResponseModel _$AddToCartResponseModelFromJson(
  Map<String, dynamic> json,
) => AddToCartResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : AddToCartDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

AddToCartDataModel _$AddToCartDataModelFromJson(Map<String, dynamic> json) =>
    AddToCartDataModel(
      cartId: json['cartId'] as String?,
      item: json['item'] == null
          ? null
          : CartItemModel.fromJson(json['item'] as Map<String, dynamic>),
      cartSummary: json['cartSummary'] == null
          ? null
          : CartSummaryModel.fromJson(
              json['cartSummary'] as Map<String, dynamic>,
            ),
    );
