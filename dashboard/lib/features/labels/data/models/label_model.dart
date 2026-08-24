import 'package:json_annotation/json_annotation.dart';

part 'label_model.g.dart';

@JsonSerializable()
class LabelModel {
  final String id;
  final String name;

  const LabelModel({required this.id, required this.name});

  factory LabelModel.fromJson(Map<String, dynamic> json) =>
      _$LabelModelFromJson(json);
}

@JsonSerializable()
class LabelsListResponse {
  final bool? success;
  final LabelsListData? data;

  const LabelsListResponse({this.success, this.data});

  factory LabelsListResponse.fromJson(Map<String, dynamic> json) =>
      _$LabelsListResponseFromJson(json);
}

@JsonSerializable()
class LabelsListData {
  final List<LabelModel>? labels;

  const LabelsListData({this.labels});

  factory LabelsListData.fromJson(Map<String, dynamic> json) =>
      _$LabelsListDataFromJson(json);
}
