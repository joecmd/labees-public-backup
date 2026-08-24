import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_order_status_response_model.g.dart';

@JsonSerializable()
class UpdateOrderStatusResponseModel {
  final String? orderId;
  final OrderStatus? previousStatus;
  final OrderStatus? newStatus;

  const UpdateOrderStatusResponseModel({
    this.orderId,
    this.previousStatus,
    this.newStatus,
  });

  factory UpdateOrderStatusResponseModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateOrderStatusResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateOrderStatusResponseModelToJson(this);
}

@JsonSerializable()
class UpdateOrderStatusApiResponse {
  final bool? success;
  final UpdateOrderStatusResponseModel? data;

  const UpdateOrderStatusApiResponse({this.success, this.data});

  factory UpdateOrderStatusApiResponse.fromJson(Map<String, dynamic> json) =>
      _$UpdateOrderStatusApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateOrderStatusApiResponseToJson(this);
}
