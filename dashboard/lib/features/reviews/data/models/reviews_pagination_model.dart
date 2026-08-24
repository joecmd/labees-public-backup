import 'package:json_annotation/json_annotation.dart';

part 'reviews_pagination_model.g.dart';

/// Distinct pagination shape used by reviews endpoints only.
/// Shape: { currentPage, totalPages, totalItems, limit }
/// Core PaginationModel uses { page, limit, total, totalPages } — not interchangeable.
@JsonSerializable()
class ReviewsPaginationModel {
  @JsonKey(fromJson: _intFromDynamic)
  final int? currentPage;
  @JsonKey(fromJson: _intFromDynamic)
  final int? totalPages;
  @JsonKey(fromJson: _intFromDynamic)
  final int? totalItems;
  @JsonKey(fromJson: _intFromDynamic)
  final int? limit;

  const ReviewsPaginationModel({
    this.currentPage,
    this.totalPages,
    this.totalItems,
    this.limit,
  });

  factory ReviewsPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewsPaginationModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewsPaginationModelToJson(this);
}

int? _intFromDynamic(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
