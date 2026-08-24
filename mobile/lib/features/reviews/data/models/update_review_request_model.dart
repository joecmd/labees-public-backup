import 'package:json_annotation/json_annotation.dart';

part 'update_review_request_model.g.dart';

// Request model for updating an existing product review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T103)

@JsonSerializable(createToJson: true)
class UpdateReviewRequestModel {
  final int? rating;
  final String? title;
  final String? comment;

  UpdateReviewRequestModel({
    this.rating,
    this.title,
    this.comment,
  });

  factory UpdateReviewRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateReviewRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateReviewRequestModelToJson(this);
}
