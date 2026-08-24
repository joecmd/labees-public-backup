// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SettlementBankModel _$SettlementBankModelFromJson(Map<String, dynamic> json) =>
    SettlementBankModel(
      bankName: json['bankName'] as String?,
      accountName: json['accountName'] as String?,
      iban: json['iban'] as String?,
      fawranNumber: json['fawranNumber'] as String?,
      verified: json['verified'] as bool? ?? false,
    );

SettlementRowModel _$SettlementRowModelFromJson(Map<String, dynamic> json) =>
    SettlementRowModel(
      brandId: json['brandId'] as String,
      brandName: json['brandName'] as String,
      month: json['month'] as String,
      commissionPlan: $enumDecode(
        _$CommissionPlanEnumMap,
        json['commissionPlan'],
      ),
      commissionRate: (json['commissionRate'] as num).toDouble(),
      commissionHistory:
          (json['commissionHistory'] as List<dynamic>?)
              ?.map(
                (e) => SettlementCommissionChangeModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
      orderCount: (json['orderCount'] as num).toInt(),
      grossSales: (json['grossSales'] as num).toDouble(),
      commissionAmount: (json['commissionAmount'] as num).toDouble(),
      refundDeduction: (json['refundDeduction'] as num).toDouble(),
      amountDue: (json['amountDue'] as num).toDouble(),
      status: $enumDecode(_$SettlementStatusEnumMap, json['status']),
      bankReady: json['bankReady'] as bool,
      bankDetails: SettlementBankModel.fromJson(
        json['bankDetails'] as Map<String, dynamic>,
      ),
      transferReference: json['transferReference'] as String?,
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),
    );

const _$CommissionPlanEnumMap = {
  CommissionPlan.tier0: 'tier_0',
  CommissionPlan.tier10: 'tier_10',
  CommissionPlan.tier15: 'tier_15',
  CommissionPlan.tier20: 'tier_20',
  CommissionPlan.tier25: 'tier_25',
};

const _$SettlementStatusEnumMap = {
  SettlementStatus.pending: 'pending',
  SettlementStatus.paid: 'paid',
};

SettlementCommissionChangeModel _$SettlementCommissionChangeModelFromJson(
  Map<String, dynamic> json,
) => SettlementCommissionChangeModel(
  plan: $enumDecode(_$CommissionPlanEnumMap, json['plan']),
  rate: (json['rate'] as num).toDouble(),
  effectiveAt: DateTime.parse(json['effectiveAt'] as String),
);

SettlementTotalsModel _$SettlementTotalsModelFromJson(
  Map<String, dynamic> json,
) => SettlementTotalsModel(
  grossSales: (json['grossSales'] as num).toDouble(),
  commissionAmount: (json['commissionAmount'] as num).toDouble(),
  refundDeduction: (json['refundDeduction'] as num).toDouble(),
  amountDue: (json['amountDue'] as num).toDouble(),
);

SettlementsDataModel _$SettlementsDataModelFromJson(
  Map<String, dynamic> json,
) => SettlementsDataModel(
  month: json['month'] as String,
  totals: SettlementTotalsModel.fromJson(
    json['totals'] as Map<String, dynamic>,
  ),
  settlements:
      (json['settlements'] as List<dynamic>?)
          ?.map((e) => SettlementRowModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

SettlementsResponse _$SettlementsResponseFromJson(Map<String, dynamic> json) =>
    SettlementsResponse(
      data: json['data'] == null
          ? null
          : SettlementsDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );
