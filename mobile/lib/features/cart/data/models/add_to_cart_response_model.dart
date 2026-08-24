import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';

part 'add_to_cart_response_model.g.dart';

@JsonSerializable(createToJson: false)
class AddToCartResponseModel {
  final bool? success;
  final String? message;
  final AddToCartDataModel? data;

  AddToCartResponseModel({this.success, this.message, this.data});

  factory AddToCartResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AddToCartResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class AddToCartDataModel {
  final String? cartId;
  final CartItemModel? item;
  final CartSummaryModel? cartSummary;

  AddToCartDataModel({this.cartId, this.item, this.cartSummary});

  factory AddToCartDataModel.fromJson(Map<String, dynamic> json) =>
      _$AddToCartDataModelFromJson(json);
}
