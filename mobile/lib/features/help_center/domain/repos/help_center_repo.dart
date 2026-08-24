import 'package:dartz/dartz.dart';
import 'package:labees/core/network/api_error_model.dart';
import 'package:labees/features/help_center/data/models/contact_info_response_model.dart';
import 'package:labees/features/help_center/data/models/support_ticket_model.dart';

abstract class HelpCenterRepo {
  Future<Either<ApiErrorModel, ContactInfoResponseModel>> getContactInfo();
  Future<Either<ApiErrorModel, List<SupportTicketModel>>> getTickets();
  Future<Either<ApiErrorModel, SupportTicketModel>> getTicket(String id);
  Future<Either<ApiErrorModel, String>> createTicket({
    required String type,
    required String subject,
    required String description,
  });
  Future<Either<ApiErrorModel, Unit>> addMessage(String id, String message);
}
