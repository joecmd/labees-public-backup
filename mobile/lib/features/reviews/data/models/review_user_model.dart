import 'package:json_annotation/json_annotation.dart';

part 'review_user_model.g.dart';

// Model for review author user information
// Part of Phase 8 — User Story 5: View & Submit Product Reviews (T098)

@JsonSerializable(createToJson: false)
class ReviewUserModel {
  final String id;
  @JsonKey(name: 'fullName')
  final String name;
  final String? avatarUrl;

  ReviewUserModel({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  factory ReviewUserModel.fromJson(Map<String, dynamic> json) =>
      _$ReviewUserModelFromJson(json);
}
