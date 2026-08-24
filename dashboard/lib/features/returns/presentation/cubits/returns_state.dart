import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_detail_model.dart';

part 'returns_state.freezed.dart';

@freezed
sealed class ReturnsState with _$ReturnsState {
  const factory ReturnsState.initial() = _Initial;

  // — Admin: Issue Detail —
  const factory ReturnsState.detailLoading() = ReturnsDetailLoading;
  const factory ReturnsState.detailSuccess(IssueDetailModel issue) =
      ReturnsDetailSuccess;
  const factory ReturnsState.detailError({required String message}) =
      ReturnsDetailError;

  // — Admin: Update Issue Status —
  const factory ReturnsState.updateLoading() = ReturnsUpdateLoading;
  const factory ReturnsState.updateSuccess(IssueDetailModel issue) =
      ReturnsUpdateSuccess;
  const factory ReturnsState.updateError({required String message}) =
      ReturnsUpdateError;

  // — Vendor: Issue Detail (reuses IssueDetailModel — same endpoint, same shape) —
  const factory ReturnsState.issueDetailLoading() = VendorIssueDetailLoading;
  const factory ReturnsState.issueDetailSuccess(IssueDetailModel issue) =
      VendorIssueDetailSuccess;
  const factory ReturnsState.issueDetailError({required String message}) =
      VendorIssueDetailError;

  // — Vendor: Update Issue Status —
  const factory ReturnsState.updateIssueStatusLoading() =
      VendorUpdateIssueStatusLoading;
  const factory ReturnsState.updateIssueStatusSuccess() =
      VendorUpdateIssueStatusSuccess;
  const factory ReturnsState.updateIssueStatusError({
    required String message,
  }) = VendorUpdateIssueStatusError;
}
