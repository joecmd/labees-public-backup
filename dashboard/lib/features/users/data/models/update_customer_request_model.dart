import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_customer_request_model.g.dart';

@JsonSerializable()
class UpdateCustomerRequestModel {
  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final Gender? gender;

  const UpdateCustomerRequestModel({
    this.fullName,
    this.email,
    this.phoneNumber,
    this.gender,
  });

  factory UpdateCustomerRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateCustomerRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCustomerRequestModelToJson(this);
}
