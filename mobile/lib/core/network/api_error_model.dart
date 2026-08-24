import 'package:json_annotation/json_annotation.dart';

part 'api_error_model.g.dart';

@JsonSerializable()
class ApiErrorModel {
  final bool? success;
  @JsonKey(name: "error", fromJson: _errorMessageFromJson)
  final String? errorMessage;
  // @JsonKey(name: "meta")
  // final MetaData? metaData;

  ApiErrorModel({this.errorMessage, this.success});

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorModelFromJson(json);

  Map<String, dynamic> toJson() => _$ApiErrorModelToJson(this);
}

String? _errorMessageFromJson(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is Map) {
    final message = value['message'] ?? value['error'] ?? value['code'];
    if (message != null) return message.toString();
  }
  return value.toString();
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
