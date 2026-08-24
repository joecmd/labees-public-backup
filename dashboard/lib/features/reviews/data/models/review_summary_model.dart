import 'package:json_annotation/json_annotation.dart';

part 'review_summary_model.g.dart';

@JsonSerializable()
class ReviewSummaryModel {
  final double? averageRating;
  final int? totalReviews;
  final Map<String, int>? ratingDistribution;

  const ReviewSummaryModel({
    this.averageRating,
    this.totalReviews,
    this.ratingDistribution,
  });

  factory ReviewSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewSummaryModelToJson(this);
}
