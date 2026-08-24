import 'package:json_annotation/json_annotation.dart';

part 'submit_review_request_model.g.dart';

// Request model for submitting a new product review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T102)

@JsonSerializable(createToJson: true)
class SubmitReviewRequestModel {
  final int rating;
  final String title;
  final String comment;

  SubmitReviewRequestModel({
    required this.rating,
    required this.title,
    required this.comment,
  });

  factory SubmitReviewRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SubmitReviewRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SubmitReviewRequestModelToJson(this);
}
