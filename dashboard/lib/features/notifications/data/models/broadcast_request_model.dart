import 'package:json_annotation/json_annotation.dart';

part 'broadcast_request_model.g.dart';

/// Body for `POST /notifications/admin/broadcast`.
@JsonSerializable(includeIfNull: false)
class BroadcastRequestModel {
  final String title;
  final String body;
  // 'brand' | 'product' | 'category' | 'none'
  final String targetType;
  final String? targetId;
  final String? imageUrl;

  const BroadcastRequestModel({
    required this.title,
    required this.body,
    this.targetType = 'none',
    this.targetId,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => _$BroadcastRequestModelToJson(this);
}
