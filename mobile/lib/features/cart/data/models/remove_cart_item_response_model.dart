import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';

part 'remove_cart_item_response_model.g.dart';

@JsonSerializable(createToJson: false)
class RemoveCartItemResponseModel {
  final bool? success;
  final String? message;
  final RemoveCartItemDataModel? data;

  RemoveCartItemResponseModel({this.success, this.message, this.data});

  factory RemoveCartItemResponseModel.fromJson(Map<String, dynamic> json) =>
      _$RemoveCartItemResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class RemoveCartItemDataModel {
  final CartSummaryModel? cartSummary;

  RemoveCartItemDataModel({this.cartSummary});

  factory RemoveCartItemDataModel.fromJson(Map<String, dynamic> json) =>
      _$RemoveCartItemDataModelFromJson(json);
}
