import 'package:json_annotation/json_annotation.dart';

part 'coupon_model.g.dart';

@JsonSerializable()
class CouponModel {
  final String id;
  final String code;
  final String name;
  final String? description;
  final String discountType; // percentage | fixed | free_shipping
  final num value;
  final num? maxDiscountCap;
  final num? totalUses;
  final num usesPerCustomer;
  final num? minOrder;
  final bool firstOrderOnly;
  final String? startsAt;
  final String? expiresAt;
  final String appliesTo; // all | products | categories
  final List<String> productIds;
  final List<String> categoryIds;
  final bool isActive;
  final num usedCount;

  const CouponModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.discountType,
    this.value = 0,
    this.maxDiscountCap,
    this.totalUses,
    this.usesPerCustomer = 1,
    this.minOrder,
    this.firstOrderOnly = false,
    this.startsAt,
    this.expiresAt,
    this.appliesTo = 'all',
    this.productIds = const [],
    this.categoryIds = const [],
    this.isActive = true,
    this.usedCount = 0,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) =>
      _$CouponModelFromJson(json);
}

@JsonSerializable()
class CouponsListResponse {
  final bool? success;
  final CouponsListData? data;

  const CouponsListResponse({this.success, this.data});

  factory CouponsListResponse.fromJson(Map<String, dynamic> json) =>
      _$CouponsListResponseFromJson(json);
}

@JsonSerializable()
class CouponsListData {
  final List<CouponModel>? coupons;

  const CouponsListData({this.coupons});

  factory CouponsListData.fromJson(Map<String, dynamic> json) =>
      _$CouponsListDataFromJson(json);
}
