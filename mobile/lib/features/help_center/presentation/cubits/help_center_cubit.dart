import 'dart:io';
import 'package:flutter/material.dart';
import 'package:labees/core/cubits/safe_cubit.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/data/models/damaged_item_request_model.dart';
import 'package:labees/features/help_center/data/models/late_order_request_model.dart';
import 'package:labees/features/help_center/data/models/missing_item_request_model.dart';
import 'package:labees/features/help_center/data/models/wrong_item_request_model.dart';
import 'package:labees/features/help_center/domain/usecases/cancel_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/get_contact_info_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_damaged_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_late_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_missing_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_wrong_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/upload_image_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/validate_order_usecase.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';
import 'package:labees/features/orders/data/models/order_preview_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/orders/domain/repos/orders_repo.dart';

class HelpCenterCubit extends SafeCubit<HelpCenterState> {
  final GetContactInfoUsecase _getContactInfoUsecase;
  final ValidateOrderUsecase _validateOrderUsecase;
  final UploadImageUsecase _uploadImageUsecase;
  final ReportMissingItemUsecase _reportMissingItemUsecase;
  final ReportWrongItemUsecase _reportWrongItemUsecase;
  final ReportDamagedItemUsecase _reportDamagedItemUsecase;
  final ReportLateOrderUsecase _reportLateOrderUsecase;
  final CancelOrderUsecase _cancelOrderUsecase;
  final OrdersRepo _ordersRepo;

  // ─── Order Picker State ───────────────────────────────────────────────────
  String? selectedOrderId;
  OrderPreviewModel? selectedOrder;
  OrderValidationModel? selectedOrderDetails;
  List<OrderPreviewModel>? cachedUserOrders;

  // ─── Per-Screen Item Index ────────────────────────────────────────────────
  int? missingSelectedItemIndex;
  int? wrongSelectedItemIndex;
  int? damagedSelectedItemIndex;

  // ─── Per-Screen Pending Images (picked locally, uploaded on submit) ──────
  File? missingPendingImage;
  File? wrongPendingImage;
  File? damagedPendingImage;

  // ─── Resolution ───────────────────────────────────────────────────────────
  WrongItemResolution wrongResolution = WrongItemResolution.exchange;

  // ─── Kept Controllers ─────────────────────────────────────────────────────
  final TextEditingController commentsController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController lateNotesController = TextEditingController();
  final TextEditingController missingNotesController = TextEditingController();
  final TextEditingController wrongNotesController = TextEditingController();

  HelpCenterCubit(
    this._getContactInfoUsecase,
    this._validateOrderUsecase,
    this._uploadImageUsecase,
    this._reportMissingItemUsecase,
    this._reportWrongItemUsecase,
    this._reportDamagedItemUsecase,
    this._reportLateOrderUsecase,
    this._cancelOrderUsecase,
    this._ordersRepo,
  ) : super(const HelpCenterState.initial());

  // ── Contact Info ──────────────────────────────────────────────────────────

  Future<void> loadContactInfo() async {
    emit(const HelpCenterState.contactInfoLoading());
    final result = await _getContactInfoUsecase.call();
    result.fold(
      (error) => emit(
        HelpCenterState.contactInfoError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.contactInfoSuccess(data.data)),
    );
  }

  // ── Order Picker ──────────────────────────────────────────────────────────

  Future<void> loadUserOrders() async {
    if (cachedUserOrders != null) return;
    emit(const HelpCenterState.userOrdersLoadLoading());
    final result = await _ordersRepo.getUserOrders();
    result.fold(
      (error) => emit(
        HelpCenterState.userOrdersLoadError(
          message: error.apiErrorModel.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        cachedUserOrders = data.data?.orders ?? [];
        emit(HelpCenterState.userOrdersLoadSuccess(cachedUserOrders!));
      },
    );
  }

  void selectOrder(OrderPreviewModel order) {
    selectedOrderId = order.id;
    selectedOrder = order;
    selectedOrderDetails = null;
    missingSelectedItemIndex = null;
    wrongSelectedItemIndex = null;
    damagedSelectedItemIndex = null;
    missingPendingImage = null;
    wrongPendingImage = null;
    damagedPendingImage = null;
    emit(HelpCenterState.orderSelected(order));
  }

  Future<void> validateOrder(String orderId) async {
    emit(const HelpCenterState.orderDetailsLoading());
    final result = await _validateOrderUsecase.call(orderId);
    result.fold(
      (error) => emit(
        HelpCenterState.orderDetailsError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        selectedOrderDetails = data.data;
        emit(HelpCenterState.orderDetailsSuccess(data.data));
      },
    );
  }

  // ── Image Upload ──────────────────────────────────────────────────────────

  Future<void> uploadImage(File file) async {
    emit(const HelpCenterState.imageUploadLoading());
    final result = await _uploadImageUsecase.call(file);
    result.fold(
      (error) => emit(
        HelpCenterState.imageUploadError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) {
        final uploaded = UploadedFile(
          fileId: data.data.fileId,
          imageUrl: data.data.imageUrl,
        );
        emit(HelpCenterState.imageUploadSuccess(uploaded));
      },
    );
  }

  // ── Issue Submissions ─────────────────────────────────────────────────────

  void selectMissingItem(int index) {
    missingSelectedItemIndex = index;
    emit(HelpCenterState.itemIndexSelected(index));
  }

  void selectMissingImage(File file) {
    missingPendingImage = file;
    emit(const HelpCenterState.imageFilePicked());
  }

  void selectDamagedItem(int index) {
    damagedSelectedItemIndex = index;
    emit(HelpCenterState.itemIndexSelected(index));
  }

  void selectDamagedImage(File file) {
    damagedPendingImage = file;
    emit(const HelpCenterState.imageFilePicked());
  }

  void selectWrongItem(int index) {
    wrongSelectedItemIndex = index;
    emit(HelpCenterState.itemIndexSelected(index));
  }

  void selectWrongImage(File file) {
    wrongPendingImage = file;
    emit(const HelpCenterState.imageFilePicked());
  }

  void selectWrongResolution(WrongItemResolution resolution) {
    wrongResolution = resolution;
    emit(HelpCenterState.resolutionSelected(resolution));
  }

  Future<void> reportMissingItem() async {
    if (selectedOrderId == null || missingSelectedItemIndex == null) return;

    emit(const HelpCenterState.issueSubmitting());

    List<String>? fileIds;
    if (missingPendingImage != null) {
      final uploadResult = await _uploadImageUsecase.call(missingPendingImage!);
      final didFail = uploadResult.fold(
        (error) {
          emit(
            HelpCenterState.issueSubmitError(
              message: error.errorMessage ?? 'Unknown error',
            ),
          );
          return true;
        },
        (data) {
          fileIds = [data.data.fileId];
          return false;
        },
      );
      if (didFail) return;
    }

    final body = MissingItemRequestModel(
      orderItemIndex: missingSelectedItemIndex!,
      notes: missingNotesController.text.trim().isEmpty
          ? null
          : missingNotesController.text.trim(),
      fileIds: fileIds,
    );
    final result = await _reportMissingItemUsecase.call(selectedOrderId!, body);
    result.fold(
      (error) => emit(
        HelpCenterState.issueSubmitError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.issueSubmitSuccess(data.data)),
    );
  }

  Future<void> reportWrongItem() async {
    if (selectedOrderId == null || wrongSelectedItemIndex == null) return;
    if (wrongPendingImage == null) return;

    emit(const HelpCenterState.issueSubmitting());

    final uploadResult = await _uploadImageUsecase.call(wrongPendingImage!);
    String? fileId;
    final didFail = uploadResult.fold(
      (error) {
        emit(
          HelpCenterState.issueSubmitError(
            message: error.errorMessage ?? 'Unknown error',
          ),
        );
        return true;
      },
      (data) {
        fileId = data.data.fileId;
        return false;
      },
    );
    if (didFail) return;

    final body = WrongItemRequestModel(
      orderItemIndex: wrongSelectedItemIndex!,
      resolution: wrongResolution,
      fileIds: [fileId!],
      notes: wrongNotesController.text.trim().isEmpty
          ? null
          : wrongNotesController.text.trim(),
    );
    final result = await _reportWrongItemUsecase.call(selectedOrderId!, body);
    result.fold(
      (error) => emit(
        HelpCenterState.issueSubmitError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.issueSubmitSuccess(data.data)),
    );
  }

  Future<void> reportDamagedItem() async {
    if (selectedOrderId == null || damagedSelectedItemIndex == null) return;
    if (damagedPendingImage == null) return;

    emit(const HelpCenterState.issueSubmitting());

    final uploadResult = await _uploadImageUsecase.call(damagedPendingImage!);
    String? fileId;
    final didFail = uploadResult.fold(
      (error) {
        emit(
          HelpCenterState.issueSubmitError(
            message: error.errorMessage ?? 'Unknown error',
          ),
        );
        return true;
      },
      (data) {
        fileId = data.data.fileId;
        return false;
      },
    );
    if (didFail) return;

    final body = DamagedItemRequestModel(
      orderItemIndex: damagedSelectedItemIndex!,
      fileIds: [fileId!],
      notes: null,
    );
    final result = await _reportDamagedItemUsecase.call(selectedOrderId!, body);
    result.fold(
      (error) => emit(
        HelpCenterState.issueSubmitError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.issueSubmitSuccess(data.data)),
    );
  }

  Future<void> reportLateOrder() async {
    if (selectedOrderId == null) return;

    emit(const HelpCenterState.issueSubmitting());
    final body = LateOrderRequestModel(
      notes: lateNotesController.text.trim().isEmpty
          ? null
          : lateNotesController.text.trim(),
    );
    final result = await _reportLateOrderUsecase.call(selectedOrderId!, body);
    result.fold(
      (error) => emit(
        HelpCenterState.issueSubmitError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.issueSubmitSuccess(data.data)),
    );
  }

  Future<void> cancelOrder(CancelOrderRequestModel body) async {
    if (selectedOrderId == null) return;

    emit(const HelpCenterState.cancelSubmitting());
    final result = await _cancelOrderUsecase.call(selectedOrderId!, body);
    result.fold(
      (error) => emit(
        HelpCenterState.cancelSubmitError(
          message: error.errorMessage ?? 'Unknown error',
        ),
      ),
      (data) => emit(HelpCenterState.cancelSubmitSuccess(data.data.order)),
    );
  }

  @override
  Future<void> close() {
    commentsController.dispose();
    reasonController.dispose();
    lateNotesController.dispose();
    missingNotesController.dispose();
    wrongNotesController.dispose();
    return super.close();
  }
}
