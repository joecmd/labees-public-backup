// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerListItemModel _$CustomerListItemModelFromJson(
  Map<String, dynamic> json,
) => CustomerListItemModel(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  email: json['email'] as String,
  phoneNumber: json['phoneNumber'] as String?,
  totalOrders: (json['totalOrders'] as num?)?.toInt(),
  totalSpent: (json['totalSpent'] as num?)?.toDouble(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CustomerListItemModelToJson(
  CustomerListItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'email': instance.email,
  'phoneNumber': instance.phoneNumber,
  'totalOrders': instance.totalOrders,
  'totalSpent': instance.totalSpent,
  'createdAt': instance.createdAt.toIso8601String(),
};

CustomerListData _$CustomerListDataFromJson(
  Map<String, dynamic> json,
) => CustomerListData(
  customers: (json['customers'] as List<dynamic>?)
      ?.map((e) => CustomerListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerListDataToJson(CustomerListData instance) =>
    <String, dynamic>{
      'customers': instance.customers,
      'pagination': instance.pagination,
    };

CustomerListApiResponse _$CustomerListApiResponseFromJson(
  Map<String, dynamic> json,
) => CustomerListApiResponse(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : CustomerListData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CustomerListApiResponseToJson(
  CustomerListApiResponse instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};
