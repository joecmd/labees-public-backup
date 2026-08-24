import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/settings/data/apis/settings_api_service.dart';
import 'package:labees_dashboard/features/settings/data/models/admin_settings_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_notifications_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_payment_methods_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_settings_request_model.dart';

// Domain layer omitted: pure pass-through — no business logic required.
class SettingsRepoImpl {
  final SettingsApiService _apiService;

  SettingsRepoImpl(this._apiService);

  Future<Either<ApiErrorHandler, AdminSettingsModel>> getSettings() async {
    try {
      final response = await _apiService.getSettings();
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, AdminSettingsModel>> updateSettings(
    UpdateSettingsRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateSettings(request);
      return Right(response.data!);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, bool>> updatePaymentMethods(
    UpdatePaymentMethodsRequestModel request,
  ) async {
    try {
      final response = await _apiService.updatePaymentMethods(request);
      return Right(response.success ?? true);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }

  Future<Either<ApiErrorHandler, bool>> updateNotifications(
    UpdateNotificationsRequestModel request,
  ) async {
    try {
      final response = await _apiService.updateNotifications(request);
      return Right(response.success ?? true);
    } catch (e) {
      return Left(ApiErrorHandler.handle(e));
    }
  }
}
