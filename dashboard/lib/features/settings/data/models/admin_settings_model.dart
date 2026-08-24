import 'package:json_annotation/json_annotation.dart';

part 'admin_settings_model.g.dart';

@JsonSerializable()
class AdminSettingsModel {
  final double shippingFee;
  final String supportPhone;
  final String supportEmail;
  final DateTime? updatedAt;

  const AdminSettingsModel({
    required this.shippingFee,
    required this.supportPhone,
    required this.supportEmail,
    this.updatedAt,
  });

  factory AdminSettingsModel.fromJson(Map<String, dynamic> json) =>
      _$AdminSettingsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSettingsModelToJson(this);
}

/// Wraps the `data` field from `GET /admin/settings` and `PATCH /admin/settings`.
@JsonSerializable()
class AdminSettingsApiResponse {
  final bool? success;
  final AdminSettingsModel? data;

  const AdminSettingsApiResponse({this.success, this.data});

  factory AdminSettingsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminSettingsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AdminSettingsApiResponseToJson(this);
}
