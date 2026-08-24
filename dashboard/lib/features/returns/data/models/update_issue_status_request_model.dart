import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';

part 'update_issue_status_request_model.g.dart';

@JsonSerializable()
class UpdateIssueStatusRequestModel {
  final IssueStatus status;
  final String? adminNote;

  const UpdateIssueStatusRequestModel({required this.status, this.adminNote});

  factory UpdateIssueStatusRequestModel.fromJson(Map<String, dynamic> json) =>
      _$UpdateIssueStatusRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateIssueStatusRequestModelToJson(this);
}
