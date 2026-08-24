import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_request_model.dart';
import 'package:labees/features/help_center/data/models/cancel_order_response_model.dart';
import 'package:labees/features/help_center/data/models/damaged_item_request_model.dart';
import 'package:labees/features/help_center/data/models/image_upload_response_model.dart';
import 'package:labees/features/help_center/data/models/late_order_request_model.dart';
import 'package:labees/features/help_center/data/models/missing_item_request_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_model.dart';
import 'package:labees/features/help_center/data/models/order_issue_response_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/help_center/data/models/wrong_item_request_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';
import 'package:labees/features/help_center/domain/usecases/cancel_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/get_contact_info_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_damaged_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_late_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_missing_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_wrong_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/upload_image_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/validate_order_usecase.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';

import '../fakes/fake_orders_repo.dart';
import '../fakes/null_help_center_repo.dart';

MissingItemRequestModel? _capturedMissingRequest;

class _CapturingOrderIssuesRepo implements OrderIssuesRepo {
  final OrderIssueModel issueResult;

  _CapturingOrderIssuesRepo({required this.issueResult});

  // Missing-item image is optional; when a pending image is set the cubit
  // uploads it on submit, so the fake returns a deterministic fileId.
  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
    File imageFile,
  ) async =>
      Right(
        ImageUploadResponseModel(
          success: true,
          data: ImageUploadDataModel(
            fileId: 'f1',
            imageUrl: 'https://cdn/1.jpg',
          ),
        ),
      );

  @override
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
    String orderId,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
    String orderId,
    MissingItemRequestModel body,
  ) async {
    _capturedMissingRequest = body;
    return Right(OrderIssueResponseModel(success: true, data: issueResult));
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
    String orderId,
    WrongItemRequestModel body,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
    String orderId,
    CancelOrderRequestModel body,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
    String orderId,
    LateOrderRequestModel body,
  ) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
    String orderId,
    DamagedItemRequestModel body,
  ) =>
      throw UnimplementedError();
}

void main() {
  group('HelpCenterCubit.reportMissingItem', () {
    late _CapturingOrderIssuesRepo fakeRepo;
    late HelpCenterCubit cubit;

    setUp(() {
      _capturedMissingRequest = null;
      fakeRepo = _CapturingOrderIssuesRepo(
        issueResult: OrderIssueModel(
          id: 'issue_1',
          type: 'missing_item',
          createdAt: DateTime(2026, 5, 16),
        ),
      );
      cubit = HelpCenterCubit(
        GetContactInfoUsecase(NullHelpCenterRepo()),
        ValidateOrderUsecase(fakeRepo),
        UploadImageUsecase(fakeRepo),
        ReportMissingItemUsecase(fakeRepo),
        ReportWrongItemUsecase(fakeRepo),
        ReportDamagedItemUsecase(fakeRepo),
        ReportLateOrderUsecase(fakeRepo),
        CancelOrderUsecase(fakeRepo),
        FakeOrdersRepo(),
      );
    });

    tearDown(() => cubit.close());

    test('sends { orderItemIndex, notes, fileIds } with no legacy fields',
        () async {
      cubit.selectedOrderId = 'order_123';
      cubit.missingSelectedItemIndex = 2;
      cubit.missingPendingImage = File('missing.jpg');
      cubit.missingNotesController.text = 'some note';

      await cubit.reportMissingItem();

      final req = _capturedMissingRequest!;
      expect(req.orderItemIndex, 2);
      expect(req.notes, 'some note');
      // The single pending image is uploaded on submit → its fileId is carried.
      expect(req.fileIds, ['f1']);

      final json = req.toJson();
      expect(json.containsKey('missingItemName'), isFalse);
      expect(json.containsKey('brandName'), isFalse);
      expect(json.containsKey('imageUrl'), isFalse);
    });

    test('fileIds is absent from JSON when no photo attached', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.missingSelectedItemIndex = 0;
      cubit.missingPendingImage = null;

      await cubit.reportMissingItem();

      expect(_capturedMissingRequest!.fileIds, isNull);
      expect(_capturedMissingRequest!.toJson().containsKey('fileIds'), isFalse);
    });

    test('does not call API when selectedOrderId is null', () async {
      cubit.missingSelectedItemIndex = 0;
      await cubit.reportMissingItem();
      expect(_capturedMissingRequest, isNull);
    });

    test('does not call API when missingSelectedItemIndex is null', () async {
      cubit.selectedOrderId = 'order_123';
      await cubit.reportMissingItem();
      expect(_capturedMissingRequest, isNull);
    });
  });
}
