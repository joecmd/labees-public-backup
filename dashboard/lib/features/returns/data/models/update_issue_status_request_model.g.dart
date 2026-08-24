// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_issue_status_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateIssueStatusRequestModel _$UpdateIssueStatusRequestModelFromJson(
  Map<String, dynamic> json,
) => UpdateIssueStatusRequestModel(
  status: $enumDecode(_$IssueStatusEnumMap, json['status']),
  adminNote: json['adminNote'] as String?,
);

Map<String, dynamic> _$UpdateIssueStatusRequestModelToJson(
  UpdateIssueStatusRequestModel instance,
) => <String, dynamic>{
  'status': _$IssueStatusEnumMap[instance.status]!,
  'adminNote': instance.adminNote,
};

const _$IssueStatusEnumMap = {
  IssueStatus.submitted: 'submitted',
  IssueStatus.underReview: 'under_review',
  IssueStatus.resolved: 'resolved',
  IssueStatus.rejected: 'rejected',
};
