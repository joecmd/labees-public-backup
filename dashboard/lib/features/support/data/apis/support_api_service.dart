import 'package:dio/dio.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';
import 'package:labees_dashboard/features/support/data/models/support_ticket_model.dart';
import 'package:retrofit/retrofit.dart';

part 'support_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class SupportApiService {
  factory SupportApiService(Dio dio, {String baseUrl}) = _SupportApiService;

  @GET('/admin/help/tickets')
  Future<SupportTicketsResponse> listTickets({
    @Query('page') int page = 1,
    @Query('limit') int limit = 100,
    @Query('status') String? status,
    @Query('priority') String? priority,
    @Query('overdue') bool? overdue,
    @Query('unassigned') bool? unassigned,
  });

  @GET('/admin/help/tickets/{ticketId}')
  Future<SupportTicketResponse> getTicket(@Path('ticketId') String ticketId);

  @PATCH('/admin/help/tickets/{ticketId}/assign')
  Future<void> assign(
    @Path('ticketId') String ticketId,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/admin/help/tickets/{ticketId}/priority')
  Future<void> updatePriority(
    @Path('ticketId') String ticketId,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/admin/help/tickets/{ticketId}/status')
  Future<void> updateStatus(
    @Path('ticketId') String ticketId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/admin/help/tickets/{ticketId}/messages')
  Future<void> reply(
    @Path('ticketId') String ticketId,
    @Body() Map<String, dynamic> body,
  );
}
