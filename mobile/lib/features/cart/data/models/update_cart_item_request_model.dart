import 'package:json_annotation/json_annotation.dart';

part 'update_cart_item_request_model.g.dart';

@JsonSerializable(createFactory: false)
class UpdateCartItemRequestModel {
  final int quantity;

  UpdateCartItemRequestModel({required this.quantity});

  Map<String, dynamic> toJson() => _$UpdateCartItemRequestModelToJson(this);
}
