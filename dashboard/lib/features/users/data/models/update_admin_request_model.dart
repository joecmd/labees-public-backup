import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_admin_request_model.g.dart';

/// Body for PUT /admin/users/:userId. All fields optional (partial update):
/// the screen sends only what changed, empty inputs become null and are
/// omitted. `password` is an optional reset (blank = unchanged). `role` may
/// only be admin or customer (backend rejects anything else).
@JsonSerializable(includeIfNull: false)
class UpdateAdminRequestModel {
  final String? fullName;
  final String? email;
  final String? password;
  final UserRole? role;

  const UpdateAdminRequestModel({
    this.fullName,
    this.email,
    this.password,
    this.role,
  });

  factory UpdateAdminRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateAdminRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAdminRequestModelToJson(this);
}
