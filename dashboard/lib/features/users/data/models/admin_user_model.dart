import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'admin_user_model.g.dart';

@JsonSerializable()
class AdminUserModel {
  final String id;
  final String fullName;
  final String email;
  final Gender? gender;
  final String? phoneNumber;
  final UserRole role;
  final bool isSuspended;
  final String accountStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const AdminUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.gender,
    this.phoneNumber,
    required this.role,
    this.isSuspended = false,
    this.accountStatus = 'active',
    required this.createdAt,
    this.updatedAt,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) =>
      _$AdminUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUserModelToJson(this);
}
