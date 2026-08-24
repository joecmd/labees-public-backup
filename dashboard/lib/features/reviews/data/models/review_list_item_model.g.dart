// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewUserModel _$ReviewUserModelFromJson(Map<String, dynamic> json) =>
    ReviewUserModel(
      id: json['id'] as String?,
      fullName: json['fullName'] as String?,
    );

Map<String, dynamic> _$ReviewUserModelToJson(ReviewUserModel instance) =>
    <String, dynamic>{'id': instance.id, 'fullName': instance.fullName};

ReviewProductModel _$ReviewProductModelFromJson(Map<String, dynamic> json) =>
    ReviewProductModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$ReviewProductModelToJson(ReviewProductModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

ReviewListItemModel _$ReviewListItemModelFromJson(Map<String, dynamic> json) =>
    ReviewListItemModel(
      id: json['id'] as String?,
      rating: (json['rating'] as num?)?.toInt(),
      comment: json['comment'] as String?,
      user: json['user'] == null
          ? null
          : ReviewUserModel.fromJson(json['user'] as Map<String, dynamic>),
      product: json['product'] == null
          ? null
          : ReviewProductModel.fromJson(
              json['product'] as Map<String, dynamic>,
            ),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$ReviewListItemModelToJson(
  ReviewListItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'rating': instance.rating,
  'comment': instance.comment,
  'user': instance.user,
  'product': instance.product,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

ReviewsData _$ReviewsDataFromJson(Map<String, dynamic> json) => ReviewsData(
  summary: json['summary'] == null
      ? null
      : ReviewSummaryModel.fromJson(json['summary'] as Map<String, dynamic>),
  reviews: (json['reviews'] as List<dynamic>?)
      ?.map((e) => ReviewListItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : ReviewsPaginationModel.fromJson(
          json['pagination'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ReviewsDataToJson(ReviewsData instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'reviews': instance.reviews,
      'pagination': instance.pagination,
    };

ReviewsApiResponse _$ReviewsApiResponseFromJson(Map<String, dynamic> json) =>
    ReviewsApiResponse(
      success: json['success'] as bool?,
      data: json['data'] == null
          ? null
          : ReviewsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ReviewsApiResponseToJson(ReviewsApiResponse instance) =>
    <String, dynamic>{'success': instance.success, 'data': instance.data};
