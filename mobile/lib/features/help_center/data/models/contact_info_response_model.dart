import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/help_center/data/models/contact_info_model.dart';

part 'contact_info_response_model.g.dart';

@JsonSerializable()
class ContactInfoResponseModel {
  final bool success;
  final ContactInfoModel data;

  ContactInfoResponseModel({
    required this.success,
    required this.data,
  });

  factory ContactInfoResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ContactInfoResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactInfoResponseModelToJson(this);
}
