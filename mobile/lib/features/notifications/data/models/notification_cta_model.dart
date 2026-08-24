import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

part 'notification_cta_model.g.dart';

@JsonSerializable()
class NotificationCtaModel {
  final String label;
  @JsonKey(fromJson: _notificationTargetTypeFromJson)
  final NotificationTargetType targetType;
  final String? targetId;

  NotificationCtaModel({
    required this.label,
    required this.targetType,
    this.targetId,
  });

  static NotificationTargetType _notificationTargetTypeFromJson(String value) {
    switch (value) {
      case 'brand':
        return NotificationTargetType.brand;
      case 'product':
        return NotificationTargetType.product;
      case 'order':
        return NotificationTargetType.order;
      case 'none':
        return NotificationTargetType.none;
      default:
        return NotificationTargetType.none;
    }
  }

  factory NotificationCtaModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationCtaModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationCtaModelToJson(this);
}
