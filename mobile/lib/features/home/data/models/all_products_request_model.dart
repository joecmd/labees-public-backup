import 'package:json_annotation/json_annotation.dart';

part 'all_products_request_model.g.dart';

@JsonSerializable(createFactory: false)
class AllProductsRequestModel {
  final int page;
  final int limit;
  final List<String>? categoryIds;

  AllProductsRequestModel({required this.page, required this.limit, this.categoryIds});

  Map<String, dynamic> toJson() => _$AllProductsRequestModelToJson(this);
}
