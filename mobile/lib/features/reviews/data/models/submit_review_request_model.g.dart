// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_review_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubmitReviewRequestModel _$SubmitReviewRequestModelFromJson(
  Map<String, dynamic> json,
) => SubmitReviewRequestModel(
  rating: (json['rating'] as num).toInt(),
  title: json['title'] as String,
  comment: json['comment'] as String,
);

Map<String, dynamic> _$SubmitReviewRequestModelToJson(
  SubmitReviewRequestModel instance,
) => <String, dynamic>{
  'rating': instance.rating,
  'title': instance.title,
  'comment': instance.comment,
};
