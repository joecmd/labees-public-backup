// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'label_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LabelModel _$LabelModelFromJson(Map<String, dynamic> json) =>
    LabelModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$LabelModelToJson(LabelModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

LabelsListResponse _$LabelsListResponseFromJson(Map<String, dynamic> json) =>
    LabelsListResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : LabelsListData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$LabelsListResponseToJson(LabelsListResponse instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};

LabelsListData _$LabelsListDataFromJson(Map<String, dynamic> json) =>
    LabelsListData(
      labels: (json['labels'] as List<dynamic>?)
          ?.map((e) => LabelModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LabelsListDataToJson(LabelsListData instance) =>
    <String, dynamic>{'labels': instance.labels};
