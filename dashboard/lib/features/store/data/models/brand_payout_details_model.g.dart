// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_payout_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandPayoutDetailsModel _$BrandPayoutDetailsModelFromJson(
  Map<String, dynamic> json,
) => BrandPayoutDetailsModel(
  bankName: json['bankName'] as String?,
  accountName: json['accountName'] as String?,
  iban: json['iban'] as String?,
  fawranNumber: json['fawranNumber'] as String?,
  verified: json['verified'] as bool? ?? false,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$BrandPayoutDetailsModelToJson(
  BrandPayoutDetailsModel instance,
) => <String, dynamic>{
  'bankName': instance.bankName,
  'accountName': instance.accountName,
  'iban': instance.iban,
  'fawranNumber': instance.fawranNumber,
  'verified': instance.verified,
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

BrandPayoutDetailsApiResponse _$BrandPayoutDetailsApiResponseFromJson(
  Map<String, dynamic> json,
) => BrandPayoutDetailsApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : BrandPayoutDetailsModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BrandPayoutDetailsApiResponseToJson(
  BrandPayoutDetailsApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
