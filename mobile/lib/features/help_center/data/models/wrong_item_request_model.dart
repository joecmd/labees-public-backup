import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

part 'wrong_item_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class WrongItemRequestModel {
  final int orderItemIndex;
  final WrongItemResolution resolution;
  final List<String> fileIds;
  final String? notes;

  WrongItemRequestModel({
    required this.orderItemIndex,
    required this.resolution,
    required this.fileIds,
    this.notes,
  });

  factory WrongItemRequestModel.fromJson(Map<String, dynamic> json) =>
      _$WrongItemRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$WrongItemRequestModelToJson(this);
}
