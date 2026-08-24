import 'package:json_annotation/json_annotation.dart';

part 'favorite_action_response_model.g.dart';

// Response model for favorite/follow actions (add/remove/follow/unfollow)
// Part of Phase 6 — User Story 3: View & Manage Favorite Products

@JsonSerializable(createToJson: false)
class FavoriteActionResponseModel {
  final bool success;
  final String? message;

  FavoriteActionResponseModel({required this.success, this.message});

  factory FavoriteActionResponseModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteActionResponseModelFromJson(json);
}
