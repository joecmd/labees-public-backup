import 'package:json_annotation/json_annotation.dart';
import 'package:labees/core/helpers/constants.dart';

part 'brand_model.g.dart';

@JsonSerializable(createToJson: false)
class BrandModel {
  final String? id;
  final String? name;
  final String? description;
  final String? imageUrl;
  final String? logoUrl;
  final String? coverUrl;
  final BrandContact? contact;
  @JsonKey(fromJson: brandOwnerFromJson)
  final BrandOwner? owner;
  @JsonKey(name: 'members')
  final List<String>? membersIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BrandModel({
    this.id,
    this.name,
    this.description,
    this.owner,
    this.createdAt,
    this.updatedAt,
    this.imageUrl,
    this.logoUrl,
    this.coverUrl,
    this.contact,
    this.membersIds,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  String get displayImageUrl {
    for (final value in [logoUrl, imageUrl, coverUrl]) {
      if (value?.trim().isNotEmpty == true) return value!.trim();
    }
    return '';
  }
}

@JsonSerializable(createToJson: false)
class BrandContact {
  final String? phone;
  final String? email;
  final String? whatsapp;

  const BrandContact({this.phone, this.email, this.whatsapp});

  factory BrandContact.fromJson(Map<String, dynamic> json) =>
      _$BrandContactFromJson(json);
}

BrandOwner? brandOwnerFromJson(dynamic json) {
  if (json is String) return BrandOwner(id: json);
  if (json is Map<String, dynamic>) return BrandOwner.fromJson(json);
  return null;
}

@JsonSerializable(createToJson: false)
class BrandOwner {
  final String? id;
  final String? fullName;
  final String? email;
  @JsonKey(fromJson: UserRole.fromString)
  final UserRole? role;

  BrandOwner({this.id, this.fullName, this.email, this.role});

  factory BrandOwner.fromJson(Map<String, dynamic> json) =>
      _$BrandOwnerFromJson(json);
}
