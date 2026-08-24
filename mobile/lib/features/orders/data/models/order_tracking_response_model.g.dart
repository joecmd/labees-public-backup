// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_tracking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderTrackingResponseModel _$OrderTrackingResponseModelFromJson(
  Map<String, dynamic> json,
) => OrderTrackingResponseModel(
  success: json['success'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : OrderTrackingModel.fromJson(json['data'] as Map<String, dynamic>),
);

OrderTrackingModel _$OrderTrackingModelFromJson(Map<String, dynamic> json) =>
    OrderTrackingModel(
      orderId: json['orderId'] as String?,
      trackingId: json['trackingId'] as String?,
      status: OrderStatus.fromString(json['status'] as String?),
      timeline: (json['timeline'] as List<dynamic>?)
          ?.map(
            (e) => OrderTimelineEntryModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      delivery: json['delivery'] == null
          ? null
          : DeliveryTrackingModel.fromJson(
              json['delivery'] as Map<String, dynamic>,
            ),
    );

DeliveryTrackingModel _$DeliveryTrackingModelFromJson(
  Map<String, dynamic> json,
) => DeliveryTrackingModel(
  provider: json['provider'] as String?,
  bookingStatus: json['bookingStatus'] as String?,
  providerStatus: json['providerStatus'] as String?,
  pickup: json['pickup'] == null
      ? null
      : DeliveryPickupModel.fromJson(json['pickup'] as Map<String, dynamic>),
  dropoff: json['dropoff'] == null
      ? null
      : DeliveryDropoffModel.fromJson(json['dropoff'] as Map<String, dynamic>),
  driver: json['driver'] == null
      ? null
      : DeliveryDriverModel.fromJson(json['driver'] as Map<String, dynamic>),
  expectedDeliveryAt: json['expectedDeliveryAt'] == null
      ? null
      : DateTime.parse(json['expectedDeliveryAt'] as String),
  lastError: json['lastError'] as String?,
);

DeliveryPickupModel _$DeliveryPickupModelFromJson(Map<String, dynamic> json) =>
    DeliveryPickupModel(
      coordinates: json['coordinates'] == null
          ? null
          : CoordinatesModel.fromJson(
              json['coordinates'] as Map<String, dynamic>,
            ),
      address: json['address'] as String?,
    );

DeliveryDropoffModel _$DeliveryDropoffModelFromJson(
  Map<String, dynamic> json,
) => DeliveryDropoffModel(
  coordinates: json['coordinates'] == null
      ? null
      : CoordinatesModel.fromJson(json['coordinates'] as Map<String, dynamic>),
);

DeliveryDriverModel _$DeliveryDriverModelFromJson(Map<String, dynamic> json) =>
    DeliveryDriverModel(
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      profilePicture: json['profilePicture'] as String?,
      location: json['location'] == null
          ? null
          : CoordinatesModel.fromJson(json['location'] as Map<String, dynamic>),
      locationUpdatedAt: json['locationUpdatedAt'] == null
          ? null
          : DateTime.parse(json['locationUpdatedAt'] as String),
    );
