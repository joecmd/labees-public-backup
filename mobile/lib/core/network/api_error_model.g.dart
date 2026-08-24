// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_error_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiErrorModel _$ApiErrorModelFromJson(Map<String, dynamic> json) =>
    ApiErrorModel(
      errorMessage: _errorMessageFromJson(json['error']),
      success: json['success'] as bool?,
    );

Map<String, dynamic> _$ApiErrorModelToJson(ApiErrorModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'error': instance.errorMessage,
    };

ErrorData _$ErrorDataFromJson(Map<String, dynamic> json) => ErrorData(
  type: json['type'] as String?,
  message: json['message'] as String?,
  details: (json['details'] as List<dynamic>?)
      ?.map((e) => ErrorDetail.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ErrorDataToJson(ErrorData instance) => <String, dynamic>{
  'type': instance.type,
  'message': instance.message,
  'details': instance.details,
};

ErrorDetail _$ErrorDetailFromJson(Map<String, dynamic> json) => ErrorDetail(
  field: json['field'] as String?,
  message: json['message'] as String?,
  code: json['code'] as String?,
);

Map<String, dynamic> _$ErrorDetailToJson(ErrorDetail instance) =>
    <String, dynamic>{
      'field': instance.field,
      'message': instance.message,
      'code': instance.code,
    };

MetaData _$MetaDataFromJson(Map<String, dynamic> json) => MetaData(
  timestamp: json['timestamp'] == null
      ? null
      : DateTime.parse(json['timestamp'] as String),
  totalErrors: (json['totalErrors'] as num?)?.toInt(),
  requestId: json['requestId'] as String?,
);

Map<String, dynamic> _$MetaDataToJson(MetaData instance) => <String, dynamic>{
  'timestamp': instance.timestamp?.toIso8601String(),
  'totalErrors': instance.totalErrors,
  'requestId': instance.requestId,
};
