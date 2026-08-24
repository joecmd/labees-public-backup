// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewSummaryModel _$ReviewSummaryModelFromJson(Map<String, dynamic> json) =>
    ReviewSummaryModel(
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      totalReviews: (json['totalReviews'] as num?)?.toInt(),
      ratingDistribution: (json['ratingDistribution'] as Map<String, dynamic>?)
          ?.map((k, e) => MapEntry(k, (e as num).toInt())),
    );

Map<String, dynamic> _$ReviewSummaryModelToJson(ReviewSummaryModel instance) =>
    <String, dynamic>{
      'averageRating': instance.averageRating,
      'totalReviews': instance.totalReviews,
      'ratingDistribution': instance.ratingDistribution,
    };
