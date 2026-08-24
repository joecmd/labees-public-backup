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
import 'package:labees/features/help_center/presentation/cubits/help_center_state.dart';

import '../fakes/fake_orders_repo.dart';
import '../fakes/null_help_center_repo.dart';

class _FakeOrderIssuesRepo implements OrderIssuesRepo {
  ImageUploadResponseModel? uploadResponse;

  @override
  Future<Either<ApiErrorModel, ImageUploadResponseModel>> uploadImage(
    File imageFile,
  ) async {
    return Right(uploadResponse!);
  }

  @override
  Future<Either<ApiErrorModel, OrderValidationResponseModel>> validateOrder(
    String orderId,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportMissingItem(
    String orderId,
    MissingItemRequestModel body,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportWrongItem(
    String orderId,
    WrongItemRequestModel body,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, CancelOrderResponseModel>> cancelOrder(
    String orderId,
    CancelOrderRequestModel body,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportLateOrder(
    String orderId,
    LateOrderRequestModel body,
  ) => throw UnimplementedError();

  @override
  Future<Either<ApiErrorModel, OrderIssueResponseModel>> reportDamagedItem(
    String orderId,
    DamagedItemRequestModel body,
  ) => throw UnimplementedError();
}

void main() {
  group('HelpCenterCubit.uploadImage', () {
    test(
      'emits imageUploadSuccess(UploadedFile) carrying fileId and imageUrl',
      () async {
        final fakeRepo = _FakeOrderIssuesRepo()
          ..uploadResponse = ImageUploadResponseModel(
            success: true,
            data: ImageUploadDataModel(
              fileId: 'file_abc',
              imageUrl: 'https://cdn.example/image.jpg',
            ),
          );

        final cubit = HelpCenterCubit(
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

        final emissions = <HelpCenterState>[];
        final sub = cubit.stream.listen(emissions.add);

        await cubit.uploadImage(File('dummy'));
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();
        await cubit.close();

        expect(emissions, hasLength(2));
        expect(emissions.first, const HelpCenterState.imageUploadLoading());

        emissions.last.maybeWhen(
          imageUploadSuccess: (file) {
            expect(file.fileId, 'file_abc');
            expect(file.imageUrl, 'https://cdn.example/image.jpg');
          },
          orElse: () => fail(
            'Expected imageUploadSuccess(UploadedFile) — got ${emissions.last}',
          ),
        );
      },
    );
  });
}
