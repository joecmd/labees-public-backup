import 'package:json_annotation/json_annotation.dart';

part 'update_settings_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class UpdateSettingsRequestModel {
  final double? shippingFee;
  final String? supportPhone;
  final String? supportEmail;

  const UpdateSettingsRequestModel({
    this.shippingFee,
    this.supportPhone,
    this.supportEmail,
  });

  factory UpdateSettingsRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateSettingsRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateSettingsRequestModelToJson(this);
}
