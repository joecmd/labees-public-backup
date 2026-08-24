import 'package:json_annotation/json_annotation.dart';

part 'order_issue_model.g.dart';

@JsonSerializable(includeIfNull: false)
class OrderIssueModel {
  final String id;
  final String type;
  final String? status;
  final DateTime createdAt;
  final int? orderItemIndex;
  final String? notes;
  final List<String>? fileIds;

  OrderIssueModel({
    required this.id,
    required this.type,
    this.status,
    required this.createdAt,
    this.orderItemIndex,
    this.notes,
    this.fileIds,
  });

  factory OrderIssueModel.fromJson(Map<String, dynamic> json) =>
      _$OrderIssueModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderIssueModelToJson(this);
}
