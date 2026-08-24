// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponRequestModel _$CouponRequestModelFromJson(Map<String, dynamic> json) =>
    CouponRequestModel(
      code: json['code'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      discountType: json['discountType'] as String,
      value: json['value'] as num? ?? 0,
      maxDiscountCap: json['maxDiscountCap'] as num?,
      totalUses: json['totalUses'] as num?,
      usesPerCustomer: json['usesPerCustomer'] as num? ?? 1,
      minOrder: json['minOrder'] as num?,
      firstOrderOnly: json['firstOrderOnly'] as bool? ?? false,
      startsAt: json['startsAt'] as String?,
      expiresAt: json['expiresAt'] as String?,
      appliesTo: json['appliesTo'] as String? ?? 'all',
      productIds: (json['productIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      categoryIds: (json['categoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$CouponRequestModelToJson(CouponRequestModel instance) =>
    <String, dynamic>{
      'code': ?instance.code,
      'name': instance.name,
      'description': ?instance.description,
      'discountType': instance.discountType,
      'value': instance.value,
      'maxDiscountCap': ?instance.maxDiscountCap,
      'totalUses': ?instance.totalUses,
      'usesPerCustomer': instance.usesPerCustomer,
      'minOrder': ?instance.minOrder,
      'firstOrderOnly': instance.firstOrderOnly,
      'startsAt': ?instance.startsAt,
      'expiresAt': ?instance.expiresAt,
      'appliesTo': instance.appliesTo,
      'productIds': ?instance.productIds,
      'categoryIds': ?instance.categoryIds,
      'isActive': instance.isActive,
    };
