import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/settings/data/apis/settings_api.dart';
import 'package:labees_dashboard/features/settings/data/models/admin_settings_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_notifications_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_payment_methods_request_model.dart';
import 'package:labees_dashboard/features/settings/data/models/update_settings_request_model.dart';
import 'package:retrofit/retrofit.dart';

part 'settings_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class SettingsApiService {
  factory SettingsApiService(Dio dio, {String baseUrl}) = _SettingsApiService;

  @GET(SettingsApi.settings)
  Future<AdminSettingsApiResponse> getSettings();

  @PATCH(SettingsApi.settings)
  Future<AdminSettingsApiResponse> updateSettings(
    @Body() UpdateSettingsRequestModel body,
  );

  @PATCH(SettingsApi.paymentMethods)
  Future<AdminSettingsApiResponse> updatePaymentMethods(
    @Body() UpdatePaymentMethodsRequestModel body,
  );

  @PATCH(SettingsApi.notifications)
  Future<AdminSettingsApiResponse> updateNotifications(
    @Body() UpdateNotificationsRequestModel body,
  );
}
