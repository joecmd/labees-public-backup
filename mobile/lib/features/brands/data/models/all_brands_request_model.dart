import 'package:json_annotation/json_annotation.dart';

part 'all_brands_request_model.g.dart';

@JsonSerializable(createFactory: false)
class AllBrandsRequestModel {
  final int page;
  final int limit;
  final String? search;
  @JsonKey(toJson: sortByToJson)
  final SortBy? sort;
  final List<String>? categoryIds;

  AllBrandsRequestModel({required this.page, required this.limit, this.search, this.sort, this.categoryIds});

  Map<String, dynamic> toJson() => _$AllBrandsRequestModelToJson(this);
}

enum SortBy { asc, des }

String sortByToJson(SortBy? sortBy) {
  if (sortBy == null) return '';
  return sortBy == SortBy.asc ? 'asc' : 'des';
}
