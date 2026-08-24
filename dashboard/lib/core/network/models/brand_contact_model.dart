import 'package:json_annotation/json_annotation.dart';

part 'brand_contact_model.g.dart';

@JsonSerializable(includeIfNull: false)
class BrandContact {
  final String? phone;
  final String? email;
  final String? whatsapp;

  const BrandContact({this.phone, this.email, this.whatsapp});

  factory BrandContact.fromJson(Map<String, dynamic> json) =>
      _$BrandContactFromJson(json);

  Map<String, dynamic> toJson() => _$BrandContactToJson(this);
}
