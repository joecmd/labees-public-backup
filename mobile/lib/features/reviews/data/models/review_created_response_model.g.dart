// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_created_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewCreatedResponseModel _$ReviewCreatedResponseModelFromJson(
  Map<String, dynamic> json,
) => ReviewCreatedResponseModel(
  success: json['success'] as bool,
  data: CreatedReviewModel.fromJson(json['data'] as Map<String, dynamic>),
);

CreatedReviewModel _$CreatedReviewModelFromJson(Map<String, dynamic> json) =>
    CreatedReviewModel(
      id: json['id'] as String,
      rating: (json['rating'] as num).toInt(),
      title: json['title'] as String,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
