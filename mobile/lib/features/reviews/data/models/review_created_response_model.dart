import 'package:json_annotation/json_annotation.dart';

part 'review_created_response_model.g.dart';

// Response model for created/updated review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T104)

@JsonSerializable(createToJson: false)
class ReviewCreatedResponseModel {
  final bool success;
  final CreatedReviewModel data;

  ReviewCreatedResponseModel({required this.success, required this.data});

  factory ReviewCreatedResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewCreatedResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class CreatedReviewModel {
  final String id;
  final int rating;
  final String title;
  final String comment;
  final DateTime createdAt;

  CreatedReviewModel({
    required this.id,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
  });

  factory CreatedReviewModel.fromJson(Map<String, dynamic> json) =>
      _$CreatedReviewModelFromJson(json);
}
