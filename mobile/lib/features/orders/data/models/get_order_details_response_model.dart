import 'package:json_annotation/json_annotation.dart';

import 'order_details_model.dart';

part 'get_order_details_response_model.g.dart';

@JsonSerializable(createToJson: false)
class GetOrderDetailsResponseModel {
  final bool? success;
  final String? message;
  final OrderDetailsModel? data;

  GetOrderDetailsResponseModel({this.success, this.message, this.data});

  factory GetOrderDetailsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$GetOrderDetailsResponseModelFromJson(json);
}
