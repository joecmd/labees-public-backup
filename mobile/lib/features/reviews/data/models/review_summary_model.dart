import 'package:json_annotation/json_annotation.dart';

part 'review_summary_model.g.dart';

// Model for product reviews summary statistics
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T100)

@JsonSerializable(createToJson: false)
class ReviewSummaryModel {
  final double averageRating;
  final int totalReviews;
  @JsonKey(name: 'ratingDistribution')
  final Map<String, int> ratingBreakdown;

  ReviewSummaryModel({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingBreakdown,
  });

  factory ReviewSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewSummaryModelFromJson(json);
}
