// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutResponseModel _$CheckoutResponseModelFromJson(
  Map<String, dynamic> json,
) => CheckoutResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : CheckoutDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

CheckoutDataModel _$CheckoutDataModelFromJson(Map<String, dynamic> json) =>
    CheckoutDataModel(
      order: json['order'] == null
          ? null
          : CheckoutOrderModel.fromJson(json['order'] as Map<String, dynamic>),
      cartUpdated: json['cartUpdated'] == null
          ? null
          : CheckoutCartUpdatedModel.fromJson(
              json['cartUpdated'] as Map<String, dynamic>,
            ),
    );

CheckoutCartUpdatedModel _$CheckoutCartUpdatedModelFromJson(
  Map<String, dynamic> json,
) => CheckoutCartUpdatedModel(
  remainingItems: (json['remainingItems'] as num?)?.toInt(),
  remainingBrands: (json['remainingBrands'] as num?)?.toInt(),
);
