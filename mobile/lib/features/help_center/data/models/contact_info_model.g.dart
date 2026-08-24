// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_info_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactInfoModel _$ContactInfoModelFromJson(Map<String, dynamic> json) =>
    ContactInfoModel(
      phone: json['phone'] as String,
      phoneWorkingHours: json['phoneWorkingHours'] as String,
      email: json['email'] as String,
      emailResponseTime: json['emailResponseTime'] as String,
      whatsapp: json['whatsapp'] as String,
      whatsappAvailability: json['whatsappAvailability'] as String,
    );

Map<String, dynamic> _$ContactInfoModelToJson(ContactInfoModel instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'phoneWorkingHours': instance.phoneWorkingHours,
      'email': instance.email,
      'emailResponseTime': instance.emailResponseTime,
      'whatsapp': instance.whatsapp,
      'whatsappAvailability': instance.whatsappAvailability,
    };
