import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/reviews/data/models/review_user_model.dart';

part 'review_model.g.dart';

// Model for individual product review
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T099)

@JsonSerializable(createToJson: false)
class ReviewModel {
  final String id;
  final int rating;
  final String? title;
  final String comment;
  final ReviewUserModel user;
  final ReviewProductModel? product;
  final bool? isOwnReview;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.rating,
    this.title,
    required this.comment,
    required this.user,
    this.product,
    required this.isOwnReview,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class ReviewProductModel {
  final String id;
  final String name;
  final String? imageUrl;

  const ReviewProductModel({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  factory ReviewProductModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewProductModelFromJson(json);
}
