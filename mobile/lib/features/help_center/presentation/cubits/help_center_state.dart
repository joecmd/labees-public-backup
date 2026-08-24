import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/features/help_center/data/models/cancel_order_response_model.dart';
import 'package:labees/features/help_center/data/models/contact_info_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/orders/data/models/order_preview_model.dart';

part 'help_center_state.freezed.dart';

class UploadedFile {
  final String fileId;
  final String imageUrl;

  const UploadedFile({required this.fileId, required this.imageUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UploadedFile &&
          other.fileId == fileId &&
          other.imageUrl == imageUrl);

  @override
  int get hashCode => Object.hash(fileId, imageUrl);
}

@freezed
class HelpCenterState with _$HelpCenterState {
  const factory HelpCenterState.initial() = _Initial;

  // Contact Info states
  const factory HelpCenterState.contactInfoLoading() = _ContactInfoLoading;
  const factory HelpCenterState.contactInfoSuccess(ContactInfoModel contactInfo) =
      _ContactInfoSuccess;
  const factory HelpCenterState.contactInfoError({required String message}) =
      _ContactInfoError;

  // Order validation states (repurposed: now drives orderDetails loading)
  const factory HelpCenterState.orderValidationLoading() = _OrderValidationLoading;
  const factory HelpCenterState.orderValidationSuccess(
      OrderValidationModel order) = _OrderValidationSuccess;
  const factory HelpCenterState.orderValidationError({required String message}) =
      _OrderValidationError;

  // Order picker states
  const factory HelpCenterState.userOrdersLoadLoading() = _UserOrdersLoadLoading;
  const factory HelpCenterState.userOrdersLoadSuccess(
      List<OrderPreviewModel> orders) = _UserOrdersLoadSuccess;
  const factory HelpCenterState.userOrdersLoadError({required String message}) =
      _UserOrdersLoadError;
  const factory HelpCenterState.orderSelected(OrderPreviewModel order) =
      _OrderSelected;

  // Order details (post-pick validateOrder fetch)
  const factory HelpCenterState.orderDetailsLoading() = _OrderDetailsLoading;
  const factory HelpCenterState.orderDetailsSuccess(
      OrderValidationModel details) = _OrderDetailsSuccess;
  const factory HelpCenterState.orderDetailsError({required String message}) =
      _OrderDetailsError;

  // Image upload states
  const factory HelpCenterState.imageUploadLoading() = _ImageUploadLoading;
  const factory HelpCenterState.imageUploadSuccess(UploadedFile file) =
      _ImageUploadSuccess;
  const factory HelpCenterState.imageUploadError({required String message}) =
      _ImageUploadError;

  // Local file picked (not yet uploaded — upload happens on submit)
  const factory HelpCenterState.imageFilePicked() = _ImageFilePicked;

  // Item index selection
  const factory HelpCenterState.itemIndexSelected(int index) = _ItemIndexSelected;

  // Resolution selection (wrong item screen)
  const factory HelpCenterState.resolutionSelected(
      WrongItemResolution resolution) = _ResolutionSelected;

  // Issue submission states
  const factory HelpCenterState.issueSubmitting() = _IssueSubmitting;
  const factory HelpCenterState.issueSubmitSuccess(OrderIssueModel issue) =
      _IssueSubmitSuccess;
  const factory HelpCenterState.issueSubmitError({required String message}) =
      _IssueSubmitError;

  // Cancel order states (separate — response model differs)
  const factory HelpCenterState.cancelSubmitting() = _CancelSubmitting;
  const factory HelpCenterState.cancelSubmitSuccess(CancelledOrderModel order) =
      _CancelSubmitSuccess;
  const factory HelpCenterState.cancelSubmitError({required String message}) =
      _CancelSubmitError;
}
