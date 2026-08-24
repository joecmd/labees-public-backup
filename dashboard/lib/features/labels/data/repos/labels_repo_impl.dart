import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/labels/data/apis/labels_api_service.dart';
import 'package:labees_dashboard/features/labels/data/models/label_model.dart';
import 'package:labees_dashboard/features/labels/data/models/label_request_model.dart';

// Domain layer omitted: pure pass-through
class LabelsRepoImpl {
  final LabelsApiService _apiService;

  LabelsRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, List<LabelModel>>> fetchLabels() async {
    try {
      final response = await _apiService.getMine();
      return Right(response.data?.labels ?? []);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> createLabel(
    LabelRequestModel body,
  ) async {
    try {
      await _apiService.createLabel(body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> updateLabel(
    String id,
    LabelRequestModel body,
  ) async {
    try {
      await _apiService.updateLabel(id, body);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> deleteLabel(String id) async {
    try {
      await _apiService.deleteLabel(id);
      return const Right(unit);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
