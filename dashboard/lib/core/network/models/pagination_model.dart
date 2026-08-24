import 'package:json_annotation/json_annotation.dart';

part 'pagination_model.g.dart';

int? _intFromDynamic(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

@JsonSerializable()
class PaginationModel {
  @JsonKey(fromJson: _intFromDynamic)
  final int? page;
  @JsonKey(fromJson: _intFromDynamic)
  final int? limit;
  @JsonKey(fromJson: _intFromDynamic)
  final int? total;
  @JsonKey(fromJson: _intFromDynamic)
  final int? totalPages;

  const PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationModel.fromJson(Map<String, dynamic> json) =>
      _$PaginationModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationModelToJson(this);
}
