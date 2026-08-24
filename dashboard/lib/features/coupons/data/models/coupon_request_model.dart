import 'package:json_annotation/json_annotation.dart';

part 'coupon_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CouponRequestModel {
  final String? code;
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
  final List<String>? productIds;
  final List<String>? categoryIds;
  final bool isActive;

  const CouponRequestModel({
    this.code,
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
    this.productIds,
    this.categoryIds,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => _$CouponRequestModelToJson(this);
}
