import 'package:json_annotation/json_annotation.dart';

part 'damaged_item_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class DamagedItemRequestModel {
  final int orderItemIndex;
  final List<String> fileIds;
  final String? notes;

  DamagedItemRequestModel({
    required this.orderItemIndex,
    required this.fileIds,
    this.notes,
  });

  factory DamagedItemRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DamagedItemRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DamagedItemRequestModelToJson(this);
}
