// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewSummaryModel _$ReviewSummaryModelFromJson(Map<String, dynamic> json) =>
    ReviewSummaryModel(
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: (json['totalReviews'] as num).toInt(),
      ratingBreakdown: Map<String, int>.from(json['ratingDistribution'] as Map),
    );
