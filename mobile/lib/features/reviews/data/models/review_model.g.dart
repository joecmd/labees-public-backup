// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewModel _$ReviewModelFromJson(Map<String, dynamic> json) => ReviewModel(
  id: json['id'] as String,
  rating: (json['rating'] as num).toInt(),
  title: json['title'] as String?,
  comment: json['comment'] as String,
  user: ReviewUserModel.fromJson(json['user'] as Map<String, dynamic>),
  product: json['product'] == null
      ? null
      : ReviewProductModel.fromJson(json['product'] as Map<String, dynamic>),
  isOwnReview: json['isOwnReview'] as bool?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

ReviewProductModel _$ReviewProductModelFromJson(Map<String, dynamic> json) =>
    ReviewProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
    );
