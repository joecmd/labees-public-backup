import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_item_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';

part 'update_cart_item_response_model.g.dart';

@JsonSerializable(createToJson: false)
class UpdateCartItemResponseModel {
  final bool? success;
  final String? message;
  final UpdateCartItemDataModel? data;

  UpdateCartItemResponseModel({this.success, this.message, this.data});

  factory UpdateCartItemResponseModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateCartItemResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class UpdateCartItemDataModel {
  final CartItemModel? item;
  final CartSummaryModel? cartSummary;

  UpdateCartItemDataModel({this.item, this.cartSummary});

  factory UpdateCartItemDataModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateCartItemDataModelFromJson(json);
}
