// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPreferences _$NotificationPreferencesFromJson(
  Map<String, dynamic> json,
) => NotificationPreferences(
  newOrder: json['newOrder'] as bool?,
  orderCancelled: json['orderCancelled'] as bool?,
  customOrder: json['customOrder'] as bool?,
  refundRequest: json['refundRequest'] as bool?,
  productListingStatus: json['productListingStatus'] as bool?,
  paymentScheduled: json['paymentScheduled'] as bool?,
  paymentCompleted: json['paymentCompleted'] as bool?,
  newReview: json['newReview'] as bool?,
  weeklySummary: json['weeklySummary'] as bool?,
  monthlySummary: json['monthlySummary'] as bool?,
);

Map<String, dynamic> _$NotificationPreferencesToJson(
  NotificationPreferences instance,
) => <String, dynamic>{
  'newOrder': ?instance.newOrder,
  'orderCancelled': ?instance.orderCancelled,
  'customOrder': ?instance.customOrder,
  'refundRequest': ?instance.refundRequest,
  'productListingStatus': ?instance.productListingStatus,
  'paymentScheduled': ?instance.paymentScheduled,
  'paymentCompleted': ?instance.paymentCompleted,
  'newReview': ?instance.newReview,
  'weeklySummary': ?instance.weeklySummary,
  'monthlySummary': ?instance.monthlySummary,
};
