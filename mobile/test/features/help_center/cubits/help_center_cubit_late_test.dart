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

LateOrderRequestModel? _capturedLateRequest;

class _CapturingRepo implements OrderIssuesRepo {
  final OrderIssueModel issueResult;
  _CapturingRepo({required this.issueResult});

  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
          File f) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
          String id) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
          String id, MissingItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
          String id, WrongItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
          String id, DamagedItemRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
    String orderId,
    LateOrderRequestModel body,
  ) async {
    _capturedLateRequest = body;
    return Right(OrderIssueResponseModel(success: true, data: issueResult));
  }

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
          String id, CancelOrderRequestModel b) =>
      throw UnimplementedError();
}

void main() {
  group('HelpCenterCubit.reportLateOrder', () {
    late _CapturingRepo fakeRepo;
    late HelpCenterCubit cubit;

    setUp(() {
      _capturedLateRequest = null;
      fakeRepo = _CapturingRepo(
        issueResult: OrderIssueModel(
          id: 'issue_4',
          type: 'late_order',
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

    test('sends empty {} body when notes is blank', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.lateNotesController.text = '';

      await cubit.reportLateOrder();

      expect(_capturedLateRequest!.notes, isNull);
      expect(_capturedLateRequest!.toJson(), isEmpty);
    });

    test('sends { notes } when notes is provided', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.lateNotesController.text = 'my note';

      await cubit.reportLateOrder();

      expect(_capturedLateRequest!.notes, 'my note');
      expect(_capturedLateRequest!.toJson(), {'notes': 'my note'});
    });

    test('does not call API when selectedOrderId is null', () async {
      cubit.lateNotesController.text = 'some note';
      await cubit.reportLateOrder();
      expect(_capturedLateRequest, isNull);
    });
  });
}
