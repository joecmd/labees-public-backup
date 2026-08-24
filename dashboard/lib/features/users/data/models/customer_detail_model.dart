import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'customer_detail_model.g.dart';

/// Matches GET /admin/customers/:customerId response.
/// API returns: { customer: { id, fullName, email, phoneNumber, gender, dob, avatarUrl, totalOrders, totalSpent, createdAt } }
@JsonSerializable()
class CustomerDetailModel {
  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final Gender? gender;
  final DateTime? dob;
  final String? avatarUrl;
  final int? totalOrders;
  final double? totalSpent;
  final DateTime createdAt;

  const CustomerDetailModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.gender,
    this.dob,
    this.avatarUrl,
    this.totalOrders,
    this.totalSpent,
    required this.createdAt,
  });

  factory CustomerDetailModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerDetailModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "customer": {...} }`.
@JsonSerializable()
class CustomerDetailData {
  final CustomerDetailModel? customer;

  const CustomerDetailData({this.customer});

  factory CustomerDetailData.fromJson(Map<String, dynamic> json) =>
      _$CustomerDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerDetailDataToJson(this);
}

@JsonSerializable()
class CustomerDetailApiResponse {
  final bool? success;
  final CustomerDetailData? data;

  const CustomerDetailApiResponse({this.success, this.data});

  factory CustomerDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerDetailApiResponseToJson(this);
}
