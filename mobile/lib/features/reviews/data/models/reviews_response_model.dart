import 'package:json_annotation/json_annotation.dart';
import 'package:labees/features/reviews/data/models/review_model.dart';
import 'package:labees/features/reviews/data/models/review_summary_model.dart';
import 'package:labees/features/favorite/data/models/favorite_products_response_model.dart'
    show PaginationModel;

part 'reviews_response_model.g.dart';

// Response model for product reviews list with pagination and summary
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T101)

@JsonSerializable(createToJson: false)
class ReviewsResponseModel {
  final bool success;
  final ReviewsDataModel data;

  ReviewsResponseModel({required this.success, required this.data});

  factory ReviewsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewsResponseModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class ReviewsDataModel {
  final ReviewSummaryModel? summary;
  final List<ReviewModel> reviews;
  final PaginationModel? pagination;

  ReviewsDataModel({
    this.summary,
    required this.reviews,
    this.pagination,
  });

  factory ReviewsDataModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewsDataModelFromJson(json);
}

@JsonSerializable(createToJson: false)
class ReviewPaginationModel {
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  ReviewPaginationModel({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  factory ReviewPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewPaginationModelFromJson(json);
}
