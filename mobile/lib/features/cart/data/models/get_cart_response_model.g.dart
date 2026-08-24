// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_cart_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetCartResponseModel _$GetCartResponseModelFromJson(
  Map<String, dynamic> json,
) => GetCartResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : GetCartDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

GetCartDataModel _$GetCartDataModelFromJson(Map<String, dynamic> json) =>
    GetCartDataModel(
      cartId: json['cartId'] as String?,
      brandGroups: (json['brandGroups'] as List<dynamic>?)
          ?.map((e) => CartBrandGroupModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: json['summary'] == null
          ? null
          : CartSummaryModel.fromJson(json['summary'] as Map<String, dynamic>),
    );
