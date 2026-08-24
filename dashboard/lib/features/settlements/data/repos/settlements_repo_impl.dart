import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/settlements/data/apis/settlements_api_service.dart';
import 'package:labees_dashboard/features/settlements/data/models/settlement_model.dart';

class SettlementsRepoImpl {
  final SettlementsApiService _api;
  SettlementsRepoImpl(this._api);

  Future<Either<ApiErrorHandler, SettlementsDataModel>> list(String month) async {
    try {
      final response = await _api.list(month);
      final data = response.data;
      if (data == null) throw Exception('Settlement data is missing');
      return Right(data);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateBank(
    String brandId,
    Map<String, dynamic> body,
  ) => _action(() => _api.updateBank(brandId, body));

  Future<Either<ApiErrorHandler, Unit>> updateCommission(
    String brandId,
    String plan,
  ) => _action(() => _api.updateCommission(brandId, {'plan': plan}));

  Future<Either<ApiErrorHandler, Unit>> markPaid(
    String brandId,
    String month,
    String reference,
  ) => _action(
    () => _api.markPaid(brandId, {
      'month': month,
      'transferReference': reference.trim(),
    }),
  );

  Future<Either<ApiErrorHandler, Unit>> _action(
    Future<void> Function() request,
  ) async {
    try {
      await request();
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }
}
