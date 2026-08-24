// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_activity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerActivityModel _$CustomerActivityModelFromJson(
  Map<String, dynamic> json,
) => CustomerActivityModel(
  type: json['type'] as String,
  description: json['description'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
);

Map<String, dynamic> _$CustomerActivityModelToJson(
  CustomerActivityModel instance,
) => <String, dynamic>{
  'type': instance.type,
  'description': instance.description,
  'timestamp': instance.timestamp.toIso8601String(),
};

CustomerActivitiesData _$CustomerActivitiesDataFromJson(
  Map<String, dynamic> json,
) => CustomerActivitiesData(
  activities: (json['activities'] as List<dynamic>?)
      ?.map((e) => CustomerActivityModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CustomerActivitiesDataToJson(
  CustomerActivitiesData instance,
) => <String, dynamic>{'activities': instance.activities};

CustomerActivityApiResponse _$CustomerActivityApiResponseFromJson(
  Map<String, dynamic> json,
) => CustomerActivityApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CustomerActivitiesData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerActivityApiResponseToJson(
  CustomerActivityApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
