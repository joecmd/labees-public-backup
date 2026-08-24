import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/cart/data/models/cart_brand_group_model.dart';
import 'package:labees/features/cart/data/models/cart_summary_model.dart';

part 'get_cart_response_model.g.dart';

@JsonSerializable(createToJson: false)
class GetCartResponseModel {
  final bool? success;
  final String? message;
  final GetCartDataModel? data;

  GetCartResponseModel({this.success, this.message, this.data});

  factory GetCartResponseModel.fromJson(Map<String, dynamic> json) =>
      _$GetCartResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class GetCartDataModel {
  final String? cartId;
  final List<CartBrandGroupModel>? brandGroups;
  final CartSummaryModel? summary;

  GetCartDataModel({this.cartId, this.brandGroups, this.summary});

  factory GetCartDataModel.fromJson(Map<String, dynamic> json) =>
      _$GetCartDataModelFromJson(json);
}
