import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/features/addresses/data/models/coordinates_model.dart';

import 'order_timeline_entry_model.dart';

part 'order_tracking_response_model.g.dart';

@JsonSerializable(createToJson: false)
class OrderTrackingResponseModel {
  final bool? success;
  final String? message;
  final OrderTrackingModel? data;

  const OrderTrackingResponseModel({this.success, this.message, this.data});

  factory OrderTrackingResponseModel.fromJson(Map<String, dynamic> json) =>
      _$OrderTrackingResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class OrderTrackingModel {
  final String? orderId;
  final String? trackingId;
  @JsonKey(fromJson: OrderStatus.fromString)
  final OrderStatus? status;
  final List<OrderTimelineEntryModel>? timeline;
  final DeliveryTrackingModel? delivery;

  const OrderTrackingModel({
    this.orderId,
    this.trackingId,
    this.status,
    this.timeline,
    this.delivery,
  });

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) =>
      _$OrderTrackingModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class DeliveryTrackingModel {
  final String? provider;
  final String? bookingStatus;
  final String? providerStatus;
  final DeliveryPickupModel? pickup;
  final DeliveryDropoffModel? dropoff;
  final DeliveryDriverModel? driver;
  final DateTime? expectedDeliveryAt;
  final String? lastError;

  const DeliveryTrackingModel({
    this.provider,
    this.bookingStatus,
    this.providerStatus,
    this.pickup,
    this.dropoff,
    this.driver,
    this.expectedDeliveryAt,
    this.lastError,
  });

  factory DeliveryTrackingModel.fromJson(Map<String, dynamic> json) =>
      _$DeliveryTrackingModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class DeliveryPickupModel {
  final CoordinatesModel? coordinates;
  final String? address;

  const DeliveryPickupModel({this.coordinates, this.address});

  factory DeliveryPickupModel.fromJson(Map<String, dynamic> json) =>
      _$DeliveryPickupModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class DeliveryDropoffModel {
  final CoordinatesModel? coordinates;

  const DeliveryDropoffModel({this.coordinates});

  factory DeliveryDropoffModel.fromJson(Map<String, dynamic> json) =>
      _$DeliveryDropoffModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class DeliveryDriverModel {
  final String? name;
  final String? phone;
  final String? profilePicture;
  final CoordinatesModel? location;
  final DateTime? locationUpdatedAt;

  const DeliveryDriverModel({
    this.name,
    this.phone,
    this.profilePicture,
    this.location,
    this.locationUpdatedAt,
  });

  factory DeliveryDriverModel.fromJson(Map<String, dynamic> json) =>
      _$DeliveryDriverModelFromJson(json);
}
