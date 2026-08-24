import 'package:json_annotation/json_annotation.dart';

part 'brand_payout_details_model.g.dart';

@JsonSerializable()
class BrandPayoutDetailsModel {
  final String? bankName;
  final String? accountName;
  final String? iban;
  final String? fawranNumber;
  final bool verified;
  final DateTime? updatedAt;

  const BrandPayoutDetailsModel({
    this.bankName,
    this.accountName,
    this.iban,
    this.fawranNumber,
    this.verified = false,
    this.updatedAt,
  });

  factory BrandPayoutDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$BrandPayoutDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$BrandPayoutDetailsModelToJson(this);
}

@JsonSerializable()
class BrandPayoutDetailsApiResponse {
  final bool? success;
  final BrandPayoutDetailsModel? data;

  const BrandPayoutDetailsApiResponse({this.success, this.data});

  factory BrandPayoutDetailsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$BrandPayoutDetailsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BrandPayoutDetailsApiResponseToJson(this);
}
