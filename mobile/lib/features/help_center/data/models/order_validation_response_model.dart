import 'package:json_annotation/json_annotation.dart';

part 'order_validation_response_model.g.dart';

@JsonSerializable()
class OrderValidationProductModel {
  final String? id;
  final String? name;

  OrderValidationProductModel({this.id, this.name});

  factory OrderValidationProductModel.fromJson(Map<String, dynamic> json) =>
      _$OrderValidationProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderValidationProductModelToJson(this);
}

@JsonSerializable()
class OrderValidationItemModel {
  final OrderValidationProductModel? product;

  OrderValidationItemModel({this.product});

  factory OrderValidationItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderValidationItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderValidationItemModelToJson(this);
}

@JsonSerializable()
class OrderValidationBrandModel {
  final String? id;
  final String? name;

  OrderValidationBrandModel({this.id, this.name});

  factory OrderValidationBrandModel.fromJson(Map<String, dynamic> json) =>
      _$OrderValidationBrandModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderValidationBrandModelToJson(this);
}

@JsonSerializable()
class OrderValidationModel {
  final String? id;
  final OrderValidationBrandModel? brand;
  final List<OrderValidationItemModel>? items;

  OrderValidationModel({this.id, this.brand, this.items});

  factory OrderValidationModel.fromJson(Map<String, dynamic> json) =>
      _$OrderValidationModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderValidationModelToJson(this);
}

@JsonSerializable()
class OrderValidationResponseModel {
  final bool success;
  final String? message;
  final OrderValidationModel data;

  OrderValidationResponseModel({
    required this.success,
    this.message,
    required this.data,
  });

  factory OrderValidationResponseModel.fromJson(Map<String, dynamic> json) =>
      _$OrderValidationResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderValidationResponseModelToJson(this);
}
