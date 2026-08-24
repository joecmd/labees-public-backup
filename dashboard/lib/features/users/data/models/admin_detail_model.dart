import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'admin_detail_model.g.dart';

/// Matches GET /admin/users/:userId response.
/// API returns: { user: { id, fullName, email, role, phoneNumber?, gender?,
/// dob?, createdAt } }. Admins usually lack phone/gender/dob, so those are
/// nullable.
@JsonSerializable()
class AdminDetailModel {
  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? phoneNumber;
  final Gender? gender;
  final DateTime? dob;
  final DateTime createdAt;

  const AdminDetailModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneNumber,
    this.gender,
    this.dob,
    required this.createdAt,
  });

  factory AdminDetailModel.fromJson(Map<String, dynamic> json) =>
      _$AdminDetailModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDetailModelToJson(this);
}

/// Intermediate wrapper: API returns `data: { "user": {...} }`.
@JsonSerializable()
class AdminDetailData {
  final AdminDetailModel? user;

  const AdminDetailData({this.user});

  factory AdminDetailData.fromJson(Map<String, dynamic> json) =>
      _$AdminDetailDataFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDetailDataToJson(this);
}

@JsonSerializable()
class AdminDetailApiResponse {
  final bool? success;
  final AdminDetailData? data;

  const AdminDetailApiResponse({this.success, this.data});

  factory AdminDetailApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminDetailApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDetailApiResponseToJson(this);
}
