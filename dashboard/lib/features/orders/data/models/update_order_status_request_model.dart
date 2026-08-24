import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_order_status_request_model.g.dart';

@JsonSerializable()
class UpdateOrderStatusRequestModel {
  final OrderStatus status;

  const UpdateOrderStatusRequestModel({required this.status});

  factory UpdateOrderStatusRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateOrderStatusRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateOrderStatusRequestModelToJson(this);
}
