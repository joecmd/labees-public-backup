import 'package:json_annotation/json_annotation.dart';

part 'missing_item_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class MissingItemRequestModel {
  final int orderItemIndex;
  final String? notes;
  final List<String>? fileIds;

  MissingItemRequestModel({
    required this.orderItemIndex,
    this.notes,
    this.fileIds,
  });

  factory MissingItemRequestModel.fromJson(Map<String, dynamic> json) =>
      _$MissingItemRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$MissingItemRequestModelToJson(this);
}
