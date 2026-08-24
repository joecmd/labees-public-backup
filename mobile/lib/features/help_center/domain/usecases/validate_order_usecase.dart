import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/order_validation_response_model.dart';
import 'package:labees/features/help_center/domain/repos/order_issues_repo.dart';

class ValidateOrderUsecase {
  final OrderIssuesRepo _repo;

  ValidateOrderUsecase(this._repo);

  Future<Either<ApiErrorModel, OrderValidationResponseModel>> call(
          String orderId) =>
      _repo.validateOrder(orderId);
}
