// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_measurements_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartMeasurementsModel _$CartMeasurementsModelFromJson(
  Map<String, dynamic> json,
) => CartMeasurementsModel(
  values: Map<String, String>.from(json['values'] as Map),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$CartMeasurementsModelToJson(
  CartMeasurementsModel instance,
) => <String, dynamic>{'values': instance.values, 'notes': ?instance.notes};
