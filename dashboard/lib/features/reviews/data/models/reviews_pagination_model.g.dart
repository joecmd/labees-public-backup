// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reviews_pagination_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewsPaginationModel _$ReviewsPaginationModelFromJson(
  Map<String, dynamic> json,
) => ReviewsPaginationModel(
  currentPage: _intFromDynamic(json['currentPage']),
  totalPages: _intFromDynamic(json['totalPages']),
  totalItems: _intFromDynamic(json['totalItems']),
  limit: _intFromDynamic(json['limit']),
);

Map<String, dynamic> _$ReviewsPaginationModelToJson(
  ReviewsPaginationModel instance,
) => <String, dynamic>{
  'currentPage': instance.currentPage,
  'totalPages': instance.totalPages,
  'totalItems': instance.totalItems,
  'limit': instance.limit,
};
