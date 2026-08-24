import 'package:json_annotation/json_annotation.dart';

part 'ai_description_model.g.dart';

/// Response of POST /products/ai/description → `{ success, data: { description } }`.
@JsonSerializable()
class AiDescriptionData {
  final String? description;

  const AiDescriptionData({this.description});

  factory AiDescriptionData.fromJson(Map<String, dynamic> json) =>
      _$AiDescriptionDataFromJson(json);

  Map<String, dynamic> toJson() => _$AiDescriptionDataToJson(this);
}

@JsonSerializable()
class AiDescriptionApiResponse {
  final bool? success;
  final AiDescriptionData? data;

  const AiDescriptionApiResponse({this.success, this.data});

  factory AiDescriptionApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AiDescriptionApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AiDescriptionApiResponseToJson(this);
}
