import 'package:json_annotation/json_annotation.dart';

part 'cancel_order_response_model.g.dart';

@JsonSerializable()
class CancelledOrderModel {
  final String id;
  final String status;
  final String message;

  CancelledOrderModel({
    required this.id,
    required this.status,
    required this.message,
  });

  factory CancelledOrderModel.fromJson(Map<String, dynamic> json) =>
      _$CancelledOrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelledOrderModelToJson(this);
}

@JsonSerializable()
class CancelOrderDataModel {
  final CancelledOrderModel order;

  CancelOrderDataModel({required this.order});

  factory CancelOrderDataModel.fromJson(Map<String, dynamic> json) =>
      _$CancelOrderDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelOrderDataModelToJson(this);
}

@JsonSerializable()
class CancelOrderResponseModel {
  final bool success;
  final CancelOrderDataModel data;

  CancelOrderResponseModel({required this.success, required this.data});

  factory CancelOrderResponseModel.fromJson(Map<String, dynamic> json) =>
      _$CancelOrderResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelOrderResponseModelToJson(this);
}
