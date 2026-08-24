// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_cta_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationCtaModel _$NotificationCtaModelFromJson(
  Map<String, dynamic> json,
) => NotificationCtaModel(
  label: json['label'] as String,
  targetType: NotificationCtaModel._notificationTargetTypeFromJson(
    json['targetType'] as String,
  ),
  targetId: json['targetId'] as String?,
);

Map<String, dynamic> _$NotificationCtaModelToJson(
  NotificationCtaModel instance,
) => <String, dynamic>{
  'label': instance.label,
  'targetType': _$NotificationTargetTypeEnumMap[instance.targetType]!,
  'targetId': instance.targetId,
};

const _$NotificationTargetTypeEnumMap = {
  NotificationTargetType.brand: 'brand',
  NotificationTargetType.product: 'product',
  NotificationTargetType.order: 'order',
  NotificationTargetType.none: 'none',
};
