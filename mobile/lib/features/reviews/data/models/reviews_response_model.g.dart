// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reviews_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewsResponseModel _$ReviewsResponseModelFromJson(
  Map<String, dynamic> json,
) => ReviewsResponseModel(
  success: json['success'] as bool,
  data: ReviewsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

ReviewsDataModel _$ReviewsDataModelFromJson(
  Map<String, dynamic> json,
) => ReviewsDataModel(
  summary: json['summary'] == null
      ? null
      : ReviewSummaryModel.fromJson(json['summary'] as Map<String, dynamic>),
  reviews: (json['reviews'] as List<dynamic>)
      .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>),
);

ReviewPaginationModel _$ReviewPaginationModelFromJson(
  Map<String, dynamic> json,
) => ReviewPaginationModel(
  currentPage: (json['currentPage'] as num).toInt(),
  lastPage: (json['lastPage'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  perPage: (json['perPage'] as num).toInt(),
);
