import 'package:json_annotation/json_annotation.dart';

part 'user_audit_model.g.dart';

@JsonSerializable()
class UserAuditModel {
  final String id;
  final String action;
  final String actorId;
  final String actorName;
  final Map<String, dynamic>? details;
  final DateTime createdAt;

  const UserAuditModel({
    required this.id,
    required this.action,
    required this.actorId,
    required this.actorName,
    this.details,
    required this.createdAt,
  });

  factory UserAuditModel.fromJson(Map<String, dynamic> json) =>
      _$UserAuditModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserAuditModelToJson(this);
}

@JsonSerializable()
class UserAuditData {
  final List<UserAuditModel> audit;

  const UserAuditData({this.audit = const []});

  factory UserAuditData.fromJson(Map<String, dynamic> json) =>
      _$UserAuditDataFromJson(json);

  Map<String, dynamic> toJson() => _$UserAuditDataToJson(this);
}

@JsonSerializable()
class UserAuditApiResponse {
  final bool? success;
  final UserAuditData? data;

  const UserAuditApiResponse({this.success, this.data});

  factory UserAuditApiResponse.fromJson(Map<String, dynamic> json) =>
      _$UserAuditApiResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserAuditApiResponseToJson(this);
}
