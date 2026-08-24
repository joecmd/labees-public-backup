import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/help_center/data/models/order_issue_model.dart';

part 'order_issue_response_model.g.dart';

@JsonSerializable()
class OrderIssueResponseModel {
  final bool success;
  final OrderIssueModel data;

  OrderIssueResponseModel({required this.success, required this.data});

  factory OrderIssueResponseModel.fromJson(Map<String, dynamic> json) =>
      _$OrderIssueResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderIssueResponseModelToJson(this);
}
