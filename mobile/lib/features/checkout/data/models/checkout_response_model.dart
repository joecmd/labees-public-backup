import 'package:json_annotation/json_annotation.dart';

import 'checkout_order_model.dart';

part 'checkout_response_model.g.dart';

@JsonSerializable(createToJson: false)
class CheckoutResponseModel {
  final bool? success;
  final String? message;
  final CheckoutDataModel? data;

  CheckoutResponseModel({this.success, this.message, this.data});

  factory CheckoutResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class CheckoutDataModel {
  final CheckoutOrderModel? order;
  final CheckoutCartUpdatedModel? cartUpdated;

  CheckoutDataModel({this.order, this.cartUpdated});

  factory CheckoutDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class CheckoutCartUpdatedModel {
  final int? remainingItems;
  final int? remainingBrands;

  const CheckoutCartUpdatedModel({this.remainingItems, this.remainingBrands});

  factory CheckoutCartUpdatedModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutCartUpdatedModelFromJson(json);
}
