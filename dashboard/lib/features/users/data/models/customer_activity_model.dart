import 'package:json_annotation/json_annotation.dart';

part 'customer_activity_model.g.dart';

/// Matches a single activity item from GET /admin/customers/:customerId/activity.
/// API fields: type, description, timestamp (no id field)
@JsonSerializable()
class CustomerActivityModel {
  final String type;
  final String description;
  final DateTime timestamp;

  const CustomerActivityModel({
    required this.type,
    required this.description,
    required this.timestamp,
  });

  factory CustomerActivityModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivityModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivityModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "activities": [...] }`.
@JsonSerializable()
class CustomerActivitiesData {
  final List<CustomerActivityModel>? activities;

  const CustomerActivitiesData({this.activities});

  factory CustomerActivitiesData.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivitiesDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivitiesDataToJson(this);
}

@JsonSerializable()
class CustomerActivityApiResponse {
  final bool? success;
  final CustomerActivitiesData? data;

  const CustomerActivityApiResponse({this.success, this.data});

  factory CustomerActivityApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivityApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivityApiResponseToJson(this);
}
