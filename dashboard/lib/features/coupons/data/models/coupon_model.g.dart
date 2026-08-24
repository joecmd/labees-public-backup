// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponModel _$CouponModelFromJson(Map<String, dynamic> json) => CouponModel(
  id: json['id'] as String,
  code: json['code'] as String,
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
  productIds:
      (json['productIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  categoryIds:
      (json['categoryIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  isActive: json['isActive'] as bool? ?? true,
  usedCount: json['usedCount'] as num? ?? 0,
);

Map<String, dynamic> _$CouponModelToJson(CouponModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'description': instance.description,
      'discountType': instance.discountType,
      'value': instance.value,
      'maxDiscountCap': instance.maxDiscountCap,
      'totalUses': instance.totalUses,
      'usesPerCustomer': instance.usesPerCustomer,
      'minOrder': instance.minOrder,
      'firstOrderOnly': instance.firstOrderOnly,
      'startsAt': instance.startsAt,
      'expiresAt': instance.expiresAt,
      'appliesTo': instance.appliesTo,
      'productIds': instance.productIds,
      'categoryIds': instance.categoryIds,
      'isActive': instance.isActive,
      'usedCount': instance.usedCount,
    };

CouponsListResponse _$CouponsListResponseFromJson(Map<String, dynamic> json) =>
    CouponsListResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : CouponsListData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CouponsListResponseToJson(
  CouponsListResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

CouponsListData _$CouponsListDataFromJson(Map<String, dynamic> json) =>
    CouponsListData(
      coupons: (json['coupons'] as List<dynamic>?)
          ?.map((e) => CouponModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CouponsListDataToJson(CouponsListData instance) =>
    <String, dynamic>{'coupons': instance.coupons};
