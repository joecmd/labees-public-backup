import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/reviews/data/models/review_summary_model.dart';
import 'package:labees_dashboard/features/reviews/data/models/reviews_pagination_model.dart';

part 'review_list_item_model.g.dart';

@JsonSerializable()
class ReviewUserModel {
  final String? id;
  final String? fullName;

  const ReviewUserModel({this.id, this.fullName});

  factory ReviewUserModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewUserModelToJson(this);
}

@JsonSerializable()
class ReviewProductModel {
  final String? id;
  final String? name;

  const ReviewProductModel({this.id, this.name});

  factory ReviewProductModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewProductModelToJson(this);
}

@JsonSerializable()
class ReviewListItemModel {
  final String? id;
  final int? rating;
  final String? comment;
  final ReviewUserModel? user;
  final ReviewProductModel? product;
  final String? createdAt;
  final String? updatedAt;

  const ReviewListItemModel({
    this.id,
    this.rating,
    this.comment,
    this.user,
    this.product,
    this.createdAt,
    this.updatedAt,
  });

  factory ReviewListItemModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewListItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewListItemModelToJson(this);
}

@JsonSerializable()
class ReviewsData {
  final ReviewSummaryModel? summary;
  final List<ReviewListItemModel>? reviews;
  final ReviewsPaginationModel? pagination;

  const ReviewsData({this.summary, this.reviews, this.pagination});

  factory ReviewsData.fromJson(Map<String, dynamic> json) =>
      _$ReviewsDataFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewsDataToJson(this);
}

@JsonSerializable()
class ReviewsApiResponse {
  final bool? success;
  final ReviewsData? data;

  const ReviewsApiResponse({this.success, this.data});

  factory ReviewsApiResponse.fromJson(Map<String, dynamic> json) =>
      _$ReviewsApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewsApiResponseToJson(this);
}
