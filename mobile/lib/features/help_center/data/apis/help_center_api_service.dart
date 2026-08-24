import 'package:dio/dio.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:retrofit/retrofit.dart';
import 'package:labees/features/help_center/data/apis/help_center_api_constants.dart';
import 'package:labees/features/help_center/data/models/contact_info_response_model.dart';

part 'help_center_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class HelpCenterApiService {
  factory HelpCenterApiService(Dio dio, {String? baseUrl}) =
      _HelpCenterApiService;

  /// Fetch contact support information (phone, email, WhatsApp, working hours)
  /// No authentication required — publicly available data
  @GET(HelpCenterApiConstants.getContactInfo)
  Future<ContactInfoResponseModel> getContactInfo();

  @GET(HelpCenterApiConstants.tickets)
  Future<dynamic> getTickets();

  @GET('${HelpCenterApiConstants.tickets}/{ticketId}')
  Future<dynamic> getTicket(@Path('ticketId') String ticketId);

  @POST(HelpCenterApiConstants.tickets)
  Future<dynamic> createTicket(@Body() Map<String, dynamic> request);

  @POST('${HelpCenterApiConstants.tickets}/{ticketId}/messages')
  Future<dynamic> addMessage(
    @Path('ticketId') String ticketId,
    @Body() Map<String, dynamic> request,
  );
}
