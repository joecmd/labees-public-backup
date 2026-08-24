// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerDetailModel _$CustomerDetailModelFromJson(Map<String, dynamic> json) =>
    CustomerDetailModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
      avatarUrl: json['avatarUrl'] as String?,
      totalOrders: (json['totalOrders'] as num?)?.toInt(),
      totalSpent: (json['totalSpent'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CustomerDetailModelToJson(
  CustomerDetailModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
  'phoneNumber': instance.phoneNumber,
  'gender': _$GenderEnumMap[instance.gender],
  'dob': instance.dob?.toIso8601String(),
  'avatarUrl': instance.avatarUrl,
  'totalOrders': instance.totalOrders,
  'totalSpent': instance.totalSpent,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$GenderEnumMap = {Gender.male: 'male', Gender.female: 'female'};

CustomerDetailData _$CustomerDetailDataFromJson(Map<String, dynamic> json) =>
    CustomerDetailData(
      customer: json['customer'] == null
          ? null
          : CustomerDetailModel.fromJson(
              json['customer'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CustomerDetailDataToJson(CustomerDetailData instance) =>
    <String, dynamic>{'customer': instance.customer};

CustomerDetailApiResponse _$CustomerDetailApiResponseFromJson(
  Map<String, dynamic> json,
) => CustomerDetailApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CustomerDetailData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerDetailApiResponseToJson(
  CustomerDetailApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
