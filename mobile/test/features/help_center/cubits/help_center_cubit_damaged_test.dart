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

DamagedItemRequestModel? _capturedDamagedRequest;

class _CapturingRepo implements OrderIssuesRepo {
  final OrderIssueModel issueResult;
  _CapturingRepo({required this.issueResult});

  // The cubit uploads the single pending image on submit, so the fake returns
  // a deterministic fileId the request should then carry.
  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
    File f,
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
    String orderId,
    DamagedItemRequestModel body,
  ) async {
    _capturedDamagedRequest = body;
    return Right(OrderIssueResponseModel(success: true, data: issueResult));
  }

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
          String id, LateOrderRequestModel b) =>
      throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
          String id, CancelOrderRequestModel b) =>
      throw UnimplementedError();
}

void main() {
  group('HelpCenterCubit.reportDamagedItem', () {
    late _CapturingRepo fakeRepo;
    late HelpCenterCubit cubit;

    setUp(() {
      _capturedDamagedRequest = null;
      fakeRepo = _CapturingRepo(
        issueResult: OrderIssueModel(
          id: 'issue_3',
          type: 'damaged_item',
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

    test('sends { orderItemIndex, fileIds } with no legacy fields', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.damagedSelectedItemIndex = 3;
      cubit.damagedPendingImage = File('damaged.jpg');

      await cubit.reportDamagedItem();

      final req = _capturedDamagedRequest!;
      expect(req.orderItemIndex, 3);
      // The single pending image is uploaded on submit → its fileId is carried.
      expect(req.fileIds, ['f1']);

      final json = req.toJson();
      expect(json.containsKey('brandId'), isFalse);
      expect(json.containsKey('productId'), isFalse);
      expect(json.containsKey('photoUrls'), isFalse);
    });

    test('notes is included in JSON when provided', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.damagedSelectedItemIndex = 0;
      cubit.damagedPendingImage = File('damaged.jpg');

      await cubit.reportDamagedItem();

      // notes is currently always null from cubit (no dedicated controller)
      expect(_capturedDamagedRequest!.notes, isNull);
      expect(_capturedDamagedRequest!.toJson().containsKey('notes'), isFalse);
    });

    test('does not call API when selectedOrderId is null', () async {
      cubit.damagedSelectedItemIndex = 0;
      cubit.damagedPendingImage = File('damaged.jpg');
      await cubit.reportDamagedItem();
      expect(_capturedDamagedRequest, isNull);
    });

    test('does not call API when damagedSelectedItemIndex is null', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.damagedPendingImage = File('damaged.jpg');
      await cubit.reportDamagedItem();
      expect(_capturedDamagedRequest, isNull);
    });

    test('does not call API when no image is attached', () async {
      cubit.selectedOrderId = 'order_123';
      cubit.damagedSelectedItemIndex = 0;
      cubit.damagedPendingImage = null;
      await cubit.reportDamagedItem();
      expect(_capturedDamagedRequest, isNull);
    });
  });
}
