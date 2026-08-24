import 'package:json_annotation/json_annotation.dart';

part 'contact_info_model.g.dart';

@JsonSerializable()
class ContactInfoModel {
  final String phone;
  final String phoneWorkingHours;
  final String email;
  final String emailResponseTime;
  final String whatsapp;
  final String whatsappAvailability;

  ContactInfoModel({
    required this.phone,
    required this.phoneWorkingHours,
    required this.email,
    required this.emailResponseTime,
    required this.whatsapp,
    required this.whatsappAvailability,
  });

  factory ContactInfoModel.fromJson(Map<String, dynamic> json) =>
      _$ContactInfoModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactInfoModelToJson(this);
}
