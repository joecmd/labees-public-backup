import 'package:json_annotation/json_annotation.dart';

part 'api_error_model.g.dart';

@JsonSerializable()
class ApiErrorModel {
  final bool? success;
  @JsonKey(name: "message")
  final String? errorMessage;

  /// HTTP status code of the failing response (e.g. 422). Not part of the
  /// response body — populated by [ApiErrorHandler] so callers can branch on
  /// specific statuses (FR-019: 422 category-removal conflict).
  @JsonKey(includeFromJson: false, includeToJson: false)
  int? statusCode;

  ApiErrorModel({this.errorMessage, this.success, this.statusCode});

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorModelFromJson(json);

  Map<String, dynamic> toJson() => _$ApiErrorModelToJson(this);
}

@JsonSerializable()
class ErrorData {
  final String? type;
  final String? message;
  final List<ErrorDetail>? details;

  ErrorData({this.type, this.message, this.details});

  factory ErrorData.fromJson(Map<String, dynamic> json) =>
      _$ErrorDataFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorDataToJson(this);
}

@JsonSerializable()
class ErrorDetail {
  final String? field;
  final String? message;
  final String? code;

  ErrorDetail({this.field, this.message, this.code});

  factory ErrorDetail.fromJson(Map<String, dynamic> json) =>
      _$ErrorDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ErrorDetailToJson(this);
}

@JsonSerializable()
class MetaData {
  final DateTime? timestamp;
  final int? totalErrors;
  final String? requestId;

  MetaData({this.timestamp, this.totalErrors, this.requestId});

  factory MetaData.fromJson(Map<String, dynamic> json) =>
      _$MetaDataFromJson(json);

  Map<String, dynamic> toJson() => _$MetaDataToJson(this);
}
