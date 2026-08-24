import 'package:dartz/dartz.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/features/support/data/apis/support_api_service.dart';
import 'package:labees_dashboard/features/support/data/models/support_ticket_model.dart';

class SupportRepoImpl {
  final SupportApiService _api;
  SupportRepoImpl(this._api);

  Future<Either<ApiErrorHandler, List<SupportTicketModel>>> list({
    String? status,
    String? priority,
    bool? overdue,
    bool? unassigned,
  }) async {
    try {
      final response = await _api.listTickets(
        status: status,
        priority: priority,
        overdue: overdue,
        unassigned: unassigned,
      );
      return Right(response.data?.tickets ?? const []);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, SupportTicketModel>> detail(String id) async {
    try {
      final response = await _api.getTicket(id);
      final ticket = response.data?.ticket;
      if (ticket == null) throw Exception('Ticket not found');
      return Right(ticket);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> action(
    Future<void> Function() request,
  ) async {
    try {
      await request();
      return const Right(unit);
    } catch (error) {
      return Left(ApiErrorHandler.handle(error));
    }
  }

  Future<Either<ApiErrorHandler, Unit>> assign(
    String ticketId,
    String? agentId,
  ) => action(() => _api.assign(ticketId, {'agentId': agentId}));

  Future<Either<ApiErrorHandler, Unit>> updatePriority(
    String ticketId,
    String priority,
  ) => action(() => _api.updatePriority(ticketId, {'priority': priority}));

  Future<Either<ApiErrorHandler, Unit>> updateStatus(
    String ticketId,
    Map<String, dynamic> body,
  ) => action(() => _api.updateStatus(ticketId, body));

  Future<Either<ApiErrorHandler, Unit>> reply(
    String ticketId,
    String message,
  ) => action(() => _api.reply(ticketId, {'message': message.trim()}));
}
