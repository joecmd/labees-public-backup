// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartSummaryModel _$CartSummaryModelFromJson(Map<String, dynamic> json) =>
    CartSummaryModel(
      totalItems: (json['totalItems'] as num?)?.toInt(),
      grandTotal: (json['grandTotal'] as num?)?.toDouble(),
      totalBrands: (json['totalBrands'] as num?)?.toInt(),
      priceChangesDetected: json['priceChangesDetected'] as bool?,
    );
