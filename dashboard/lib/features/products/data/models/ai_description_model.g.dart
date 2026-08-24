// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_description_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiDescriptionData _$AiDescriptionDataFromJson(Map<String, dynamic> json) =>
    AiDescriptionData(description: json['description'] as String?);

Map<String, dynamic> _$AiDescriptionDataToJson(AiDescriptionData instance) =>
    <String, dynamic>{'description': instance.description};

AiDescriptionApiResponse _$AiDescriptionApiResponseFromJson(
  Map<String, dynamic> json,
) => AiDescriptionApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : AiDescriptionData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AiDescriptionApiResponseToJson(
  AiDescriptionApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
