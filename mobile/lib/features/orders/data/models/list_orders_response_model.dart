import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/models/pagination_model.dart';

import 'order_preview_model.dart';

part 'list_orders_response_model.g.dart';

@JsonSerializable(createToJson: false)
class ListOrdersResponseModel {
  final bool? success;
  final String? message;
  final OrdersDataModel? data;

  ListOrdersResponseModel({this.success, this.message, this.data});

  factory ListOrdersResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ListOrdersResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class OrdersDataModel {
  final List<OrderPreviewModel>? orders;
  final PaginationModel? pagination;

  OrdersDataModel({this.orders, this.pagination});

  factory OrdersDataModel.fromJson(Map<String, dynamic> json) =>
      _$OrdersDataModelFromJson(json);
}
