import 'package:json_annotation/json_annotation.dart';

part 'notification_preferences_model.g.dart';

/// Vendor per-event notification toggles, mirrored 1:1 with the backend
/// `notificationPreferences` sub-object on the user. Sent on `PUT /users/profile`
/// and returned on `GET /users/profile`. All flags nullable so a partial update
/// (only the changed toggles) is possible and a missing field defaults sensibly
/// in the UI.
@JsonSerializable(includeIfNull: false)
class NotificationPreferences {
  final bool? newOrder;
  final bool? orderCancelled;
  final bool? customOrder;
  final bool? refundRequest;
  final bool? productListingStatus;
  final bool? paymentScheduled;
  final bool? paymentCompleted;
  final bool? newReview;
  final bool? weeklySummary;
  final bool? monthlySummary;

  const NotificationPreferences({
    this.newOrder,
    this.orderCancelled,
    this.customOrder,
    this.refundRequest,
    this.productListingStatus,
    this.paymentScheduled,
    this.paymentCompleted,
    this.newReview,
    this.weeklySummary,
    this.monthlySummary,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPreferencesToJson(this);
}
