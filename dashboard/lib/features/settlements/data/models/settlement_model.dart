import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'settlement_model.g.dart';

@JsonSerializable(createToJson: false)
class SettlementBankModel {
  final String? bankName;
  final String? accountName;
  final String? iban;
  final String? fawranNumber;
  final bool verified;

  const SettlementBankModel({
    this.bankName,
    this.accountName,
    this.iban,
    this.fawranNumber,
    this.verified = false,
  });

  factory SettlementBankModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementBankModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SettlementRowModel {
  final String brandId;
  final String brandName;
  final String month;
  final CommissionPlan commissionPlan;
  final double commissionRate;
  final List<SettlementCommissionChangeModel> commissionHistory;
  final int orderCount;
  final double grossSales;
  final double commissionAmount;
  final double refundDeduction;
  final double amountDue;
  final SettlementStatus status;
  final bool bankReady;
  final SettlementBankModel bankDetails;
  final String? transferReference;
  final DateTime? paidAt;

  const SettlementRowModel({
    required this.brandId,
    required this.brandName,
    required this.month,
    required this.commissionPlan,
    required this.commissionRate,
    this.commissionHistory = const [],
    required this.orderCount,
    required this.grossSales,
    required this.commissionAmount,
    required this.refundDeduction,
    required this.amountDue,
    required this.status,
    required this.bankReady,
    required this.bankDetails,
    this.transferReference,
    this.paidAt,
  });

  factory SettlementRowModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementRowModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SettlementCommissionChangeModel {
  final CommissionPlan plan;
  final double rate;
  final DateTime effectiveAt;

  const SettlementCommissionChangeModel({
    required this.plan,
    required this.rate,
    required this.effectiveAt,
  });

  factory SettlementCommissionChangeModel.fromJson(
    Map<String, dynamic> json,
  ) => _$SettlementCommissionChangeModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SettlementTotalsModel {
  final double grossSales;
  final double commissionAmount;
  final double refundDeduction;
  final double amountDue;

  const SettlementTotalsModel({
    required this.grossSales,
    required this.commissionAmount,
    required this.refundDeduction,
    required this.amountDue,
  });

  factory SettlementTotalsModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementTotalsModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SettlementsDataModel {
  final String month;
  final SettlementTotalsModel totals;
  final List<SettlementRowModel> settlements;

  const SettlementsDataModel({
    required this.month,
    required this.totals,
    this.settlements = const [],
  });

  factory SettlementsDataModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementsDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class SettlementsResponse {
  final SettlementsDataModel? data;

  const SettlementsResponse({this.data});

  factory SettlementsResponse.fromJson(Map<String, dynamic> json) =>
      _$SettlementsResponseFromJson(json);
}
